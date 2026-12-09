# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Output definitions:
# - HAVE_CLANG=[y|n]
# - HAVE_CLANGXX=[y|n]
# - HAVE_CLANG_OFFLOAD_BUNDLER=[y|n]
#
# - CLANG=[/usr/bin/clang]
# - CLANGXX=[/usr/bin/clang++]
# - CLANG_OFFLOAD_BUNDLER=[/usr/bin/clang-offload-bundler]
#
# - CLANG_MACHINE=[x86_64-pc-linux-gnu]
#
# Functions:
#
ifndef _CLANG_MK
_CLANG_MK = 1

include shell.mk
include define.mk

$(call find_cmd_and_def,clang)
$(call find_cmd_and_def,clang++,clangxx)
$(call find_cmd_and_def,clang-offload-bundler)

CC ?= ${CLANG}
CXX ?= ${CLANGXX}

ifeq ($(CLANG),)
  $(warning Not found clang, please install clang first)
else
  CLANG_MACHINE := $(shell ${CLANG} -dumpmachine)
endif

ifdef DEBUG
  $(info CLANG_MACHINE = ${CLANG_MACHINE})
endif

endif # end of _CLANG_MK
