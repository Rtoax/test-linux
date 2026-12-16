# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Output definitions:
# - HAVE_XCENA_SDK_PXL_H=[y|n]
#
# Refs:
# - https://github.com/xcena-dev/public_sdk_release/releases
# - commit 212ed2031172 ("xcena: add sdk (install.sh on almalinux 9)")
#
ifndef _XCENA_SDK_MK
_XCENA_SDK_MK = 1

include define.mk

XCENA_SDK_PXL_H := /usr/local/include/pxl/pxl.hpp

$(call check_file_and_def,${XCENA_SDK_PXL_H},HAVE_XCENA_SDK_PXL_H)

endif
