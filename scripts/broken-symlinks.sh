#!/bin/bash
# Copyright (C) 2022-2026 Rong Tao. All rights reserved.
#
# see also scripts/git/hooks/pre-commit
#
set -e

readonly TEST_LINUX_ROOT_DIR=$(realpath $(dirname $(realpath $0))/..)

remove_broken_symlinks()
{
	find ${TEST_LINUX_ROOT_DIR} -type l -xtype l -delete
}

bad_way()
{
	local f
	local symlinks=( $(find ${TEST_LINUX_ROOT_DIR} -path ".git" -a -prune -o -type l -exec echo {} +) )
	for f in ${symlinks[@]}
	do
		real_f=$(realpath $f 2>/dev/null || true)
		if [[ ! -f $real_f ]] && [[ ! -d $real_f ]]; then
			echo "Broken-symlink: $f"
		fi
	done
}

good_way()
{
	local broken_symlinks=( $(find ${TEST_LINUX_ROOT_DIR} -xtype l) )
	if [[ ${broken_symlinks} ]]; then
		echo "Broken-symlink: ${broken_symlinks[@]}"
		return 1
	fi
}

good_way
