# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - SUPERMIN=[/usr/bin/supermin]
# - HAVE_SUPERMIN=[y|n]
#
ifndef _SUPERMIN_MK
_SUPERMIN_MK = 1

include define.mk

$(call detect_cmd,supermin)

endif # end of _SUPERMIN_MK
