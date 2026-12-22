# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - HAVE_CAPSTONE=[y|n]
#
ifndef _CAPSTONE_MK
_CAPSTONE_MK = 1

include define.mk

CAPSTONE_HDR := /usr/include/capstone/capstone.h

$(call export_if_file_exists,${CAPSTONE_HDR},HAVE_CAPSTONE)

endif # end of _CAPSTONE_MK
