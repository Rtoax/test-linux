# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - FLATPAK=[/usr/bin/flatpak]
# - HAVE_FLATPAK=[y|n]
#
ifndef _FLATPAK_MK
_FLATPAK_MK = 1

include define.mk

$(call detect_cmd,flatpak)

endif # end of _FLATPAK_MK
