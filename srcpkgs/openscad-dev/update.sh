#!/bin/bash
set -euo pipefail

template=srcpkgs/openscad-dev/template
url=https://raw.githubusercontent.com/void-linux/void-packages/master/common/shlibs
latest=$(curl -fsSL --retry 3 "$url" |
	awk '$1 ~ /^libboost_program_options\.so/ {print $1}')
current=$(sed -n 's/^# Boost SONAME: //p' "$template")
revision=$(sed -n 's/^revision=//p' "$template")

pattern='^libboost_program_options\.so\.[0-9]+\.[0-9]+\.[0-9]+$'
if [[ ! $latest =~ $pattern || ! $current =~ $pattern || ! $revision =~ ^[1-9][0-9]*$ ]]; then
	echo "Expected one Boost program_options SONAME per source and a valid OpenSCAD revision" >&2
	exit 1
fi

if [[ $latest == "$current" ]]; then
	echo "OpenSCAD already targets $current"
	exit 0
fi

echo "Rebuilding OpenSCAD: $current -> $latest"
sed -i -e "s/^revision=.*/revision=$((revision + 1))/" \
	-e "s/^# Boost SONAME: .*/# Boost SONAME: $latest/" "$template"
