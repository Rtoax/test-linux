#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2022-2026 Rong Tao. All rights reserved.
# This script use to install packages on Debian/RHEL like operate system.
#
# This script is part of test-linux [1], of course, you could run this script
# anywhere, not only in test-linux.
#
# [1] https://github.com/rtoax/test-linux.git
#
# Useful 3rd tools:
# - https://motrix.app/download
# - https://code.visualstudio.com/docs/setup/linux
# - https://www.drawio.com/, https://github.com/jgraph/drawio-desktop/releases/
# - https://www.wps.com/office/linux/
#
set -e

readonly WHERE_AM_I=$(dirname $(realpath $0))

. ${WHERE_AM_I}/libcpu.sh
. ${WHERE_AM_I}/liblog.sh
. ${WHERE_AM_I}/libos.sh

readonly prog=inst-deps
readonly ROOT_DIRECTORY=$(dirname $(realpath $0))

declare -a dnf_args apt_args apk_args zypper_args
declare -a pkgs_inst pkgs_compiler pkgs_desktop pkgs_bench pkgs_math pkgs_db
declare -a pkgs_storage pkgs_net pkgs_container pkgs_virt pkgs_base pkgs_fs
declare -a pkgs_media pkgs_build pkgs_devel pkgs_docs pkgs_video pkgs_boot
declare -a pkgs_rdma pkgs_ostree pkgs_cloud
declare -a pkgs_cxl pkgs_ai pkgs_gpu pkgs_cuda pkgs_rocm

declare -a pkgs_skip

declare -a enable_srvs
declare -a enable_m32

declare verbose dry_run force

if [[ $(is_os_any_of centos:7) ]]; then
	dnf() {
		yum "${@}"
	}
fi

readonly VIRT_TYPE=$(systemd-detect-virt 2>/dev/null || :)
readonly IS_PHY=$( [[ ${VIRT_TYPE} == none ]] && echo YES || :)
readonly IS_DNF5="$(dnf --version 2>/dev/null | grep -woi dnf5 | uniq)"

declare have_base have_upgrade have_ai have_cuda have_rocm have_gpu have_fs \
	have_pip have_compiler have_build have_docs have_devel have_container \
	have_virt have_desktop have_math have_media have_bench have_db \
	have_storage have_net have_video have_boot have_rdma have_cxl \
	have_ostree have_cloud

declare have_services have_3rd_party

has_pkgs() {
	echo ${have_base}${have_compiler}${have_build}${have_docs}${have_devel}${have_container}${have_virt}${have_pip}${have_desktop}${have_math}${have_media}${have_bench}${have_net}${have_fs}${have_ai}${have_gpu}${have_cuda}${have_db}${have_storage}${have_3rd_party}${have_video}${have_boot}${have_rdma}${have_cxl}${have_services}${have_rocm}${have_ostree}${have_cloud}
}

enable_all()
{
	have_base=YES
	have_compiler=YES
	have_build=YES
	have_docs=YES
	have_devel=YES
	have_container=YES
	have_virt=YES
	have_cloud=YES
	have_pip=YES
	have_desktop=YES
	have_math=YES
	have_media=YES
	have_bench=YES
	have_net=YES
	have_fs=YES
	have_ai=YES
	have_gpu=YES
	have_cuda=YES
	have_rocm=YES
	have_db=YES
	have_storage=YES
	#have_3rd_party=YES
	#not set video for --all
	#have_video=YES
	have_boot=YES
	have_rdma=YES
	have_ostree=YES
	have_cxl=YES
	have_services=YES
}

enable_auto()
{
	if [[ -z $(has_pkgs) ]]; then
		return 0
	fi

	if [[ $(systemctl get-default || :) == graphical.target ]]; then
		have_desktop=YES
		have_media=YES
	fi
}

goodbye()
{
	if [[ -z $(has_pkgs) ]]; then
		exit 0
	fi
	local ret=$?
	if [[ ${ret} != 0 ]]; then
		echo >&2 -e "\033[1;31mRunning ${prog} failed!\033[m"
		if [[ ${force} ]]; then
			exit 0
		else
			exit ${ret}
		fi
	else
		echo >&2 -e "\033[1;32mRunning ${prog} success!\033[m"
		exit 0
	fi
}
trap goodbye EXIT

inst_eval()
{
	if [[ -z ${dry_run} ]]; then
		echo >&2 -e "\033[1;32mStartup: $@\033[m"
		eval "$@"
		echo >&2 -e "\033[1;33mDone: $@\033[m"
	else
		echo "$@"
	fi
}

dnf_upgrade()
{
	inst_eval dnf up ${dnf_args[@]} -y --allowerasing --nobest || {
		warning "Failed to upgrade"
		true
	}
}

apt_upgrade()
{
	inst_eval apt update -y || :
	inst_eval apt list --upgradable | cat || :
	inst_eval apt upgrade --fix-missing -y || {
		warning "Failed to upgrade"
		true
	}
	inst_eval apt autoremove -y || :
}

apk_upgrade()
{
	inst_eval apk upgrade -y || {
		warning "Failed to upgrade"
		true
	}
}

zypper_upgrade()
{
	inst_eval zypper update -y || {
		warning "Failed to upgrade"
		true
	}
}

dnf_install()
{
	inst_eval dnf install -y ${dnf_args[@]} ${@}
}

apt_install()
{
	local apt_pkgs=( ${@} )

	# Filter out non-exist packages
	if [[ ${force} ]]; then
		apt_pkgs=( $(echo "${@}" | tr ' ' '\n' | \
				while read pkg;	\
				do apt-cache show "$pkg" &>/dev/null && \
					echo "$pkg"; \
				done) )
	fi
	inst_eval apt install -y ${apt_args[@]} ${apt_pkgs[@]}
}

apk_install()
{
	inst_eval apk add ${apk_args[@]} ${@}
}

zypper_install()
{
	inst_eval zypper install -y ${zypper_args[@]} ${@}
}

dnf_remove()
{
	local ARGS=$(echo ${dnf_args[@]} | sed 's/--allowerasing//g' \
			| sed 's/--skip-broken//g')
	inst_eval dnf remove -y ${ARGS} ${@}
}

apt_remove()
{
	inst_eval apt remove -y ${apt_args[@]} ${@}
}

apk_remove()
{
	inst_eval apk del ${apk_args[@]} ${@}
}

zypper_remove()
{
	inst_eval zypper remove -y ${zypper_args[@]} ${@}
}

os_operator()
{
	local operator=$1
	shift

	local _os_=${OS}

	if [[ " ${DISTS_RHEL_LIKE[@]} " =~ " ${_os_} " ]]; then
		case ${operator} in
		upgrade) dnf_upgrade ;;
		install) dnf_install "${@}" ;;
		remove) dnf_remove "${@}" ;;
		packages) dnf_add_packages "${@}" ;;
		esac
	elif [[ " ${DISTS_DEBIAN_LIKE[@]} " =~ " ${_os_} " ]]; then
		case ${operator} in
		upgrade) apt_upgrade ;;
		install) apt_install "${@}" ;;
		remove) apt_remove "${@}" ;;
		packages) apt_add_packages "${@}" ;;
		esac
	elif [[ " ${DISTS_SUSE_LIKE[@]} " =~ " ${_os_} " ]]; then
		case ${operator} in
		upgrade) zypper_upgrade ;;
		install) zypper_install "${@}" ;;
		remove) zypper_remove "${@}" ;;
		packages) zypper_add_packages "${@}" ;;
		esac
	elif [[ " ${DISTS_ALPINE_LIKE[@]} " =~ " ${_os_} " ]]; then
		case ${operator} in
		upgrade) apk_upgrade ;;
		install) apk_install "${@}" ;;
		remove) apk_remove "${@}" ;;
		packages) apk_add_packages "${@}" ;;
		esac
	else
		error "Unknown OS ${OS}"
	fi
}

os_upgrade()
{
	os_operator upgrade "${@}"
}

os_install()
{
	os_operator install "${@}"
}

os_remove()
{
	os_operator remove "${@}"
}

os_packages()
{
	os_operator packages "${@}"
}

[[ ! -e /etc/os-release ]] && error "No /etc/os-release found"
[[ ! -e /usr/bin/getopt ]] && warning "Not found getopt, try install util-linux first" && {
	os_install util-linux
}

__usage__()
{
	echo -e "
NAME
	${prog} - Install depends for test-linux or deploy

SYNOPSIS
	${prog} [--dry-run] [--all] -- [extra-args]

DESCRIPTION
	Install various dependencies.

ARGUMENT
	--all              all but no 3rd

	--base             install basic pkgs
	--compilers        install compilers, such as rust java
	--build            install package builders, such as meson ninja
	--docs             install document packages, such as python3-sphinx
	--devel            install development packages, such as zlib-devel
	--container        install container relate packages, such as podman
	--desktop          install desktop relate packages
	--math             install math relate packages
	--media            install media relate packages
	--bench            install benchmark relate packages
	--db               install database relate packages
	--storage          install storage relate packages
	--net              install network relate packages
	--virt             install virtualization relate packages
	--cloud            install cloud[-native] relate packages
	--fs               install filesystem relate packages
	--ai               install AI relate packages
	--gpu              install GPU relate packages
	--cuda             install CUDA relate packages
	--rocm             install ROCm relate packages
	--video            install video relate software, such as video editor
	--boot             install boot/bootloader relate software
	--rdma             install RDMA relate software
	--ostree           install OSTree relate software

	--cxl              install CXL relate software

	--srvs             enable systemd services
	--m32              enable M32 (i686, etc.)

	--3rd              get third party software packages above

	--noup,--noupgrade skip upgrade

	--pip, --nopip     install python pip wheel packages or skip even --all

	-k, --skip-pkg     skip package (maybe list mutiple)
	-u, --dry-run      only show commands

	-v, --verbose      run with verbose mode
	-h, --help         show this help information
	-f, --force        force install

EXAMPLES
	# force install all
	${prog} --all --force

	# skip perf and dry-run and force-run
	${prog} -k perf -u -f

SEE ALSO
	gcc(1), etc.
"
	exit ${1-0}
}

TEMP_ARGS=$(getopt --options uvhfk: \
	--long all \
	--long base \
	--long noup --long noupgrade \
	--long fs \
	--long compilers \
	--long build \
	--long docs \
	--long devel \
	--long container \
	--long virt \
	--long cloud \
	--long pip --long nopip \
	--long desktop \
	--long math \
	--long media \
	--long bench \
	--long db \
	--long storage \
	--long video \
	--long ai \
	--long gpu \
	--long cuda \
	--long rocm \
	--long boot \
	--long rdma \
	--long ostree \
	--long net \
	--long cxl \
	--long 3rd \
	--long srvs \
	--long m32 \
	--long skip-pkg: \
	--long dry-run \
	--long verbose \
	--long help \
	--long force \
	--name ${prog} -- "$@")

eval set -- "$TEMP_ARGS"

while true; do
	case $1 in
	-h | --help)
		shift
		__usage__
		;;
	--all)
		shift
		enable_all
		;;
	--m32)
		shift
		enable_m32=YES
		;;
	--noup | --noupgrade)
		shift
		have_upgrade=""
		;;
	--base)
		shift
		have_base=YES
		;;
	--fs)
		shift
		have_fs=YES
		;;
	--ai)
		shift
		have_ai=YES
		;;
	--cuda)
		shift
		have_cuda=YES
		;;
	--rocm)
		shift
		have_rocm=YES
		;;
	--gpu)
		shift
		have_gpu=YES
		;;
	--compilers)
		shift
		have_compiler=YES
		;;
	--build)
		shift
		have_build=YES
		;;
	--docs)
		shift
		have_docs=YES
		;;
	--devel)
		shift
		have_devel=YES
		;;
	--container)
		shift
		have_container=YES
		;;
	--virt)
		shift
		have_virt=YES
		;;
	--cloud)
		shift
		have_cloud=YES
		;;
	--desktop)
		shift
		have_desktop=YES
		;;
	--math)
		shift
		have_math=YES
		;;
	--media)
		shift
		have_media=YES
		;;
	--bench)
		shift
		have_bench=YES
		;;
	--db)
		shift
		have_db=YES
		;;
	--storage)
		shift
		have_storage=YES
		;;
	--video)
		shift
		have_video=YES
		;;
	--boot)
		shift
		have_boot=YES
		;;
	--rdma)
		shift
		have_rdma=YES
		;;
	--ostree)
		shift
		have_ostree=YES
		;;
	--net)
		shift
		have_net=YES
		;;
	--3rd)
		shift
		have_3rd_party=YES
		;;
	--cxl)
		shift
		have_cxl=YES
		;;
	--srvs)
		shift
		have_services=YES
		;;
	--pip)
		shift
		have_pip=YES
		;;
	--nopip)
		shift
		have_pip=
		;;
	-k | --skip-pkg)
		shift
		pkgs_skip+=( $1 )
		shift
		;;
	-u | --dry-run)
		shift
		dry_run=YES
		;;
	-f | --force)
		shift
		force=YES
		;;
	-v | --verbose)
		shift
		verbose=YES
		;;
	--)
		shift
		break
		;;
	esac
done

if [[ -z $(has_pkgs) ]]; then
	warning "nothing to do, see --help"
	exit 0
fi

echo "OS: ${OS}"
echo "OSV: ${OSV}"
echo "VIRT: ${VIRT_TYPE} (IS_PHY: ${IS_PHY})"

if [[ ${verbose} ]]; then
	export PS4='+${BASH_SOURCE}:${LINENO}:${FUNCNAME[0]}: '
	set -x
fi

enable_auto

# Install extra software package repo
case ${OS} in
centos|rhel|almalinux|rocky)
	# riscv not support epel
	if [[ -z "$(is_os_any_of centos:7)" ]] && \
	   [[ $(uname -m) != riscv64 ]]; then
		os_install epel-release
	fi
	;;
fedora)
	os_install apt
	# I don't like use nano editor
	os_remove nano-default-editor
	;;
esac

pkgs_base+=( acpi )
pkgs_base+=( acpitool )
pkgs_base+=( aha )
pkgs_base+=( autoconf-archive )
pkgs_base+=( bash-completion )
pkgs_base+=( bat )                  # highlight cat(1)
pkgs_base+=( bc )
pkgs_base+=( black  )
pkgs_base+=( blktrace )
if ! [[ $(is_os_any_of ubuntu) ]]; then
	pkgs_base+=( bpftool )
fi
pkgs_base+=( bpftrace )
pkgs_base+=( cargo )                # The Rust package manager
pkgs_base+=( codespell )
pkgs_base+=( coreutils )
pkgs_base+=( cowsay )
pkgs_base+=( cpuid )
if [[ $(is_os_any_of fedora:43) ]]; then
	pkgs_skip+=( cpuid )
fi
pkgs_base+=( cscope )
pkgs_base+=( dialog kdialog )
pkgs_base+=( dwz )                  # DWARF optimization and duplicate removal tool
pkgs_base+=( dwarves )              # pahole
pkgs_base+=( efivar )               # UEFI
pkgs_base+=( elfutils )             # eu- prefix tools
pkgs_base+=( evtest )               # Input device event monitor and query tool
pkgs_base+=( expect )
pkgs_base+=( flatpak )
pkgs_base+=( gdb cgdb )
pkgs_base+=( git )
pkgs_base+=( git-email )
pkgs_base+=( gperf )
pkgs_base+=( hostname )
pkgs_base+=( htop )
pkgs_base+=( hwloc )
pkgs_base+=( indent )
pkgs_base+=( inotify-tools )        # inotifywatch, ...
pkgs_base+=( ipmitool )
pkgs_base+=( jq )
pkgs_base+=( lshw )
pkgs_base+=( lsof )
pkgs_base+=( make cmake )
pkgs_base+=( mokutil )              # UEFI
pkgs_base+=( nasm )
if [[ $(is_os_any_of fedora:40 fedora:41 fedora:42 fedora:43 fedora:44 ubuntu:24.04 ubuntu:25.10) ]]; then
	pkgs_base+=( fastfetch )
	pkgs_base+=( procs )
	pkgs_base+=( procinfo procinfo-ng )
	if [[ $(is_os_any_of fedora:42 fedora:43) ]]; then
		pkgs_skip+=( neofetch )
	fi
	if [[ $(is_os_any_of fedora:43) ]]; then
		pkgs_skip+=( procinfo-ng )
	fi
fi
pkgs_base+=( neofetch )
pkgs_base+=( numactl )              # numastat
pkgs_base+=( nvme-cli )             # nvme
pkgs_base+=( opencl-headers )
pkgs_base+=( openssl )
pkgs_base+=( pkg-config )
pkgs_base+=( powertop ) # power consumption and power management diagnosis tool
pkgs_base+=( psmisc )
pkgs_base+=( python3-pip )          # pip wheel
pkgs_base+=( python3-psutil )
pkgs_base+=( python3-pyroute2 )     # pyroute2
pkgs_base+=( python3-yapf )
pkgs_base+=( smem )
pkgs_base+=( socat )
pkgs_base+=( sparse )               # sparse
pkgs_base+=( strace )
pkgs_base+=( smartmontools )        # smartctl
pkgs_base+=( sysstat )
pkgs_base+=( texinfo )
pkgs_base+=( tmux )
pkgs_base+=( trace-cmd )
pkgs_base+=( tree )
pkgs_base+=( util-linux )           # wipefs, etc.
pkgs_base+=( uuid )
pkgs_base+=( valgrind )
pkgs_base+=( vim )
pkgs_base+=( xterm )                # resize
pkgs_base+=( xxd )
pkgs_base+=( yq )

pkgs_boot+=( efibootmgr )           # UEFI
pkgs_boot+=( systemd-ukify )

pkgs_compiler+=( automake )
pkgs_compiler+=( bison )
pkgs_compiler+=( byacc )
pkgs_compiler+=( clang )
pkgs_compiler+=( flex )
pkgs_compiler+=( gcc )
pkgs_compiler+=( lld )                    # ELF linker from the LLVM project
pkgs_compiler+=( llvm )                   # llvm-as llvm-dis llc
if [[ $(is_os_any_of debian:12 debian:13 ubuntu:25.04 fedora:42) ]]; then
	pkgs_compiler+=( hipcc )
fi
if [[ $(is_os_any_of debian:12 debian:13 ubuntu:25.04) ]]; then
	pkgs_cuda+=( nvidia-cuda-toolkit )
fi
if [[ $(is_os_any_of fedora:43) ]]; then
	pkgs_rocm+=( rocm )
fi

pkgs_devel+=( patchelf ) # https://github.com/NixOS/patchelf
pkgs_devel+=( i2c-tools )

add_cross_compiler()
{
	if [[ ! $(is_arch aarch64) ]]; then
		pkgs_compiler+=( binutils-aarch64-linux-gnu )
		pkgs_compiler+=( gcc-aarch64-linux-gnu )
	fi
	if [[ ! $(is_arch arm) ]] && [[ ! $(is_os_any_of debian:13) ]] &&
	   [[ ! $(is_os_any_of ubuntu:25.04) ]]; then
		pkgs_compiler+=( binutils-arm-linux-gnu )
		pkgs_compiler+=( gcc-arm-linux-gnu )
	fi
	if [[ ! $(is_arch riscv64) ]]; then
		pkgs_compiler+=( binutils-riscv64-linux-gnu )
		pkgs_compiler+=( gcc-riscv64-linux-gnu )
	fi
	if [[ ! $(is_arch x86_64) ]]; then
		pkgs_compiler+=( binutils-x86_64-linux-gnu )
		pkgs_compiler+=( gcc-x86_64-linux-gnu )
	fi
}

pkgs_build+=( makeself )
pkgs_build+=( meson )

pkgs_container+=( buildah )
pkgs_container+=( conmon )
# Kylin V10 use docker-engine
if [[ $(is_os_any_of kylin:V10) ]]; then
	pkgs_container+=( docker-engine )
else
	pkgs_container+=( containerd )
fi
pkgs_container+=( crun )
pkgs_container+=( debootstrap ) # make rootfs
pkgs_container+=( lxc )
pkgs_container+=( multistrap ) # make rootfs
pkgs_container+=( podman )
pkgs_container+=( podman-docker )
pkgs_container+=( runc )
# Command line utility to inspect images and repositories directly on Docker
# registries without the need to pull them.
pkgs_container+=( skopeo )
pkgs_container+=( systemd-container )

pkgs_docs+=( asciidoc )
pkgs_docs+=( gettext )
pkgs_docs+=( latexmk )
pkgs_docs+=( mkdocs )
pkgs_docs+=( texlive )

pkgs_virt+=( virt-manager )
pkgs_virt+=( virt-v2v )
pkgs_virt+=( virtiofsd )
#pkgs_virt+=( wine )

pkgs_cloud+=( grafana )
pkgs_cloud+=( node-exporter )
pkgs_cloud+=( prometheus )

# Benchmark
pkgs_bench+=( fio )
pkgs_bench+=( iperf )
pkgs_bench+=( sysbench )

pkgs_ostree+=( ostree )
pkgs_ostree+=( rpm-ostree )

pkgs_media+=( inkscape ) # vector graphics editor
pkgs_media+=( translate-shell )
pkgs_media+=( vlc )
pkgs_media_3rd+=()

# Desktop Packages
pkgs_desktop+=( gimp )
pkgs_desktop+=( gitk )
pkgs_desktop+=( gnome-extensions-app ) # Make wechat could minimal to toolbar.
pkgs_desktop+=( gnome-remote-desktop )
pkgs_desktop+=( gnome-shell-extension-appindicator )
pkgs_desktop+=( gnome-tweaks )
pkgs_desktop+=( gnuplot )
pkgs_desktop+=( ksnip )
pkgs_desktop+=( libreoffice )
pkgs_desktop+=( libreoffice-calc )
pkgs_desktop+=( libreoffice-draw )
pkgs_desktop+=( libreoffice-math )
pkgs_desktop+=( libreoffice-writer )
pkgs_desktop+=( putty )
pkgs_desktop+=( python3-matplotlib )
pkgs_desktop+=( shutter )
pkgs_desktop+=( terminator )
pkgs_desktop+=( thunderbird )
pkgs_desktop+=( ttyplot )
pkgs_desktop+=( wayland-utils )
pkgs_desktop+=( weston )
pkgs_desktop+=( wireshark )
pkgs_desktop+=( xrdp )
enable_srvs+=( xrdp.service )
if [[ $(is_os_any_of fedora) ]]; then
	pkgs_desktop+=( dolphin ) # File Browser
fi

if [[ $(is_rhel_like) ]] && [[ ${have_3rd_party} ]]; then
	if [[ ! -e /etc/yum.repos.d/scootersoftware.repo ]]; then
		cat <<-EOF | tee /etc/yum.repos.d/scootersoftware.repo
		[scootersoftware]
		name=Scooter Software
		baseurl=https://www.scootersoftware.com/bcompare5
		enabled=1
		gpgcheck=1
		gpgkey=https://www.scootersoftware.com/RPM-GPG-KEY-scootersoftware
		EOF
	fi
	pkgs_desktop+=( bcompare )

	if [[ ! -e /etc/yum.repos.d/vscode.repo ]]; then
		cat <<-EOF | tee /etc/yum.repos.d/vscode.repo
		[vscode]
		name=Visual Studio Code
		baseurl=https://packages.microsoft.com/yumrepos/vscode
		enabled=1
		gpgcheck=1
		gpgkey=https://packages.microsoft.com/keys/microsoft.asc
		EOF
	fi
	pkgs_desktop+=( code )

	if [[ ! -e /etc/yum.repos.d/google-chrome.repo ]]; then
		cat <<-EOF | tee /etc/yum.repos.d/google-chrome.repo
		[google-chrome]
		name=google-chrome
		baseurl=https://dl.google.com/linux/chrome/rpm/stable/\$basearch/
		enabled=1
		gpgcheck=1
		gpgkey=https://dl.google.com/linux/linux_signing_key.pub
		EOF
	fi
	pkgs_desktop+=( google-chrome-stable )

elif [[ $(is_debian_like) ]] && [[ ${have_3rd_party} ]]; then
	wget http://www.linuxidc.com/files/repo/google-chrome.list \
		-P /etc/apt/sources.list.d/

	if [[ $(is_os_any_of ubuntu:25.04) ]]; then
		wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | \
			gpg --dearmor -o /usr/share/keyrings/linux_signing_key.pub
		# Then, add deb [signed-by=/usr/share/keyrings/linux_signing_key.pub arch=amd64]
	else
		wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | \
			apt-key add -
	fi

	apt install -y google-chrome-stable
fi

# Database
pkgs_db+=( memcached )
pkgs_db+=( postgresql )
pkgs_db+=( redis )

# Filesystem
pkgs_fs+=( attr )
if [[ $(is_os_any_of ubuntu:22.04) ]]; then
	pkgs_fs+=( fuse3 )
else
	pkgs_fs+=( fuse )
fi
pkgs_fs+=( xfsprogs )

# AI
pkgs_ai+=( python3-matplotlib )
pkgs_ai+=( python3-pillow )

# Storage
pkgs_storage+=( lvm2 )
pkgs_storage+=( iotop )
pkgs_storage+=( mdadm ) # manage MD devices aka Linux Software RAID
pkgs_storage+=( nbdkit )
pkgs_storage+=( ndctl ) # for nvdimm/libndctl

pkgs_net+=( ethtool )
pkgs_net+=( ifstat )
pkgs_net+=( net-tools ) # netstat
pkgs_net+=( rsync )
pkgs_net+=( tcpdump )

pkgs_cxl+=( ndctl )

# openshot: Crashed at first time
#pkgs_video+=( openshot )
#pkgs_video+=( pitivi )

if [[ ${have_upgrade} ]]; then
	os_upgrade
fi

dnf_add_packages()
{
	pkgs_boot+=( libsmbios )
	pkgs_boot+=( smbios-utils )
	if [[ $(is_arch aarch64) ]]; then
		pkgs_boot+=( shim-aa64 )
		pkgs_boot+=( shim-unsigned-aarch64 )
	elif [[ $(is_arch x86_64) ]]; then
		pkgs_boot+=( shim-x64 )
		pkgs_boot+=( shim-unsigned-x64 )
		pkgs_boot+=( shim-ia32 )
		pkgs_boot+=( shim-unsigned-ia32 )

		if [[ ${enable_m32} ]]; then
			pkgs_base+=( glibc.i686 )
			pkgs_base+=( glibc-devel.i686 )
			pkgs_base+=( glibc-static.i686 )
		fi

		pkgs_bench+=( memtest86+ )
	fi
	if [[ $(is_os_any_of fedora) ]]; then
		pkgs_bench+=( flamegraph )
		pkgs_bench+=( flamegraph-demos )
		pkgs_bench+=( flamegraph-stackcollapse )
		pkgs_bench+=( flamegraph-stackcollapse-perf )
		pkgs_bench+=( flamegraph-stackcollapse-php )
	fi

	pkgs_base+=( acpica-tools )
	pkgs_base+=( bcc )
	pkgs_base+=( binutils-devel )
	pkgs_base+=( capstone )
	pkgs_base+=( capstone-devel )       # Capstone is a disassembly framework
	pkgs_base+=( cereal-devel )
	pkgs_base+=( clang-devel )
	pkgs_base+=( cloc )
	pkgs_base+=( crash )
	pkgs_base+=( dbus-devel )           # D-Bus
	pkgs_base+=( dtc )                  # device tree
	pkgs_base+=( elfutils-devel )
	pkgs_base+=( elfutils-libelf-devel )
	pkgs_base+=( fortune )
	pkgs_base+=( git-clang-format )
	pkgs_base+=( git-subtree )
	pkgs_base+=( glibc-common )
	pkgs_base+=( glibc-static )
	pkgs_base+=( glibc-utils )
	pkgs_base+=( gmp-devel )
	pkgs_base+=( gnupg2 )
	pkgs_base+=( golang-github-cilium-ebpf )
	pkgs_base+=( gperftools-devel )
	pkgs_base+=( grub2-tools-minimal grub2-tools-extra )
	pkgs_base+=( gtest-devel gmock-devel )
	pkgs_base+=( hwloc-gui )            # lstopo
	pkgs_base+=( iproute )              # ss, ip, vdpa
	pkgs_base+=( iproute-tc )           # tc
	pkgs_base+=( iptables-devel )
	pkgs_base+=( jemalloc-devel )
	pkgs_base+=( kernel-devel )         # kernel
	pkgs_base+=( kernel-headers )       # kernel
	pkgs_base+=( kernel-modules )       # modules
	pkgs_base+=( kernel-modules-extra ) # modules, ocfs2, etc.
	pkgs_base+=( libattr-devel )
	pkgs_base+=( libcap-ng )
	pkgs_base+=( libcap-ng-utils )
	pkgs_base+=( libdwarf-tools )       # dwarfdump
	pkgs_base+=( libedit-devel )
	pkgs_base+=( libpcap-devel )
	pkgs_base+=( libpwquality )
	pkgs_base+=( libseccomp-devel )
	pkgs_base+=( libselinux-devel )     # SELinux
	pkgs_base+=( libunwind-devel )      # Unwind
	pkgs_base+=( liburing-devel )       # uring
	pkgs_base+=( libxml2-devel )
	pkgs_base+=( lksctp-tools-devel )   # SCTP
	pkgs_base+=( lldb-devel )
	pkgs_base+=( llvm-devel )
	pkgs_base+=( lsb_release )
	pkgs_base+=( lm_sensors )
	pkgs_base+=( ltrace )               # ltrace
	pkgs_base+=( mmc )                  # mmc
	pkgs_base+=( mpich mpich-devel )    # mpi
	pkgs_base+=( mpfr-devel )
	pkgs_base+=( ncurses-devel )
	pkgs_base+=( ncurses-static )
	pkgs_base+=( notcurses-devel )
	pkgs_base+=( notcurses-static )
	pkgs_base+=( notcurses-utils )
	pkgs_base+=( OpenIPMI )
	pkgs_base+=( openmpi openmpi-devel )
	pkgs_base+=( openssl-devel )
	pkgs_base+=( parallel )
	pkgs_base+=( pam )                  # /etc/security/limits.conf
	pkgs_base+=( pam-devel )
	pkgs_base+=( perf )
	pkgs_base+=( procps-ng )            # free, ps, pidof, top, etc.
	pkgs_base+=( python3-dbus ) # D-Bus
	pkgs_base+=( python3-scapy )
	pkgs_base+=( readline-devel )
	pkgs_base+=( scl-utils )
	pkgs_base+=( sg3_utils )            # sg_inq, etc.
	pkgs_base+=( shadow-utils )
	pkgs_base+=( systemd-udev )         # coredumpctl
	pkgs_base+=( vim-default-editor )
	pkgs_base+=( which )
	pkgs_base+=( xz-devel )

	pkgs_bench+=( iperf3 )
	pkgs_bench+=( rtla )

	pkgs_ai+=( python3-torch )
	pkgs_ai+=( python3-torchvision )

	pkgs_cloud+=( butane )
	pkgs_cloud+=( ignition )

	pkgs_rdma+=( libibverbs )
	pkgs_rdma+=( libibverbs-utils )
	pkgs_rdma+=( rdma-core-devel )
	pkgs_rdma+=( rdma-core )

	pkgs_gpu+=( libdrm-devel )

	# Filesystem
	pkgs_fs+=( e2fsprogs )              # badblocks
	pkgs_fs+=( fuse-devel )
	pkgs_fs+=( ocfs2-tools )
	pkgs_fs+=( overlayfs-tools )
	pkgs_fs+=( xfsprogs-devel )         # xfs
	pkgs_fs+=( funionfs )
	pkgs_fs+=( fuse-sshfs )

	# Cross compile packages
	pkgs_compiler+=( annobin-annocheck )
	pkgs_compiler+=( binutils-gold )
	pkgs_compiler+=( compiler-rt )
	# https://gcc.gnu.org/wiki/BPFBackEnd
	pkgs_compiler+=( gcc-bpf-unknown-none )
	pkgs_compiler+=( gcc-c++ )
	pkgs_compiler+=( golang )
	pkgs_compiler+=( gprof2dot )
	pkgs_compiler+=( libasan )
	pkgs_compiler+=( libasan-static )
	pkgs_compiler+=( libatomic )
	if [[ ${enable_m32} ]]; then
		pkgs_compiler+=( libatomic.i686 )
	fi
	pkgs_compiler+=( liblsan )
	pkgs_compiler+=( liblsan-static )
	pkgs_compiler+=( libstdc++-devel )
	pkgs_compiler+=( libtsan )
	pkgs_compiler+=( libtsan-static )
	pkgs_compiler+=( libubsan )
	pkgs_compiler+=( lua )
	pkgs_compiler+=( mold )                   # a modern linker
	pkgs_compiler+=( java-1.8.0-openjdk-devel )
	pkgs_compiler+=( libgccjit-devel )
	pkgs_compiler+=( libquadmath-devel ) # for __float128
	pkgs_compiler+=( rust )

	add_cross_compiler

	pkgs_build+=( rpm-build )
	pkgs_build+=( rpmdevtools )
	pkgs_build+=( ninja-build )

	pkgs_container+=( cri-tools )
	pkgs_container+=( cri-o )
	pkgs_container+=( criu )
	pkgs_container+=( kubernetes )
	pkgs_container+=( libcgroup-devel )
	pkgs_container+=( libcgroup-tools )
	pkgs_container+=( udica )

	pkgs_desktop+=( gtk3 )
	pkgs_desktop+=( gtk3-devel )
	pkgs_desktop+=( tigervnc )
	pkgs_desktop+=( wayland-devel )

	pkgs_devel+=( bcc-devel )
	pkgs_devel+=( cyrus-sasl-devel )
	pkgs_devel+=( device-mapper-multipath-devel )
	pkgs_devel+=( e2fsprogs-devel )
	pkgs_devel+=( fmt-devel )
	pkgs_devel+=( glib2-devel )
	pkgs_devel+=( gnutls-devel )
	pkgs_devel+=( json-c-devel )
	pkgs_devel+=( kmod-devel )
	pkgs_devel+=( libaio-devel )
	pkgs_devel+=( libattr-devel )
	pkgs_devel+=( libblkio-devel )
	pkgs_devel+=( libbpf-devel )         # libbpf
	pkgs_devel+=( libcap-devel )
	pkgs_devel+=( libcap-ng-devel )
	pkgs_devel+=( libcurl-devel )
	pkgs_devel+=( libdwarf-devel )
	pkgs_devel+=( libfdt-devel )
	pkgs_devel+=( libiscsi-devel )
	pkgs_devel+=( libpmem-devel )
	pkgs_devel+=( libpng-devel )
	pkgs_devel+=( librbd-devel )
	pkgs_devel+=( libseccomp-devel )
	pkgs_devel+=( libslirp-devel )
	pkgs_devel+=( libssh-devel )
	pkgs_devel+=( libxdp-devel )
	pkgs_devel+=( lttng-tools )
	pkgs_devel+=( lzo-devel )
	pkgs_devel+=( ndctl-devel )
	pkgs_devel+=( numactl-devel )        # numaif.h
	pkgs_devel+=( openblas-devel )
	pkgs_devel+=( pandoc )
	pkgs_devel+=( pciutils-devel )
	pkgs_devel+=( pixman-devel )
	pkgs_devel+=( procps-ng-devel )
	pkgs_devel+=( python3-build )
	pkgs_devel+=( python3-devel )
	pkgs_devel+=( python3-installer )
	pkgs_devel+=( scdoc )
	pkgs_devel+=( snappy-devel )
	pkgs_devel+=( systemd-devel )
	pkgs_devel+=( systemtap-sdt-devel )
	pkgs_devel+=( usbredir-devel )
	pkgs_devel+=( userspace-rcu-devel ) # liburcu-dev for deb
	pkgs_devel+=( zlib-devel )

	pkgs_docs+=( ImageMagick ) # sphinx.ext.imgconverter
	pkgs_docs+=( poppler-utils ) # pdftoppm
	pkgs_docs+=( python3-sphinx )
	pkgs_docs+=( python3-sphinx_rtd_theme )
	pkgs_docs+=( rubygem-asciidoctor )
	pkgs_docs+=( texlive-scheme-full )

	pkgs_math+=( fftw-devel )

	pkgs_media+=( ffmpeg-free )
	[[ ${have_3rd_party} ]] && pkgs_media+=( ${pkgs_media_3rd[@]} )

	pkgs_db+=( libpq-devel )

	pkgs_storage+=( daxctl )
	pkgs_storage+=( daxctl-devel )
	pkgs_storage+=( device-mapper )
	pkgs_storage+=( device-mapper-multipath )
	pkgs_storage+=( gdisk )
	pkgs_storage+=( libnbd )
	pkgs_storage+=( libnbd-dev )
	pkgs_storage+=( nbd )
	pkgs_storage+=( nbdkit-server )

	pkgs_virt+=( edk2-ovmf )
	pkgs_virt+=( libguestfs )
	pkgs_virt+=( libvirt )
	pkgs_virt+=( qemu-kvm )
	pkgs_virt+=( qemu-user )
	pkgs_virt+=( qemu-user-static )
	pkgs_virt+=( vagrant )
	# Add more
	if [[ $(is_os_any_of fedora) ]]; then
		pkgs_virt+=( box64 ) # Linux Userspace x86_64 Emulator with a twist
		pkgs_virt+=( firecracker ) # Secure and fast microVMs for serverless computing
		pkgs_virt+=( kata-containers )
		pkgs_virt+=( qemu-system-loongarch64 edk2-loongarch64 )
		pkgs_virt+=( qemu-system-riscv edk2-riscv64 )
		pkgs_virt+=( qemu-system-riscv-core )
		pkgs_virt+=( OpenIPMI-lanserv ) # ipmi_sim
	fi

	pkgs_net+=( httpd )
	pkgs_net+=( libxdp libxdp-static )

	pkgs_cxl+=( cxl-cli )
	pkgs_cxl+=( cxl-devel )

	if [[ ${IS_DNF5} ]] && [[ ${force} ]]; then
		dnf_args+=( --skip-unavailable )
	fi
	if [[ ${force} ]]; then
		dnf_args+=( --skip-broken )
		dnf_args+=( --nogpgcheck )
		if [[ -z "$(is_os_any_of centos:7)" ]]; then
			dnf_args+=( --allowerasing )
			dnf_args+=( --nobest )
		fi
	fi

	return 0
}

apt_add_packages()
{
	if [[ $(is_arch x86_64) ]]; then
		pkgs_base+=( libc6-dev-i386 )
	fi
	pkgs_base+=( acpica-tools )
	pkgs_base+=( auditd )
	pkgs_base+=( bcc )
	pkgs_base+=( binutils-dev )
	pkgs_base+=( bpfcc-tools )
	pkgs_base+=( build-essential )
	pkgs_base+=( capstone-tool )
	pkgs_base+=( clang-format )
	pkgs_base+=( cloc )
	pkgs_base+=( dwarfdump )
	pkgs_base+=( fortune-mod )
	pkgs_base+=( git-subrepo )
	pkgs_base+=( gnupg2 )
	pkgs_base+=( iproute2 )             # ss, tc
	pkgs_base+=( libaio-dev )           # aio
	pkgs_base+=( libbpfcc )
	pkgs_base+=( libbpfcc-dev )
	pkgs_base+=( libcap-ng0 )
	pkgs_base+=( libcapstone-dev )
	pkgs_base+=( libc6-dev )
	pkgs_base+=( libc-bin )
	pkgs_base+=( libelf-dev )
	pkgs_base+=( libgmp-dev )
	pkgs_base+=( libgoogle-perftools-dev )
	pkgs_base+=( libmpfr-dev )
	pkgs_base+=( libmpich-dev )         # MPI
	pkgs_base+=( libncurses-dev )
	pkgs_base+=( libnotcurses-dev ) # Ubuntu, not debian
	pkgs_base+=( libnotcurses-core-dev ) # Ubuntu, not debian
	pkgs_base+=( libopenmpi-dev )
	pkgs_base+=( libosinfo-bin )
	pkgs_base+=( libpam0g )
	pkgs_base+=( libpam0g-dev )
	pkgs_base+=( libpwquality-tools )
	pkgs_base+=( libreadline-dev )
	pkgs_base+=( libssl-dev )
	pkgs_base+=( libunwind-dev )
	pkgs_base+=( liburing-dev )
	pkgs_base+=( linux-headers-$(uname -r) )
	pkgs_base+=( linux-libc-dev )
	if ! [[ $(is_os_any_of ubuntu) ]]; then
		pkgs_base+=( linux-perf )
	fi
	pkgs_base+=( lm-sensors )
	pkgs_base+=( lsb-release )
	pkgs_base+=( ncal )
	pkgs_base+=( notcurses-bin ) # Ubuntu, not debian
	pkgs_base+=( openipmi )
	pkgs_base+=( parallel )
	pkgs_base+=( passwd )
	pkgs_base+=( procps )
	pkgs_base+=( python3-dbus ) # D-Bus
	pkgs_base+=( python3-scapy )
	pkgs_base+=( sg3-utils )            # sg_inq, etc.
	pkgs_base+=( selinux-basics selinux-utils )
	pkgs_base+=( systemtap-sdt-dev )    # sdt.h
	if [[ $(is_os_any_of ubuntu) ]]; then
		pkgs_base+=( linux-tools-common )
		pkgs_base+=( linux-tools-$(uname -r) )
		pkgs_base+=( linux-cloud-tools-$(uname -r) )
	fi
	pkgs_base+=( gnu-which )

	pkgs_bench+=( iperf3 )
	pkgs_bench+=( mbw )

	pkgs_boot+=( initramfs-tools )
	pkgs_boot+=( shim-signed )
	if ! [[ $(is_os_any_of ubuntu) ]]; then
		pkgs_boot+=( shim-signed-common )
		pkgs_boot+=( shim-unsigned )
	fi

	pkgs_rdma+=( libibverbs-dev )
	pkgs_rdma+=( ibverbs-utils )
	pkgs_rdma+=( rdma-core )

	pkgs_build+=( ninja-build )

	pkgs_db+=( libpq-dev )

	pkgs_gpu+=( libdrm-dev )

	if [[ $(is_os_any_of ubuntu) ]]; then
		pkgs_cuda+=( cuda-toolkit )
		pkgs_cuda+=( cudnn9 )
	fi

	pkgs_net+=( apache2 )
	pkgs_net+=( libxdp1 )
	pkgs_net+=( infiniband-diags )

	pkgs_compiler+=( build-essential )
	pkgs_compiler+=( g++ )
	# https://gcc.gnu.org/wiki/BPFBackEnd
	pkgs_compiler+=( gcc-bpf )
	pkgs_compiler+=( gcc-doc )
	pkgs_compiler+=( gcc-multilib )
	pkgs_compiler+=( golang )
	pkgs_compiler+=( libasan6 )
	pkgs_compiler+=( libatomic1 libatomic1-i386-cross )
	pkgs_compiler+=( libclang-cpp-dev )
	pkgs_compiler+=( libclang-dev )
	pkgs_compiler+=( liblsan0 )
	pkgs_compiler+=( libstdc++-14-dev )
	pkgs_compiler+=( libtsan2 )
	pkgs_compiler+=( libubsan1 )
	pkgs_compiler+=( lua5.4 )
	pkgs_compiler+=( mold )                   # a modern linker
	pkgs_compiler+=( openmpi-bin )
	pkgs_compiler+=( rust-all )
	if [[ $(is_os_any_of debian) ]]; then
		pkgs_compiler+=( clang-19 clang-tools-19 )
		pkgs_compiler+=( libclang-cpp19-dev )
		pkgs_compiler+=( libclang-19-dev )
		pkgs_compiler+=( llvm-19 llvm-19-dev )
	fi
	add_cross_compiler

	pkgs_devel+=( cyrus-dev )
	pkgs_devel+=( libaio-dev )
	pkgs_devel+=( libattr1-dev )
	pkgs_devel+=( libblockdev-mpath-dev )
	pkgs_devel+=( libbpf-dev )           # libbpf
	pkgs_devel+=( libcap-dev )
	pkgs_devel+=( libcap-ng-dev )
	pkgs_devel+=( libdbus-1-dev ) # D-Bus
	pkgs_devel+=( libdw-dev )
	pkgs_devel+=( libdwarf-dev )
	pkgs_devel+=( libext2fs-dev )
	pkgs_devel+=( libfdt-dev )
	pkgs_devel+=( libfmt-dev )
	pkgs_devel+=( libglib2.0-dev )
	pkgs_devel+=( libiscsi-dev )
	pkgs_devel+=( libjemalloc-dev )
	pkgs_devel+=( libjson-c-dev )
	pkgs_devel+=( libkmod-dev )
	pkgs_devel+=( liblttng-ctl0 )
	pkgs_devel+=( liblzo2-dev )
	pkgs_devel+=( libndctl-dev )
	pkgs_devel+=( libnuma-dev )
	pkgs_devel+=( libpci-dev )
	pkgs_devel+=( libpng-dev )
	pkgs_devel+=( librbd-dev )
	pkgs_devel+=( libseccomp-dev )
	pkgs_devel+=( libselinux1-dev )
	pkgs_devel+=( libslirp-dev )
	pkgs_devel+=( libsnappy-dev )
	pkgs_devel+=( libssh-dev )
	pkgs_devel+=( libudev-dev )
	pkgs_devel+=( liburcu-dev ) # userspace-rcu-devel for rpm
	pkgs_devel+=( libusbredirhost-dev )
	pkgs_devel+=( libopenblas-dev )
	pkgs_devel+=( libpmem-dev )
	pkgs_devel+=( libpixman-1-dev )
	pkgs_devel+=( libproc2-dev )
	pkgs_devel+=( librdmacm-dev )
	pkgs_devel+=( libxdp-dev )
	pkgs_devel+=( python3-build )
	pkgs_devel+=( python3-dev )
	pkgs_devel+=( python3-installer )
	pkgs_devel+=( python3-systemd )
	pkgs_devel+=( systemd-dev )
	pkgs_devel+=( systemtap-sdt-dev )
	pkgs_devel+=( zlib1g-dev )
	# For ROCm HIP
	if [[ $(is_os_any_of debian:12 debian:13 ubuntu:25.04 fedora:42) ]]; then
		pkgs_devel+=( libhipblas-dev )
		pkgs_devel+=( libhipfft-dev )
		pkgs_devel+=( libhiprand-dev )
		pkgs_devel+=( libhipsparse-dev )
	fi

	pkgs_docs+=( asciidoctor )
	pkgs_docs+=( imagemagick ) # sphinx.ext.imgconverter
	pkgs_docs+=( python3-sphinx )
	pkgs_docs+=( python3-sphinx-rtd-theme )
	pkgs_docs+=( python3-sphinxcontrib-mermaid )
	pkgs_docs+=( texlive-full )

	pkgs_fs+=( libfuse-dev )
	pkgs_fs+=( sshfs )
	pkgs_fs+=( unionfs-fuse )

	pkgs_math+=( fftw-dev )

	pkgs_media+=( ffmpeg )

	pkgs_container+=( cgroup-tools )
	pkgs_container+=( libcgroup-dev )

	pkgs_storage+=( daxctl )
	pkgs_storage+=( gdisk )
	pkgs_storage+=( libblockdev )
	pkgs_storage+=( libblockdev-nvdimm ) # libblockdev has more pkgs
	pkgs_storage+=( libdaxctl-dev )
	pkgs_storage+=( libdevmapper-dev )
	pkgs_storage+=( libnbd-bin )
	pkgs_storage+=( libnbd-dev )
	pkgs_storage+=( nbd-client )

	pkgs_virt+=( binfmt-support )
	pkgs_virt+=( guestmount )
	pkgs_virt+=( libvirt0 )
	pkgs_virt+=( openipmi ) # ipmi_sim
	pkgs_virt+=( qemu-system )
	pkgs_virt+=( qemu-system-misc )
	pkgs_virt+=( qemu-user )
	pkgs_virt+=( qemu-user-static )
	if [[ $(is_arch aarch64) ]]; then
		pkgs_virt+=( qemu-efi-aarch64 )
	fi

	pkgs_desktop+=( libgtk-3-dev )
	pkgs_desktop+=( libwayland-dev )
	pkgs_desktop+=( tigervnc-common )
	pkgs_desktop+=( tigervnc-standalone-server )
	pkgs_desktop+=( tigervnc-viewer )

	pkgs_cxl+=( libcxl-dev )
	pkgs_cxl+=( libcxl1 )

	[[ ${force} ]] && apt_args+=( --fix-missing --fix-broken )
	[[ ${force} ]] && apt_args+=( -f )

	return 0
}

apk_add_packages()
{
	pkgs_base+=( argp-standalone )
	pkgs_base+=( bash )
	pkgs_base+=( build-base )
	pkgs_base+=( clang22-extra-tools )
	pkgs_base+=( findutils )
	pkgs_base+=( gcc )
	pkgs_base+=( git )
	pkgs_base+=( grep )
	pkgs_base+=( jq )
	pkgs_base+=( less )
	pkgs_base+=( libncursesw )
	pkgs_base+=( linux-headers )
	pkgs_base+=( make )
	pkgs_base+=( musl-dev )
	pkgs_base+=( ncurses )
	pkgs_base+=( ncurses-doc )
	pkgs_base+=( ncurses-libs )
	pkgs_base+=( ncurses-static )
	pkgs_base+=( pciutils )
	pkgs_base+=( python3 )
	pkgs_base+=( usbutils )
	pkgs_base+=( util-linux )
	pkgs_base+=( vim )
	pkgs_compiler+=( llvm ) # llc, etc.
	pkgs_devel+=( json-c-dev )
	pkgs_devel+=( ncurses-dev )

	if [[ ${force} ]]; then
		apk_args+=( --force-broken-world )
		apk_args+=( --no-cache )
	fi
}

zypper_add_packages()
{
	pkgs_base+=( acpica )
	pkgs_base+=( binutils-devel )

	pkgs_build+=( ninja )

	pkgs_compiler+=( binutils-gold )
	# https://gcc.gnu.org/wiki/BPFBackEnd
	pkgs_compiler+=( cross-bpf-gcc15 ) # TODO: remove version 15
	pkgs_compiler+=( gcc-c++ )
	pkgs_compiler+=( go )

	pkgs_devel+=( bcc-devel )
	pkgs_devel+=( libbpf libbpf-devel libbpf-devel-static )
	pkgs_devel+=( libjson-c-devel )
	pkgs_devel+=( ncurses-devel )
	pkgs_devel+=( ncurses5-devel ) # panel.h
	pkgs_devel+=( python311-build )
	pkgs_devel+=( python311-installer )
	pkgs_devel+=( systemtap-sdt-devel )

	pkgs_docs+=( python3-sphinx_rtd_theme )

	pkgs_storage+=( gptfdisk )

	pkgs_virt+=( qemu-linux-user )

	if [[ ${force} ]]; then
		zypper_args+=( --force )
	fi
	return 0
}

# __main__

if [[ $(is_os_any_of centos) ]]; then
	dnf_args+=( --enablerepo=crb,powertools )
elif [[ $(is_os_any_of rocky) ]]; then
	dnf_args+=( --enablerepo=crb )
elif [[ $(is_os_any_of cclinux) ]]; then
	dnf_args+=( --enablerepo=* )
fi

if [[ $(is_os_any_of opencloudos) ]]; then
	pkgs_skip+=( perf )
fi

if [[ $(is_os_any_of debian ubuntu) ]]; then
	pkgs_skip+=( gcc-multilib libdevmapper-dev )
fi

os_packages

[[ ${have_base} ]] && pkgs_inst+=( ${pkgs_base[@]} )
[[ ${have_ai} ]] && pkgs_inst+=( ${pkgs_ai[@]} )
[[ ${have_gpu} ]] && pkgs_inst+=( ${pkgs_gpu[@]} )
[[ ${have_cuda} ]] && pkgs_inst+=( ${pkgs_cuda[@]} )
[[ ${have_rocm} ]] && pkgs_inst+=( ${pkgs_rocm[@]} )
[[ ${have_fs} ]] && pkgs_inst+=( ${pkgs_fs[@]} )
[[ ${have_compiler} ]] && pkgs_inst+=( ${pkgs_compiler[@]} )
[[ ${have_build} ]] && pkgs_inst+=( ${pkgs_build[@]} )
[[ ${have_docs} ]] && pkgs_inst+=( ${pkgs_docs[@]} )
[[ ${have_devel} ]] && pkgs_inst+=( ${pkgs_devel[@]} )
[[ ${have_container} ]] && pkgs_inst+=( ${pkgs_container[@]} )
[[ ${have_virt} ]] && pkgs_inst+=( ${pkgs_virt[@]} )
[[ ${have_cloud} ]] && pkgs_inst+=( ${pkgs_cloud[@]} )
[[ ${IS_PHY} ]] && [[ ${have_desktop} ]] && pkgs_inst+=( ${pkgs_desktop[@]} )
[[ ${have_math} ]] && pkgs_inst+=( ${pkgs_math[@]} )
[[ ${have_media} ]] && pkgs_inst+=( ${pkgs_media[@]} )
[[ ${have_bench} ]] && pkgs_inst+=( ${pkgs_bench[@]} )
[[ ${have_db} ]] && pkgs_inst+=( ${pkgs_db[@]} )
[[ ${have_storage} ]] && pkgs_inst+=( ${pkgs_storage[@]} )
[[ ${have_net} ]] && pkgs_inst+=( ${pkgs_net[@]} )
[[ ${have_video} ]] && pkgs_inst+=( ${pkgs_video[@]} )
[[ ${have_boot} ]] && pkgs_inst+=( ${pkgs_boot[@]} )
[[ ${have_rdma} ]] && pkgs_inst+=( ${pkgs_rdma[@]} )
[[ ${have_ostree} ]] && pkgs_inst+=( ${pkgs_ostree[@]} )
[[ ${have_cxl} ]] && pkgs_inst+=( ${pkgs_cxl[@]} )

# Sort and remove duplicate items
pkgs_inst=( $(for i in "${pkgs_inst[@]}"; do echo $i; done | sort -u) )

# Filter out skip packages
for p in ${pkgs_skip[@]}
do
	for ((i = 0; i < ${#pkgs_inst[@]}; i++))
	do
		if [[ ${p} == ${pkgs_inst[i]} ]]; then
			unset pkgs_inst[i] 2>&1 >/dev/null
		fi
	done
done

# Install packages
if [[ ! -z "${pkgs_inst[@]}" ]]; then
	os_install ${pkgs_inst[@]}
fi

if [[ ${have_desktop} ]] && [[ $(which flatpak) ]] &&
   [[ $(is_os_any_of fedora) ]]; then
	flatpak install -y wechat Wemeet Typora TeXstudio
fi

# Install python3 pip wheels
if [[ ${have_pip} ]] && [[ -e /usr/bin/pip3 ]]; then
	if [[ $(is_os_any_of debian ubuntu) ]]; then
		PIP_EXTRA_ARGS=( --break-system-packages )
		PIP_EXTRA_ARGS+=( -i https://pypi.tuna.tsinghua.edu.cn/simple/ )
	fi
	reqs=( $(find ${ROOT_DIRECTORY}/../ -name requirements.txt) )
	for req in ${reqs[@]}
	do
		inst_eval pip3 install ${PIP_EXTRA_ARGS[@]} --requirement=${req}
	done
fi

if [[ ${have_services} ]] && [[ ${enable_srvs} ]]; then
	for srv in ${enable_srvs[@]}
	do
		inst_eval systemctl enable --now ${srv}
	done
fi
