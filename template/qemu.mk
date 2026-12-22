# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Definitions:
# - HAVE_QEMU_NBD=[y|n]
#
ifndef _QEMU_MK
_QEMU_MK = 1

include define.mk

$(call detect_cmd,qemu-nbd)

endif
