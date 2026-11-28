#!/bin/bash

set -euo pipefail

template=srcpkgs/teams-for-linux/template
release=$(gh api repos/IsmaelMartinez/teams-for-linux/releases/latest)
version=$(jq -er '.tag_name | capture("^v(?<version>[0-9]+\\.[0-9]+\\.[0-9]+)$").version' <<<"$release")

asset_checksum() {
	local name="teams-for-linux_${version}_$1.deb"
	jq -er --arg name "$name" '
		.assets[] | select(.name == $name) | .digest
		| strings | select(test("^sha256:[0-9a-f]{64}$")) | sub("^sha256:"; "")
	' <<<"$release" || {
		printf 'Missing asset or SHA-256 digest: %s\n' "$name" >&2
		return 1
	}
}

arm64=$(asset_checksum arm64)
amd64=$(asset_checksum amd64)
old_version=$(sed -n 's/^version=//p' "$template")
old_revision=$(sed -n 's/^revision=//p' "$template")
old_arm64=$(sed -n '/^[[:space:]]*aarch64)/,/;;/s/^[[:space:]]*checksum=//p' "$template")
old_amd64=$(sed -n '/^[[:space:]]*x86_64)/,/;;/s/^[[:space:]]*checksum=//p' "$template")

revision=1
if [[ $version == "$old_version" ]]; then
	if [[ $arm64 == "$old_arm64" && $amd64 == "$old_amd64" ]]; then
		printf 'teams-for-linux is up to date (%s_%s).\n' "$version" "$old_revision"
		exit 0
	fi
	revision=$((old_revision + 1))
fi

tmp=$(mktemp "${template}.XXXXXX")
trap 'rm -f "$tmp"' EXIT
awk -v version="$version" -v revision="$revision" -v arm64="$arm64" -v amd64="$amd64" '
	/^version=/ { $0 = "version=" version }
	/^revision=/ { $0 = "revision=" revision }
	/^[[:space:]]*aarch64\)/ { digest = arm64 }
	/^[[:space:]]*x86_64\)/ { digest = amd64 }
	/^[[:space:]]*checksum=/ { sub(/=.*/, "=" digest) }
	{ print }
' "$template" > "$tmp"
chmod --reference="$template" "$tmp"
mv "$tmp" "$template"
printf 'Updated teams-for-linux to %s_%s.\n' "$version" "$revision"
