# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Output definitions:
# - HAVE_RUSTC=[y|n]
# - RUSTC=[/usr/bin/rustc]
#
ifndef _RUSTC_MK
_RUSTC_MK = 1

include shell.mk
include define.mk

$(call detect_cmd,rustc)

endif # end of _RUSTC_MK
