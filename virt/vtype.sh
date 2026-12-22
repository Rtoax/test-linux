#!/bin/bash
# WARNING: This script be called in git/hooks/prepare-commit-msg
#
# Display virtual type in stdin, empty if running on physical machine.
#
# Usage:
# ./vtype.sh
#	Host:		[empty]
#	Container:	podman
#	VM:		kvm
#
# ./vtype.sh cflags
#	Host:		-D__HOST__=1
#	Container:	-D__PODMAN__=1 -D__container__=1
#	VM:		-D__KVM__=1 -D__vm__=1
#
# Used by:
# - template/virt.mk
set -e

declare virttype
declare display_format

# Get virtual type
SYSTEMD_DETECT_VIRT=$(which systemd-detect-virt 2>/dev/null || :)
if [[ ${SYSTEMD_DETECT_VIRT} ]]; then
	virt=$( ${SYSTEMD_DETECT_VIRT} || : )
	if [[ ${virt} != none ]]; then
		virttype=${virt}
	fi
fi

for arg in ${@}
do
	case ${arg} in
	cflags)
		display_format=cflags
		;;
	*)
		echo >&2 "ERROR: unknown argument '${arg}'"
		exit 1
		;;
	esac
done

case ${display_format} in
cflags)
	if [[ -z ${virttype} ]]; then
		virttype=host
	fi
	cflags="-D__$(echo ${virttype} | tr 'a-z-' 'A-Z_')__=1"
	# TODO: add more container type
	if [[ " podman docker " =~ " ${virttype} " ]]; then
		cflags+=" -D__container__=1"
	elif [[ " kvm " =~ " ${virttype} " ]]; then
		cflags+=" -D__vm__=1"
	fi
	echo ${cflags}
	;;
*)
	if [[ ${virttype} ]] && [[ ${virttype} != none ]]; then
		echo ${virttype}
	fi
	;;
esac
