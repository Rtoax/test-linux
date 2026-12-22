# SPDX-License-Identifier: GPL-3.0
#
# http://asciidoc.org
#
# Output definitions:
# - ASCIIDOC=[/usr/bin/asciidoc]
# - HAVE_ASCIIDOC=[y|n]
#
ifndef _ASCIIDOC_MK
_ASCIIDOC_MK = 1

include define.mk

$(call detect_cmd,asciidoc)

endif # end of _ASCIIDOC_MK
