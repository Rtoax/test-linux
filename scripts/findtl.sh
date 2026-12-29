#!/bin/bash
# The repository path for `test-linux` is determined entirely by my personal
# preference; I set it this way simply for my own convenience, as other
# repositories rely on certain features found within `test-linux`. Of course,
# you are free to change the path in `findtl.sh` however you like.
set -e

readonly GIT_TOPDIR=$(git rev-parse --show-toplevel 2>/dev/null || :)

# Use submodule first
if [[ ! -z ${GIT_TOPDIR} ]]; then
	if [[ -e ${GIT_TOPDIR}/test-linux/Makefile ]]; then
		TEST_LINUX_ROOT=${GIT_TOPDIR}/test-linux
	fi
fi

if [[ ! -d ${TEST_LINUX_ROOT} ]] && [[ -e ${HOME}/Git/tst-linux/Makefile ]]; then
	TEST_LINUX_ROOT=${HOME}/Git/tst-linux
fi

if [[ ! -d ${TEST_LINUX_ROOT} ]] && [[ -e ${HOME}/Git/test-linux/Makefile ]]; then
	TEST_LINUX_ROOT=${HOME}/Git/test-linux
fi

if [[ ! -d ${TEST_LINUX_ROOT} ]]; then
	echo >&2 "ERROR: not found test-linux in anywhere!"
	echo >&2 "ERROR: please clone test-linux or init submodule"
	exit 1
fi

echo ${TEST_LINUX_ROOT}
