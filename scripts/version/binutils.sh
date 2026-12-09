#!/bin/bash
set -e

readonly VERSION_DIR=$(dirname $(realpath $0))

if which jq 1>/dev/null 2>/dev/null; then
	${VERSION_DIR}/version.sh -n binutils -V -- ${@}
else
	version=$(ld.bfd --version | grep -Eo '[0-9]+\.[0-9]+' | head -1)
	case ${1} in
	--major)
		echo "${version}" | tr '.' ' ' | awk '{print $1}'
		;;
	--minor)
		echo "${version}" | tr '.' ' ' | awk '{print $2}'
		;;
	*)
		echo ${version}
		;;
	esac
fi
