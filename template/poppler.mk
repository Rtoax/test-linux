# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - PDFTOPPM=[/usr/bin/pdftoppm]
# - HAVE_PDFTOPPM=[y|n]
#
ifndef _POPPLER_MK
_POPPLER_MK = 1

include define.mk

$(call find_cmd_and_def,pdftoppm)

endif # end of _POPPLER_MK
