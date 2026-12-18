#!/bin/bash
# SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
# Copyright (C) 2026 Rong Tao. All rights reserved.

[[ ! -e /etc/os-release ]] && echo >&2 "Not found /etc/os-release" && exit 1

. /etc/os-release

readonly LIBOS_VERSION="v0.0.1"
readonly OS=${ID}
readonly OS_VERSION=${VERSION_ID}
readonly OSV="${OS}:${OS_VERSION}"

readonly DISTS_RHEL_LIKE=( fedora centos rhel almalinux openEuler cclinux
			opencloudos kylin tencentos rocky )
readonly DISTS_DEBIAN_LIKE=( debian ubuntu )
readonly DISTS_SUSE_LIKE=( suse opensuse opensuse-leap )
readonly DISTS_ALPINE_LIKE=( alpine )

# $@: operating system names, like: fedora rhel
# echo "YES" if matched
is_os_any_of()
{
	local oss=( $@ )
	if [[ " ${oss[@]} " =~ " ${OS} " ]] || \
	   [[ " ${oss[@]} " =~ " ${OSV} " ]]; then
		echo YES
	fi
	return 0
}

is_rhel_like()
{
	is_os_any_of ${DISTS_RHEL_LIKE[@]}
	return 0
}

is_debian_like()
{
	is_os_any_of ${DISTS_DEBIAN_LIKE[@]}
	return 0
}

# $1: [short|short-name]
#
# Referenced by:
# - scripts/version/distro.sh
get_distro_name() {
	local name_full name_short pretty_name ver_num

	name_full="${NAME}"
	name_short="${ID}"
	pretty_name="${PRETTY_NAME}"

	if [[ ${DEBIAN_VERSION_FULL} ]]; then
		ver_num=${DEBIAN_VERSION_FULL}
	else
		if [[ ${VERSION_ID} ]]; then
			ver_num=${VERSION_ID}
		elif [[ ${VERSION} ]]; then
			ver_num="$(echo ${VERSION} | grep -Eo -e '[0-9]+\.[0-9]+' -e '[0-9]+')"
		fi
	fi

	case $1 in
	short)
		echo "${name_short}${ver_num}"
		;;
	short-name)
		echo "${name_short}"
		;;
	*)
		if [[ -z ${pretty_name} ]]; then
			echo "${name_full} ${ver_num}"
		else
			echo "${pretty_name}"
		fi
		;;
	esac
}
