# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Definitions:
# - virt-cflags=
#
ifndef _VIRT_MK
_VIRT_MK = 1

include dir.mk

virt-cflags += $(shell ${TOPDIR}/virt/vtype.sh cflags)

ifdef DEBUG
  $(info virt-cflags = ${virt-cflags})
endif

endif
