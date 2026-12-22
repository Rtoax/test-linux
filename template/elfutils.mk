# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - EU_READELF=[/usr/bin/eu-readelf]
# - HAVE_EU_READELF=[y|n]
#
ifndef _ELFUTILS_MK
_ELFUTILS_MK = 1

include define.mk

$(call detect_cmd,eu-readelf)

endif # end of _ELFUTILS_MK
