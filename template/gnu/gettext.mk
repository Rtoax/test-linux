# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - GETTEXT=[/usr/bin/gettext]
# - HAVE_GETTEXT=[y|n]
#
ifndef _GNU_GETTEXT_MK
_GNU_GETTEXT_MK = 1

include define.mk

$(call detect_cmd,gettext)

endif # end of _GNU_GETTEXT_MK
