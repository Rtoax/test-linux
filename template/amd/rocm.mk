# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Definitions:
# - HAVE_HIP=[y|n]
# - HAVE_HIPSOLVER=y
# - HAVE_HIPBLASLT=y
# - HAVE_HIP_FP8=y
# - HAVE_RCCL=y
# - HIPCC=$(which hipcc)
# - HIPCONFIG=$(which hipconfig)
# - HIP_PATH=[/usr]
# - ROCM_PATH=[/usr]
# - rocm-cflags=
#
# Functions:
# - gen_hipcc_macro_hdr()
#
ifndef _AMD_ROCM_MK
_AMD_ROCM_MK = 1

include define.mk

HIPCC := $(shell which hipcc 2>/dev/null)
HIPCONFIG := $(shell which hipconfig 2>/dev/null)
rocm-cflags :=

ifeq ($(HIPCC),)
  $(warning Not found hipcc, please install ROCm!!!)
  export HAVE_HIP := n
else

# $(1) - output file name
define gen_hipcc_macro_hdr
$(Q)${HIPCC} -E -dM - </dev/null -o $(1)
endef

HAVE_HIP := y

$(call export_if_file_exists,/usr/include/rccl/rccl.h,HAVE_RCCL)
$(call export_if_file_exists,/usr/include/hipsolver/hipsolver.h,HAVE_HIPSOLVER)
$(call export_if_file_exists,/usr/include/hipblaslt/hipblaslt.h,HAVE_HIPBLASLT)
$(call export_if_file_exists,/usr/include/hip/hip_fp8.h,HAVE_HIP_FP8)

rocm-cflags += -DHAVE_HIP=1

HIP_PATH := $(shell ${HIPCONFIG} -p)
ROCM_PATH := $(shell ${HIPCONFIG} -R)

ifdef DEBUG
  $(info HAVE_HIP = ${HAVE_HIP})
  $(info HIPCC = ${HIPCC})
  $(info HIPCC: $(shell ${HIPCC} --version))
  $(info HIPCONFIG = ${HIPCONFIG})
  $(info HIPCONFIG : $(shell ${HIPCONFIG} --full))
  $(info rocm-cflags = ${rocm-cflags})
endif

export HAVE_HIP
export HIPCC
export HIPCONFIG
export HIP_PATH
export ROCM_PATH
export rocm-cflags

endif # end of HIPCC

endif # end of _AMD_ROCM_MK
