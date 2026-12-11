#!/usr/bin/env bash
set -euo pipefail

OC=${OC:-oc}
NAMESPACE=ocp-serverless-tenant
APPLICATION=serverless-functions
COMPONENTS="functions-func
functions-utils
faas-console-plugin
functions-operator
functions-operator-sources-objectbucket
functions-adapter-kafka
functions-func-cli-artifacts
functions-operator-bundle"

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
