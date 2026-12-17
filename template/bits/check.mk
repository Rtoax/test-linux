# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Functions:
# - error_empty()
#
ifndef _BITS_CHECK_MK
_BITS_CHECK_MK = 1

include shell.mk

# $1: variable name
define __error_empty
ifeq ($${${1}},)
  $$(error ${1} is empty, but not allow)
endif
endef
define error_empty
$(eval $(call __error_empty,${1}))
endef

ifdef TEST
  ifdef ERROR
    __var_x :=
    $(call error_empty,__var_x)
  endif
    __var_x := 1
    $(call error_empty,__var_x)
endif

endif
