#!/usr/bin/env bash
set -euo pipefail
echo "scan_id=${RECIPE//\//-}" >> "$GITHUB_OUTPUT"
read -ra tags <<< "$TAGS"
registry=ghcr.io/ravensrc
image=$registry/${tags[0]}
build=(docker buildx build --file "$RECIPE/Dockerfile" --pull
    --label "org.opencontainers.image.revision=$GITHUB_SHA")
if [[ $PUBLISH == true && $GITHUB_EVENT_NAME != schedule ]]; then
    build+=(--cache-from "type=registry,ref=$image")
fi
if [[ $PUBLISH == true ]]; then
    echo "$GH_TOKEN" | docker login ghcr.io -u "$GITHUB_ACTOR" --password-stdin
elif [[ $RECIPE == games/hytale ]]; then
    # Exercise the Java recipe from this checkout without giving PRs registry access.
    docker buildx build --platform linux/amd64 --file java/25/Dockerfile \
        --output "type=oci,dest=$RUNNER_TEMP/java25,tar=false" --provenance=false java
    build+=(--build-context "ghcr.io/ravensrc/yolks:java_25=oci-layout://$RUNNER_TEMP/java25")
fi
unset GH_TOKEN
"${build[@]}" --platform linux/amd64 --load -t local:test "$CONTEXT"
bash ci/test.sh local:test "$RECIPE"

curl -fsSL --retry 3 https://github.com/aquasecurity/trivy/releases/download/v0.77.0/trivy_0.77.0_Linux-64bit.tar.gz -o /tmp/trivy.tar.gz
echo 'c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6  /tmp/trivy.tar.gz' | sha256sum -c -
tar -xzf /tmp/trivy.tar.gz -C /tmp trivy
/tmp/trivy image --image-src docker --scanners vuln --severity HIGH,CRITICAL --format json --output scan.json local:test
jq -r '.Results[]? | .Vulnerabilities[]? | [.Severity,.VulnerabilityID,.PkgName,.InstalledVersion,.FixedVersion] | @tsv' scan.json | tee findings.tsv

if [[ $PUBLISH != true ]]; then
    "${build[@]}" --platform "$PLATFORMS" "$CONTEXT"
    exit
fi
for tag in "${tags[@]}"; do build+=(-t "$registry/$tag"); done
"${build[@]}" --platform "$PLATFORMS" --cache-to type=inline --sbom=true --provenance=mode=min --push "$CONTEXT"
for tag in "${tags[@]}"; do
    for delay in 1 3 6 12 24; do
        docker buildx imagetools inspect "$registry/$tag" --raw > manifest.json && break
        sleep "$delay"
    done
    test -s manifest.json
    for arch in ${PLATFORMS//,/ }; do
        jq -e --arg arch "${arch#*/}" 'any(.manifests[]; .platform.architecture == $arch and .platform.os == "linux")' manifest.json
    done
done
