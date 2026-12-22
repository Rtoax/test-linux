# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - EXPECT=[/usr/bin/expect]
# - HAVE_EXPECT=[y|n]
#
ifndef _EXPECT_MK
_EXPECT_MK = 1

include define.mk

$(call detect_cmd,expect)

endif # end of _EXPECT_MK
