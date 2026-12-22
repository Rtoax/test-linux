# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Output defintions:
# - HAVE_NOTCURSES_H=[y|n]
# - HAVE_NCPLAYER=[y]
#
ifndef _NOTCURSES_MK
_NOTCURSES_MK = 1

include define.mk

$(call export_if_file_exists,/usr/include/notcurses/notcurses.h,HAVE_NOTCURSES_H)
$(call detect_cmd,ncplayer)

endif
