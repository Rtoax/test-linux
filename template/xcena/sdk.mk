# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Output definitions:
# - XCENA_SDK_ROOT=[/usr/local]
# - HAVE_XCENA_SDK=[y|n]
# - HAVE_XCENA_SDK_PXL_H=[y|n]
#
# - PXCC=[/usr/local/bin/pxcc]
# - PXCCXX=[/usr/local/bin/pxcc++]
#
# Refs:
# - https://github.com/xcena-dev/public_sdk_release/releases
# - commit 330458358d02 ("xcena: install sdk on almalinux9")
#   commit 212ed2031172 ("xcena: add sdk (install.sh on almalinux 9)") deprecated
#
ifndef _XCENA_SDK_MK
_XCENA_SDK_MK = 1

include define.mk

ifneq ($(wildcard /usr/local/include/pxl),)
  XCENA_SDK_ROOT := /usr/local
  XCENA_SDK_PXL_H := ${XCENA_SDK_ROOT}/include/pxl/pxl.hpp
  PXCC := ${XCENA_SDK_ROOT}/bin/pxcc
  PXCCXX := ${XCENA_SDK_ROOT}/bin/pxcc++
else
  $(warning Not found xcena sdk)
endif

$(call export_if_file_exists,${XCENA_SDK_PXL_H},HAVE_XCENA_SDK_PXL_H)

HAVE_XCENA_SDK = ${HAVE_XCENA_SDK_PXL_H}

ifdef DEBUG
  $(info HAVE_XCENA_SDK = ${HAVE_XCENA_SDK})
  $(info XCENA_SDK_PXL_H = ${XCENA_SDK_PXL_H})
  $(info XCENA_SDK_ROOT = ${XCENA_SDK_ROOT})
  $(info PXCC = ${PXCC})
  $(info PXCCXX = ${PXCCXX})
endif

endif
