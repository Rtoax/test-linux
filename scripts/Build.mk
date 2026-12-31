# SPDX-License-Identifier: GPL-3.0
include compiler.mk
include glibc.mk
include dir.mk
include sudo.mk
include cpu.mk
include os.mk

subdir-y += docs
subdir-y += git
subdir-y += rootfs
subdir-y += version

prog-y += code-count.sh
prog-y += findtl.sh
prog-y += gotoxy.sh
prog-y += libcpu_examples.sh
prog-y += libcxl_examples.sh
prog-y += liberrno_examples.sh
prog-y += libfile_examples.sh
prog-y += libgit_examples.sh
prog-y += libhist_examples.sh
prog-y += liblog_examples.sh
prog-y += libnbd_examples.sh
prog-y += libnet_examples.sh
prog-y += libos_examples.sh
prog-y += libpcie_examples.sh
prog-y += libqemu_examples.sh
prog-y += libqemu-cxl_examples.sh
prog-y += libserver_examples.sh
prog-y += libso-multiver_examples.sh
prog-y += libstring_examples.sh
prog-y += libtime_examples.sh
prog-y += libuuid_examples.sh
prog-y += libyes_examples.sh
prog-y += moonlight.sh
prog-y += termplot_examples.sh
prog-y += kconfig_compare.sh
prog-y += kcompile.sh kcompile.sh.1
prog-y += patchset_examples.sh
prog-y += qemu-vm_examples.sh
prog-y += runprog_examples.sh

PROG_ARGS_kconfig_compare.sh := --base ../kconfig --config ../kconfig --display all

PROG_ARGS_kcompile.sh.1 := --help

# call abort() in the end
PROG_ENVS_liblog_examples.sh := --expect-return 134
