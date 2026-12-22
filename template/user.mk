# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Definitions:
# - CONFIG_UID=$(id -u)
# - CONFIG_USER=$(id -u -n)
#
# - user-cflags=
#
ifndef _USER_MK
_USER_MK = 1

CONFIG_UID := $(shell id -u)
CONFIG_USER := $(shell id -u -n)

user-cflags += -DCONFIG_UID=${CONFIG_UID}
user-cflags += -DCONFIG_USER=\"${CONFIG_USER}\"

ifdef DEBUG
  $(info CONFIG_UID = ${CONFIG_UID})
  $(info CONFIG_USER = ${CONFIG_USER})
  $(info user-cflags = ${user-cflags})
endif

export CONFIG_UID
export CONFIG_USER
export user-cflags

endif
