#!/bin/bash

set -euo pipefail

REPO="cloudfoundry/cli"
TPL="srcpkgs/cloudfoundry-cli/template"
TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

LATEST_TAG=$(gh api "repos/${REPO}/releases/latest" --jq .tag_name)
LATEST_VERSION=${LATEST_TAG#v}
CURRENT_VERSION=$(sed -n 's/^version=//p' "$TPL")

printf "Latest version is: %s\nLatest built version is: %s\n" \
    "$LATEST_VERSION" "$CURRENT_VERSION"
if [ "$LATEST_VERSION" = "$CURRENT_VERSION" ]; then
    echo "No update required."
    exit 0
fi
case "$LATEST_VERSION" in
8.*) ;;
*)
    echo "Error: ${LATEST_VERSION} is not a cf8 release; update the template manually."
    exit 1
    ;;
esac

checksum() {
    local arch=$1
    curl --fail --location --silent --show-error --retry 3 \
        --output "$TMPDIR/${arch}.tgz" \
        "https://github.com/${REPO}/releases/download/${LATEST_TAG}/cf8-cli_${LATEST_VERSION}_linux_${arch}.tgz"
    sha256sum "$TMPDIR/${arch}.tgz" | cut -d' ' -f1
}

CHK_X86=$(checksum x86-64)
CHK_AARCH64=$(checksum arm64)

sed -i "s/^version=.*/version=$LATEST_VERSION/; s/^revision=.*/revision=1/" "$TPL"
awk -v chk_x86="$CHK_X86" -v chk_aarch64="$CHK_AARCH64" '
    /x86_64\*)/ { arch="x86_64" }
    /aarch64\*)/ { arch="aarch64" }
    /^    checksum=/ {
        if (arch == "x86_64") sub(/checksum=.*/, "checksum=" chk_x86)
        if (arch == "aarch64") sub(/checksum=.*/, "checksum=" chk_aarch64)
    }
    { print }
' "$TPL" > "$TMPDIR/template"
mv "$TMPDIR/template" "$TPL"

if [ -n "${GITHUB_ENV:-}" ]; then
    printf 'NEW_VERSION=%s\n' "$LATEST_VERSION" >> "$GITHUB_ENV"
fi
echo "Updated cloudfoundry-cli to $LATEST_VERSION"
