# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Definitions:
# - UEFI_BOOT=[y|n]
#
ifndef _UEFI_MK
_UEFI_MK = 1

include define.mk

$(call export_if_file_exists,/sys/firmware/efi,UEFI_BOOT)

endif
