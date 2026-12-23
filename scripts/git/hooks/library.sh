#!/bin/bash
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Usage:
# [VERBOSE=1] source library.sh
# - VERBOSE: Enable verbose mode

export GIT_TOPDIR=$(git rev-parse --show-toplevel 2>/dev/null || :)
export GIT_HOOKS_ROOT=$(dirname $(readlink -f ${BASH_SOURCE[0]}))
export GIT_HOOKS_LIBRARY=${BASH_SOURCE[0]}

declare -a try_add try_del try_modify try_rename try_rename2 try_all

if [[ ${VERBOSE} ]]; then
	echo >&2 "GIT_TOPDIR=${GIT_TOPDIR}"
	echo >&2 "GIT_HOOKS_ROOT=${GIT_HOOKS_ROOT}"
	echo >&2 "GIT_HOOKS_LIBRARY=${GIT_HOOKS_LIBRARY}"
fi

# $1: is amend commit
git_file_status() {
	if [[ -n ${1} ]]; then
		git show --name-status --pretty=format: -M HEAD
	else
		git status --short
	fi
}

# $1: is amend commit
statistic_file_changes() {
	local is_amend=${1}

	pushd ${GIT_TOPDIR} >/dev/null
	try_add=( $(git_file_status ${is_amend} | grep ^A | awk '{print $2}' || true) )
	try_del=( $(git_file_status ${is_amend} | grep ^D | awk '{print $2}' || true) )
	try_modify=( $(git_file_status ${is_amend} | grep ^M | awk '{print $2}' || true) )
	try_rename=( $(git_file_status ${is_amend} | grep ^R | awk '{print $2}' || true) )
	if [[ ${is_amend} ]]; then
		# see:
		# $ git show --name-status --pretty=format: -M 60920230f9e89967d36f88e57560b83b5ea30836
		# ...
		# R100    tools/static_key/s-keys-master/.gitignore       tools/static_key/s-keys/.gitignore
		# ...
		try_rename2=( $(git_file_status ${is_amend} | grep ^R | awk '{print $3}' || true) )
	else
		# see:
		# $ git status --short
		# R  XXXXX -> YYYYY
		try_rename2=( $(git_file_status ${is_amend} | grep ^R | awk '{print $4}' || true) )
	fi
	if [[ ${#try_rename[@]} -ne ${#try_rename2[@]} ]]; then
		echo >&2 "ERROR: git list rename files wrong"
		echo >&2 "       From: '${try_rename[@]}'"
		echo >&2 "       To:   '${try_rename2[@]}'"
		git_file_status >&2
		exit 1
	fi

	try_del+=( ${try_rename[@]} )
	try_add+=( ${try_rename2[@]} )

	try_all=( ${try_add[@]} ${try_del[@]} ${try_modify[@]} ${try_rename[@]} ${try_rename2[@]})
	popd >/dev/null
}
