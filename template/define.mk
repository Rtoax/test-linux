# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Functions:
# - export_if_file_exists()
# - detect_cmd()
# - check_cmd()=[y|n]
#
ifndef _DEFINE_MK
_DEFINE_MK = 1

include string.mk

# $1 - file path, like: /usr/include/stdio.h
# $2 - definition name, like HAVE_STDIO_H=y
define export_if_file_exists
$(if $(wildcard $(1)), \
  $(eval export $(2) = y); \
  $(if $(DEBUG),$(info Found $(1), define $(2)=y));, \
  $(if $(DEBUG),$(info Not found $(1), do not define $(2))); \
)
endef

# Find command in env and define CMD=[/path/to/cmd] and HAVE_CMD=[y|n]
# $1: command name, like qemu-nbd
# $2: alias name, for example, if $1=clang++, $2 could be clangxx
define ___detect_cmd
$(if ${DEBUG},$(info __detect_cmd,${1},${2}))
$(if ${2},$(eval __Cmd_${1} := $(call underscore_non_alnum,$(call toupper_shell,${2}))))
$(eval __Cmd_${1} ?= $(call underscore_non_alnum,$(call toupper_shell,${1})))
$(eval ${__Cmd_${1}} := $(shell which ${1} 2>/dev/null | grep -v ^alias))
$(if ${${__Cmd_${1}}}, \
  $(eval export HAVE_${__Cmd_${1}} := y), \
  $(eval export HAVE_${__Cmd_${1}} := n) \
)
$(if ${DEBUG}, $(info __Cmd_${1} ${__Cmd_${1}} = ${${__Cmd_${1}}}))
$(if ${DEBUG}, $(info HAVE_${__Cmd_${1}} = ${HAVE_${__Cmd_${1}}}))
endef
define detect_cmd
$(strip $(call ___detect_cmd,${1},${2}))
endef

# Check command exist or not
# $1: command name, like qemu-nbd
#
# return y or n
define ___check_cmd
__Cmd_${1} := $(shell which ${1} 2>/dev/null | grep -v ^alias)
$$(if $${__Cmd_${1}}, $$(shell echo y), $$(shell echo n))
endef
define check_cmd
$(strip $(eval $(call ___check_cmd,${1})))
endef

# Do some checks
ifdef TEST
  $(call export_if_file_exists,/usr/include/stdio.h,HAVE_STDIO_H)
  $(call export_if_file_exists,/usr/include/nonsence.h,HAVE_NONSENSE_H)
  ifndef HAVE_STDIO_H
    $(error "Not define HAVE_STDIO_H")
  endif
  ifdef HAVE_NONSENSE_H
    $(error "Never found HAVE_NONSENSE_H")
  endif

  $(call detect_cmd,ls)
  ifneq (${HAVE_LS},y)
    $(error detect_cmd ls failed)
  endif
  $(call detect_cmd,abc++,abcxx)
  ifneq (${HAVE_ABCXX},n)
    $(error detect_cmd abcxx failed, )
  endif

  ifneq ($(call check_cmd,ls),y)
    $(error check_cmd: failed, not found ls)
  endif
  ifneq ($(call check_cmd,nonsense),n)
    $(error check_cmd failed)
  endif
endif # end of TEST

endif # end of _DEFINE_MK
