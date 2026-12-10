#!/bin/bash
# Centos7 GCC 4.8.5 not support -dumpfullversion argument

set -e

readonly VERSION_DIR=$(dirname $(realpath $0))

if which jq 1>/dev/null 2>/dev/null; then
	${VERSION_DIR}/version.sh -n gcc -V -- ${@}
else
	version=$(gcc -dumpversion | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+')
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
	* | --version)
		echo "${version}"
		;;
	esac
fi
