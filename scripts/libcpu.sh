#!/bin/bash
# SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
# Copyright (C) 2026 Rong Tao. All rights reserved.

readonly LIBCPU_VERSION="v0.0.1"
readonly LIBCPU_ROOT=$(dirname $(readlink -f ${BASH_SOURCE[0]}))

declare VIRT VIRT_TYPE CPU_THREAD_PRE_CORE CPU_VENDOR CPU_MODULE_NAME CPU_BIOS_MODULE_NAME MODULE_NAME

. ${LIBCPU_ROOT}/liblog.sh
. ${LIBCPU_ROOT}/libstring.sh

is_arch()
{
	local arches=( $@ )
	if [[ " ${arches[@]} " =~ " $(uname -m) " ]]; then
		echo YES
	fi
	return 0
}

cpu_is_hygon() {
	lscpu | grep -ow HygonGenuine
}

__get_cpu_vendor_module_name()
{
	if sudo --non-interactive true 2>&1 >/dev/null; then
		_sudo=sudo
	fi

	# See systemd-detect-virt(1)
	VIRT=
	VIRT_TYPE=$(systemd-detect-virt || :)
	[[ ${VIRT_TYPE} != none ]] && VIRT=${VIRT_TYPE}

	# Hyper-threading
	CPU_THREAD_PRE_CORE=$(lscpu | grep -e "Thread(s) per core" -e "每个核的线程数" | awk '{printf $NF}')

	CPU_VENDOR=$(lscpu | grep -e ^Vendor -e ^厂商 | awk '{print $3}')

	MODULE_NAME=
	CPU_MODULE_NAME=$( ${_sudo} lscpu | \
			grep -e '^Model name:' -e '型号名称' | \
			awk '{
				for(i = 3; i <= NF; i++) {
					if (i != NF)
						printf $i"_"
					else
						printf $i
				}
			}'
		)

	CPU_BIOS_MODULE_NAME=$( ${_sudo} lscpu | \
			grep -e '^BIOS Model name:' | \
			awk '{
				for(i = 4; i <= NF; i++) {
					# BIOS Model name:
					# Intel(R) Core(TM) i7-10710U CPU @ 1.10GHz To Be Filled By O.E.M. CPU @ 1.1GHz
					#                                           ^^^ strip
					if ($i == "To")
						break;
					if (i != NF)
						printf $i"_"
					else
						printf $i
				}
			}'
		)

	if [[ -z ${CPU_MODULE_NAME} ]] || [[ ${CPU_MODULE_NAME} == - ]]; then
		MODULE_NAME=${CPU_BIOS_MODULE_NAME}
	elif [[ ${#CPU_MODULE_NAME} -gt ${#CPU_BIOS_MODULE_NAME} ]]; then
		MODULE_NAME=${CPU_MODULE_NAME}
	elif [[ ${#CPU_MODULE_NAME} -le ${#CPU_BIOS_MODULE_NAME} ]]; then
		MODULE_NAME=${CPU_BIOS_MODULE_NAME}
	fi

	MODULE_NAME=$(__normalize_string ${MODULE_NAME})
}

get_cpu_vendor_module_name()
{
	local CONTAINER_CROSS_CPU_ARCH PROCESS_CROSS_CPU_ARCH
	local CURRENT_CPU_ARCH

	# use ENV first
	if [[ ${ENV_CPU_VENDOR_MODULE_NAME} ]]; then
		echo ${ENV_CPU_VENDOR_MODULE_NAME}
		return 0
	fi

	CURRENT_CPU_ARCH=$(uname -m)
	__get_cpu_vendor_module_name

	# If in cross-arch Container(podman, docker, systemd-nspawn), "uname -r"
	# and kernel architecture is different.
	if [[ ${VIRT} ]]; then
		case ${CURRENT_CPU_ARCH} in
		x86_64)
			CONTAINER_CROSS_CPU_ARCH=$(uname -r | grep -ow -e aarch64 -e arm64 || :)
			;;
		aarch64)
			CONTAINER_CROSS_CPU_ARCH=$(uname -r | grep -ow -e x86_64 -e amd64 || :)
			;;
		*)
			echo >&2 "ERROR: Not support ${CURRENT_CPU_ARCH}"
			exit 1
		esac
	# Running process with qemu-user command, like:
	#   qemu-aarch64-static ls.aarch64
	elif [[ ${CROSS_COMPILE} ]]; then
		case ${CURRENT_CPU_ARCH} in
		x86_64)
			PROCESS_CROSS_CPU_ARCH=aarch64
			;;
		aarch64)
			PROCESS_CROSS_CPU_ARCH=x86_64
			;;
		*)
			echo >&2 "ERROR: Not support ${CURRENT_CPU_ARCH}"
			exit 1
		esac
	fi

	# For example:
	#
	# GenuineIntel_Intel_R_Core_TM_i7-10710U_CPU_1.10GHz-HT-CROSS-aarch64-systemd-nspawn
	# ^^^^^^^^^^^^
	#              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
	#                                                   ^^^
	#                                                      ^^^^^^^^^^^^^^
	#                                                                     ^^^^^^^^^^^^^^

	echo -n $(__normalize_string ${CPU_VENDOR}_${MODULE_NAME})

	if [[ ${CPU_THREAD_PRE_CORE} -ge 2 ]]; then
		echo -n "-HT"
	fi

	if [[ ${CONTAINER_CROSS_CPU_ARCH} ]]; then
		echo -n "-CROSS-${CURRENT_CPU_ARCH}"
	fi

	echo -n ${PROCESS_CROSS_CPU_ARCH:+-CROSS-${PROCESS_CROSS_CPU_ARCH}-qemu-user}

	echo -n ${VIRT:+-${VIRT}}

	# print \n
	echo
}
