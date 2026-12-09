#!/bin/bash
set -e

readonly VERSION_DIR=$(dirname $(realpath $0))

if which jq 1>/dev/null 2>/dev/null; then
	${VERSION_DIR}/version.sh -n bpftool -V -- ${@}
else
	version=$(bpftool --version | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
	case ${1} in
	--major)
		echo "${version}" | tr '.' ' ' | awk '{print $1}'
		;;
	--minor)
		echo "${version}" | tr '.' ' ' | awk '{print $2}'
		;;
	--patchlevel)
		echo "${version}" | tr '.' ' ' | awk '{print $3}'
		;;
	*)
		echo ${version}
		;;
	esac
fi
