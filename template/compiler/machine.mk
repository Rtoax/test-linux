# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# -march=  Machine Architecture
# -mcpu=   Machine CPU
# -mtune=
#
# Definitions:
# - CC_SUPPORT_m32=[y]
# - CC_MACHINE=[x86_64-linux-gnu]
# - CC_MACHINE_CFLAGS=[-march=native]
#
ifndef _COMPILER_MACHINE_MK
_COMPILER_MACHINE_MK = 1

include dir.mk
include compiler/check.mk
include file.mk

cachefile := ${TOPDIR}/template/compiler/.machine.mk.cache
origfile := ${TOPDIR}/template/compiler/machine.mk

ifeq ($(call is_newer,${cachefile},${origfile}),y)
  include ${cachefile}
else
include bits/mk-cache.mk

$(call mkcache_generate,${cachefile},${origfile})

CC_SUPPORT_m32 := $(findstring y,$(call compiler_support_option_link,$(CC),-m32))
CC_MACHINE := $(shell ${CC} -dumpmachine)

ifeq ($(shell uname -m),ppc64le)
  # Note: ‘-m64’ requires a PowerPC64 cpu
  CC_MACHINE_CFLAGS := -mcpu=native -m64
else ifeq ($(shell uname -m),riscv64)
  # riscv not support native,
  # fedora 45 qemu-riscv64 version 11.1.3 is rv64imafdc_zicsr_zifencei
  CC_MACHINE_CFLAGS := -march=rv64imafdc_zicsr_zifencei
else
  CC_MACHINE_CFLAGS := -march=native
endif

$(call mkcache_append,CC_SUPPORT_m32,${cachefile})
$(call mkcache_append,CC_MACHINE,${cachefile})
$(call mkcache_append,CC_MACHINE_CFLAGS,${cachefile})

endif # end of cache file exist

ifdef DEBUG
  $(info CC: ${CC})
  $(info CC_SUPPORT_m32: ${CC_SUPPORT_m32})
  $(info CC_MACHINE: ${CC_MACHINE})
  $(info CC_MACHINE_CFLAGS: ${CC_MACHINE_CFLAGS})
endif

endif
