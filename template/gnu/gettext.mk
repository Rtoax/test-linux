# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - GETTEXT=[/usr/bin/gettext]
# - XGETTEXT=[/usr/bin/xgettext]
# - HAVE_GETTEXT=[y|n]
# - HAVE_XGETTEXT=[y|n]
#
# Refs:
# - https://www.gnu.org/software/gettext
#
ifndef _GNU_GETTEXT_MK
_GNU_GETTEXT_MK = 1

include define.mk

$(call detect_cmd,gettext)
$(call detect_cmd,xgettext)

endif # end of _GNU_GETTEXT_MK
