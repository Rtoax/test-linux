# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2022-2026 Rong Tao. All rights reserved.
#
# Note: _helpers.{c,h} better not use symlinks, you could check with:
#
#   $ find -name '*_helpers.c' -exec basename {} \; | sort
#
# Input definitions:
# - STATIC=1			Compile static library instead of dynamic library.
#
# Output definitions:
# - helpers-cflags=
# - helpers-ldflags=
# - TLC_HELPERS
# - KSYM_HELPERS
# - PROC_HELPERS
# - SOCKET_HELPERS
# - PCIE_HELPERS
# - PTHREAD_HELPERS
# - SCHED_HELPERS
# - MMAP_HELPERS
# - OOM_HELPERS
# - QCOW2_HELPERS
# - TRACE_HELPERS
# - CUDA_HELPERS
# - CGROUP_HELPERS
# - HIP_HELPERS
# - LUCA_HELPERS
# - HPCC_HELPERS
# - BPF_HELPERS
# - BTF_HELPERS
# - BPF_INSN_SAMPLES
# - NCURSES_HELPERS
#
# Functions:
# - add_helpers_cflags()
# - add_helpers_ldflags()
# - add_helpers_prefix_ldflags()
# - add_helper_target()
# - target_link_helper()
#
ifndef _HELPERS_MK
_HELPERS_MK = 1

include dir.mk
include mkflags.mk
include make.mk

helpers-cflags :=
helpers-ldflags :=

ifdef STATIC
  LIB_TYPE = a
else
  LIB_TYPE = so
endif

export TLC_HELPERS := ${TOPDIR}/libs/libtest-linux-c.${LIB_TYPE}
export KSYM_HELPERS := ${TOPDIR}/libs/libksym_helpers.${LIB_TYPE}
export PROC_HELPERS := ${TOPDIR}/libs/libproc_helpers.${LIB_TYPE}
export NCURSES_HELPERS := ${TOPDIR}/libs/libncurses_helpers.${LIB_TYPE}
export SOCKET_HELPERS := ${TOPDIR}/libs/libsocket_helpers.${LIB_TYPE}
export PCIE_HELPERS := ${TOPDIR}/libs/libpcie_helpers.${LIB_TYPE}
export PTHREAD_HELPERS := ${TOPDIR}/libs/libpthread_helpers.${LIB_TYPE}
export SCHED_HELPERS := ${TOPDIR}/libs/libsched_helpers.${LIB_TYPE}
export MMAP_HELPERS := ${TOPDIR}/libs/libmmap_helpers.${LIB_TYPE}
export OOM_HELPERS := ${TOPDIR}/libs/liboom_helpers.${LIB_TYPE}
export QCOW2_HELPERS := ${TOPDIR}/libs/libqcow2_helpers.${LIB_TYPE}
export TRACE_HELPERS := ${TOPDIR}/libs/libtrace_helpers.${LIB_TYPE}
export BPF_HELPERS := ${TOPDIR}/libs/libbpf_helpers.${LIB_TYPE}
export BTF_HELPERS := ${TOPDIR}/libs/libbtf_helpers.${LIB_TYPE}
export CUDA_HELPERS := ${TOPDIR}/libs/libcuda_helpers.${LIB_TYPE}
export CGROUP_HELPERS := ${TOPDIR}/libs/libcgroup_helpers.${LIB_TYPE}
export HIP_HELPERS := ${TOPDIR}/libs/libhip_helpers.${LIB_TYPE}
export LUCA_HELPERS := ${TOPDIR}/libs/libluca_helpers.${LIB_TYPE}
export HPCC_HELPERS := ${TOPDIR}/libs/libhpcc_helpers.${LIB_TYPE}
export BPF_INSN_SAMPLES := ${TOPDIR}/bpf/insn/samples/libbpf_insn_samples.${LIB_TYPE}

export ALL_HELPERS := \
		${TLC_HELPERS} \
		${KSYM_HELPERS} \
		${SOCKET_HELPERS} \
		${PCIE_HELPERS} \
		${PROC_HELPERS} \
		${NCURSES_HELPERS} \
		${PTHREAD_HELPERS} \
		${SCHED_HELPERS} \
		${MMAP_HELPERS} \
		${OOM_HELPERS} \
		${QCOW2_HELPERS} \
		${TRACE_HELPERS} \
		${CUDA_HELPERS} \
		${CGROUP_HELPERS} \
		${HIP_HELPERS} \
		${LUCA_HELPERS} \
		${HPCC_HELPERS} \
		${BPF_HELPERS} \
		${BTF_HELPERS} \
		${BPF_INSN_SAMPLES}

helpers-cflags += -I${TOPDIR}/libs/
helpers-cflags += -I${TOPDIR}/bpf/insn/samples/

helpers-ldflags += -Wl,-rpath,${TOPDIR}/libs/
helpers-ldflags += -Wl,-rpath,${TOPDIR}/bpf/insn/samples/

# $1: cflags's name, like CFLAGS, CFLAGS_SO
define __add_helpers_cflags
$(if ${DEBUG}, $(info Add helper cflags to ${1}))
$(eval ${1} += ${helpers-cflags})
endef
define add_helpers_cflags
$(strip $(call __add_helpers_cflags,${1}))
endef

# $1: ldflags's name, like LDFLAGS, LDFLAGS_SO
# Only for gcc&clang, not for CUDA's nvcc
define __add_helpers_ldflags
$(if ${DEBUG}, $(info Add helper ldflags to ${1}))
$(eval ${1} += ${helpers-ldflags})
endef
define add_helpers_ldflags
$(strip $(call __add_helpers_ldflags,${1}))
endef

# $1: prefix of each ldflag, like nvcc's -Xcompiler
# $2: ldflags's name, like LDFLAGS, LDFLAGS_SO
define __add_helpers_prefix_ldflags
$(if ${DEBUG}, $(info Add helper prefix ldflags to ${1}))
$(eval ${2} += $(foreach ldflag,${helpers-ldflags},$(1) ${ldflag}))
endef
define add_helpers_prefix_ldflags
$(strip $(call __add_helpers_prefix_ldflags,${1},${2}))
endef

# $1 - helper library absolute path, like: /path/to/liba.so
define __add_helper_target
$(if ${DEBUG}, $(info Add helper target ${1}))
${1}:
	${Q}${MAKE} --no-print-directory --silent ${SUBMKFLAGS} -C $$(shell dirname ${1}) $$(shell basename ${1})
endef
define add_helper_target
$(strip $(call __add_helper_target,${1}))
endef

# $1: target name, like: a.out
# $2: helper library name without '${}' like: TLC_HELPERS
# $3: cflags to append, like: CFLAGS, CFLAGS_SO, default: CFLAGS
define __target_link_helper
$(if ${DEBUG}, $(info ${1} link helper ${2}))
$(eval ${1}-objs += ${${2}})
$(if ${3},$(eval ${3}_${1} += -DHAVE_${2}=1),$(eval CFLAGS_${1} += -DHAVE_${2}=1))
endef
define target_link_helper
$(strip $(call __target_link_helper,$1,$2,$3))
endef

ifdef DEBUG
  $(info ALL_HELPERS = ${ALL_HELPERS})
  $(info TLC_HELPERS = ${TLC_HELPERS})
  $(info KSYM_HELPERS = ${KSYM_HELPERS})
  $(info PROC_HELPERS = ${PROC_HELPERS})
  $(info NCURSES_HELPERS = ${NCURSES_HELPERS})
  $(info SOCKET_HELPERS = ${SOCKET_HELPERS})
  $(info PCIE_HELPERS = ${PCIE_HELPERS})
  $(info PTHREAD_HELPERS = ${PTHREAD_HELPERS})
  $(info SCHED_HELPERS = ${SCHED_HELPERS})
  $(info MMAP_HELPERS = ${MMAP_HELPERS})
  $(info OOM_HELPERS = ${OOM_HELPERS})
  $(info QCOW2_HELPERS = ${QCOW2_HELPERS})
  $(info TRACE_HELPERS = ${TRACE_HELPERS})
  $(info CUDA_HELPERS = ${CUDA_HELPERS})
  $(info CGROUP_HELPERS = ${CGROUP_HELPERS})
  $(info HIP_HELPERS = ${HIP_HELPERS})
  $(info LUCA_HELPERS = ${LUCA_HELPERS})
  $(info HPCC_HELPERS = ${HPCC_HELPERS})
  $(info BPF_HELPERS = ${BPF_HELPERS})
  $(info BTF_HELPERS = ${BTF_HELPERS})
  $(info BPF_INSN_SAMPLES = ${BPF_INSN_SAMPLES})
  $(info helpers-cflags = ${helpers-cflags})
  $(info helpers-ldflags = ${helpers-ldflags})
endif

export helpers-cflags
export helpers-ldflags

ifdef TEST
  $(call target_link_helper,XXX_helper,TLC_HELPERS)
  $(call target_link_helper,XXX_helper1,TLC_HELPERS,xxxflags)
  ifneq (${CFLAGS_XXX_helper},-DHAVE_TLC_HELPERS=1)
    $(error call target_link_helper failed)
  endif
  ifneq (${xxxflags_XXX_helper1},-DHAVE_TLC_HELPERS=1)
    $(error call target_link_helper failed)
  endif
endif # end of TEST

endif
