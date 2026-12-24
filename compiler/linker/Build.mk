# SPDX-License-Identifier: GPL-3.0
include binutils.mk

LD_LLD := $(shell which lld 2>/dev/null)
LD_MOLD := $(shell which mold 2>/dev/null)

subdir-y := script
subdir-y += LD_PRELOAD

target-y += attribute
target-y += bfd
target-${HAVE_LD_GOLD} += gold
ifneq ($(wildcard $(LD_LLD)),)
  target-y += lld
else
  $(warning "WARNING: not found mold lld")
endif
ifneq ($(wildcard $(LD_MOLD)),)
  target-y += mold
else
  $(warning "WARNING: not found mold linker")
endif
target-y += pushsection

prog-y := LD_SHOW_AUXV.sh
prog-y += $(filter-out attribute pushsection, ${target-y})

CC := gcc
LD := ld

# Use the bfd linker instead of the default linker.
LDFLAGS_bfd := -fuse-ld=bfd
# Use the gold linker instead of the default linker.
LDFLAGS_gold := -fuse-ld=gold
# Use the LLVM lld linker instead of the default linker.
LDFLAGS_lld := -fuse-ld=lld
# Use the Modern Linker (mold) instead of the default linker.
LDFLAGS_mold := -fuse-ld=mold
LDFLAGS_pushsection := -nostdlib
LDFLAGS_attribute := -nostdlib
