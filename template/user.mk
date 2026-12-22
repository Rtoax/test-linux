# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Definitions:
# - CONFIG_UID=$(id -u)
# - user-cflags=
#
ifndef _USER_MK
_USER_MK = 1

CONFIG_UID := $(shell id -u)

user-cflags += -DCONFIG_UID=${CONFIG_UID}

ifdef DEBUG
  $(info CONFIG_UID = ${CONFIG_UID})
  $(info user-cflags = ${user-cflags})
endif

export CONFIG_UID
export user-cflags

endif
