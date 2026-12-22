# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Output defintions:
# - TPUT=[/usr/bin/tput]
# - HAVE_NCURSES=[y|n]
# - HAVE_NCURSES_H=[y|n]
# - ncurses-ldflags=
# - ncurses-cflags=
#
ifndef _NCURSES_MK
_NCURSES_MK = 1

include define.mk

$(call detect_cmd,tput,ncurses)
$(call export_if_file_exists,/usr/include/ncurses.h,HAVE_NCURSES_H)

# Warning: ncursesw must be in front of ncurses
ncurses-cflags += $(shell pkg-config ncursesw ncurses panel --cflags)
ncurses-ldflags += $(shell pkg-config ncursesw ncurses panel --libs)

ifdef DEBUG
  $(info ncurses-cflags = ${ncurses-cflags})
  $(info ncurses-ldflags = ${ncurses-ldflags})
endif

endif
