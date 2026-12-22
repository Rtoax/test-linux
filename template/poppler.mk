# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - PDFTOPPM=[/usr/bin/pdftoppm]
# - HAVE_PDFTOPPM=[y|n]
#
ifndef _POPPLER_MK
_POPPLER_MK = 1

include define.mk

$(call detect_cmd,pdftoppm)

endif # end of _POPPLER_MK
