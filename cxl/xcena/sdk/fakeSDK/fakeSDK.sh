#!/bin/bash
set -e

readonly FAKESDK_ROOT=$(realpath $(dirname $(readlink $0)))

if [[ ! -e ${FAKESDK_ROOT}/libpxl.so ]]; then
	echo >&2 -e "\033[1;31mERROR: Build fakeSDK first\033[m"
	exit 1
fi

exec_one() {
	local PREFIX
	[[ -f $1 ]] && [[ -x $1 ]] && PREFIX=./
	LD_LIBRARY_PATH=${FAKESDK_ROOT} "${PREFIX}$@"
}

exec_one $@
