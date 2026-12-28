#!/bin/bash
# Good ostree commands
#
# Copyright (C) 2023-2026 Rong Tao. All rights reserved.
#
set -e

basearch=$(uname -m)

test_oci_archive=test.ociarchive
test_ref=ceaos/$basearch/coreos/stable
test_ostree=ostree


###############################################################################
## ostree-build test gen-ociarchive
__gen_oci_archive_usage__()
{
	echo -e "

   --ostree           specify ostree directory&name, default: $test_ostree
   --oci-archive      generate ociarchive file, default: $test_oci_archive
   --ref              specify reference, default: $test_ref

   -h, --help         show this help information
"
	exit ${1-0}
}

__gen_oci_archive_parse_arg__()
{
	local TEMP

	TEMP=$(getopt \
		--options h \
		--long help \
		--long ostree: \
		--long oci-archive: \
		--long ref: \
		-n $0 -- "$@")

	eval set -- "$TEMP"

	while true; do
		case $1 in
		-h | --help)
			shift
			__gen_oci_archive_usage__
			;;
		--ostree)
			shift
			test_ostree=$1
			shift
			;;
		--oci-archive)
			shift
			test_oci_archive=$1
			shift
			;;
		--ref)
			shift
			test_ref=$1
			shift
			;;
		--)
			shift
			break
			;;
		esac
	done
}

test_gen_oci_archive()
{
	local _ref=$test_ref
	local test_rootfs=test-rootfs
	local test_repo=ostree-test-repo


	rm -rf $test_rootfs $test_repo

	# Initializing an ostree repository
	mkdir -p $test_repo
	ostree init --repo="$test_repo" --mode=archive

	# Commit something
	mkdir $test_rootfs
	echo Hello World > $test_rootfs/hello.txt
	cp /etc/os-release $test_rootfs/os-release
	ostree --repo=$test_repo commit \
		-b $_ref \
		-s 'init' $test_rootfs

	# Generating ociarchive
	ostree container encapsulate \
		--repo=$test_repo \
		$_ref \
		oci-archive:$test_oci_archive:latest

	rm -rf $test_rootfs $test_repo
}

###############################################################################
## ostree-build test
__test__()
{
	case $1 in
		gen-ociarchive)
			test_gen_oci_archive "$@"
			;;
		clean)
			rm -rf $test_oci_archive
			;;
		*)
			echo "
test subcommands:

 gen-ociarchive    - generate oci-archive tar
 clean             - clean all test files
	"
	esac
}

###############################################################################
## ostree-build os build
declare -a os_build_pkg_list

__os_build_usage__()
{
	echo -e "
Usage: os-build

   -l, --pkglist      specify rpm package list (may be listed multiple times)

   -h, --help         show this help information
"
	exit ${1-0}
}

__os_build_parse_arg__()
{
	local TEMP
	TEMP=$(getopt \
		--options l:h \
		--long pkglist: \
		--long help \
		-n os-build -- "$@")

	eval set -- "$TEMP"

	while true; do
		case $1 in
		-l | --pkglist)
			shift
			os_build_pkg_list+=( "$1" )
			shift
			;;
		-h | --help)
			shift
			__os_build_usage__
			;;
		--)
			shift
			break
			;;
		esac
	done
}

## ostree-build os build
__os_build__()
{
	__os_build_parse_arg__ "$@"

	local workerdir=$(pwd)
	local ostreeroot=${workerdir}/ostreeroot
	local ostreerepo=${ostreeroot}/ostree
	local ostreerootfs=${ostreeroot}/rootfs

	local configroot=config
	local cfg_manifest=${configroot}/manifest.yaml

	local tmp_builddir=${workerdir}/tmp/build
	rm -rf ${tmp_builddir}
	mkdir -p ${tmp_builddir}

	# Init
	mkdir -p ${ostreerootfs}
	mkdir -p ${ostreerepo}

	# FIXME: Prepare some packages
	os_build_pkg_list+=( vim )

	# OSTree init
	ostree init --repo=${ostreerepo} --mode=archive
	#  This archive repo is transient, so lower the compression level to avoid
	#  burning excessive CPU.
	ostree --repo=${ostreerepo} config set archive.zlib-level 2

	flattened_manifest=${tmp_builddir}/manifest.json
	rpm-ostree compose tree --repo=${ostreerepo} --print-only ${cfg_manifest} > ${flattened_manifest}

	name=$(jq -r '.rojig.name' < "${flattened_manifest}")
	summary=$(jq -r '.rojig.summary' < "${flattened_manifest}")
	ref=$(jq -r '.ref//""' < "${flattened_manifest}")
	export name ref summary

	# Check required fields
	local required_fields=(
		"automatic-version-prefix"
	)
	for field in ${required_fields[@]}
	do
		if ! jq -re '."'"${field}"'"' < "${flattened_manifest}" >/dev/null; then
			echo "ERROR: Missing required field ${field}" 1>&2
			exit 1
		fi
	done

	# TODO: see cosa: prepare_build()
}

###############################################################################
## ostree-build os
__os__()
{
	case $1 in
		build)
			shift
			__os_build__ "$@"
			;;
		*)
			echo "
os subcommands:

 build             - build ostree based os tree
	"
	esac
}


###############################################################################
## ostree-build ostree ociarchive2ostree
__ociarchive2ostree_usage__()
{
	echo -e "
  Arguments:

   --oci-archive      specify ociarchive file, default: $test_oci_archive
   --ref              specify reference, default: $test_ref
   --ostree           specify ostree directory&name, default: $test_ostree

   -h, --help         show this help information

  Example:

   $ sudo ostree-build ostree ociarchive2ostree \\
        --oci-archive x86_64/CeaOS-22.09.2.20230731.dev.0-ostree.x86_64.ociarchive \\
        --ostree ostree \\
        --ref ceaos/x86_64/coreos/stable
"
	exit ${1-0}
}

__ociarchive2ostree_parse_arg__()
{
	local TEMP
	TEMP=$(getopt \
		--options h \
		--long help \
		--long oci-archive: \
		--long ref: \
		--long ostree: \
		-n $0 -- "$@")

	eval set -- "$TEMP"

	while true; do
		case $1 in
		-h | --help)
			shift
			__ociarchive2ostree_usage__
			;;
		--oci-archive)
			shift
			test_oci_archive=$1
			shift
			;;
		--ref)
			shift
			test_ref=$1
			shift
			;;
		--ostree)
			shift
			test_ostree=$1
			shift
			;;
		--)
			shift
			break
			;;
		esac
	done
}

ociarchive2ostree()
{
	__ociarchive2ostree_parse_arg__ "$@"

	[[ ! -e $test_oci_archive ]] && \
		echo "$test_oci_archive is not exist, run gen-ociarchive first" && \
		exit 1

	local tmp_ostree=ostree-test

	mkdir -p $tmp_ostree
	ostree init --repo="$tmp_ostree"

	ostree container unencapsulate \
		--repo $tmp_ostree \
		--write-ref $test_ref \
		ostree-unverified-image:oci-archive:./$test_oci_archive

	# Make a release archive mode ostree
	mkdir -p $test_ostree
	ostree init --repo=$test_ostree --mode=archive
	ostree --repo=$test_ostree pull-local $tmp_ostree $test_ref

	# MORE: login to CoreOS/CeaOS and execute the following commands to do the
	# upgrade.
	# sudo ostree remote add my-ostree http://ADDRESS/path/to/$test_ostree/ --no-gpg-verify
	# sudo rpm-ostree rebase -m my-ostree -b ceaos/aarch64/coreos/stable

	return 0
}

###############################################################################
## ostree-build ostree
__ostree__()
{
	case $1 in
		ociarchive2ostree)
			shift
			ociarchive2ostree "$@"
			;;
		*)
			echo "
ostree subcommands:

 ociarchive2ostree - swap ociarchive to OSTree
	"
	esac
}

###############################################################################
## ostree-build
__usage__()
{
	echo "
ostree-build

Subcommand:

 ostree          operate ostree
 os              operate system
 test            test something

Option args:

 -v, --verbose   show detail dur running
 -h, --help      show help info

Example:

 $ ostree-build -v ostree
"
}

cmd_build_ostree()
{
	case $1 in
	-v | --verbose)
		shift
		set -x
		;;
	-h | --help)
		shift
		__usage__
		;;
	esac

	case $1 in
	ostree)
		shift
		__ostree__ "$@"
		;;
	os)
		shift
		__os__ "$@"
		;;
	test)
		shift
		__test__ "$@"
		;;
	*)
		__usage__
		;;
	esac
}

cmd_build_ostree "$@"
