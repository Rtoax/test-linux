#!/bin/bash
set -e

readonly VERSION_DIR=$(dirname $(realpath $0))

if which jq 1>/dev/null 2>/dev/null; then
	${VERSION_DIR}/version.sh -n dracut -V -- ${@}
else
	# Centos 7 dracut 033-572.el7 not support --version
	version=$(dracut --version 2>&1 | grep -Eo '[0-9]+\-[0-9]+' || true)
	case ${1} in
	--major)
		echo "${version}" | tr '-' ' ' | awk '{print $1}'
		;;
	--minor)
		echo "${version}" | tr '-' ' ' | awk '{print $2}'
		;;
	*)
		echo ${version}
		;;
	esac
fi
