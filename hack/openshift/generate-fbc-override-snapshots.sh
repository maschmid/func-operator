#!/usr/bin/env bash
set -euo pipefail

OC=${OC:-oc}
NAMESPACE=ocp-serverless-tenant
APPLICATION="serverless-functions-fbc-422"
COMPONENTS="serverless-functions-fbc-422"

cat <<EOF
apiVersion: appstudio.redhat.com/v1alpha1
kind: Snapshot
metadata:
  name: ${APPLICATION}-override
  namespace: ${NAMESPACE}
  labels:
    test.appstudio.openshift.io/type: override 
spec:
  application: ${APPLICATION}
  components:
EOF

for component in $COMPONENTS
do
  tmp=$(mktemp)
  ${OC} get component -n "${NAMESPACE}" "${component}" -o json > "$tmp"
  echo "  - name: $component"
  echo "    containerImage: $(cat "$tmp" | jq -r '.status.lastPromotedImage')"
  echo "    source:"
  echo "      git:"
  echo "        dockerfileUrl: $(cat "$tmp" | jq -r '.spec.source.git.dockerfileUrl')"
  echo "        revision: $(cat "$tmp" | jq -r '.status.lastBuiltCommit')"
  echo "        url: $(cat "$tmp" | jq -r '.spec.source.git.url')"
  rm "${tmp}"
done
