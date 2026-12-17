# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2022-2026 Rong Tao. All rights reserved.
#
# Input definitions:
# - __IN_KMOD__ defined in scripts/make_tl.sh
# - SFX_MAX_N=[10]: max number of program/object '.x' suffix, such as .1 .2 .3
#
ifndef _MAIN_MK
_MAIN_MK = 1

CC ?= gcc
CXX ?= g++
AS ?= as
NASM ?= nasm
OBJCOPY ?= objcopy
subdir-y ?=

include VERSION
include cflags.mk
include mkflags.mk
include shell.mk
include ansi.mk
include user.mk
include verbose.mk
include arch.mk
include dir.mk
include log.mk
include output.mk

$(if $(subdir-y), $(eval include targets/subdir-header.mk))

# %prep means prep in current directory, it's must be in front of all targets.
build-targets += $(prep-y)
build-targets += $(OUTPUT)
build-targets += $(target-liba-y) $(target-libso-y) $(target-libso-cpp-y)
build-targets += $(target-y)
build-targets += $(target-as-y)
build-targets += $(target-asm-y) $(target-asm-std-y)
build-targets += $(target-cpp-y)
build-targets += $(target-llvm-ll-y)
build-targets += $(call append_output_prefix,${target-bpf-y}) # ${OUTPUT}/.bpf.o
build-targets += $(target-btf-y)
build-targets += $(target-rust-y)
build-targets += $(target-nvcc-y)
build-targets += $(target-nvcc-libso-y)
build-targets += $(target-hipcc-y)
build-targets += $(target-hipcc-libso-y)
build-targets += $(target-htcc-y)
build-targets += $(target-htcc-libso-y)
build-targets += $(target-lscc-y)
build-targets += $(target-lscc-libso-y)
build-targets += $(target-go-y)
build-targets += $(target-java-y)
build-targets += $(target-pxcc-y) $(target-pxccxx-y)

SFX_MAX_N ?= 10
# 1 2 3 ...
SRC_SFX_LIST := $(shell seq 1 1 ${SFX_MAX_N})
# %.1 %.2 %.3 ...
MK_TGT_SFX_LIST := $(patsubst %,\%.%,${SRC_SFX_LIST})

# add_prog_log() - add program to build-targets
#
# If you want to test a program twice, add a .N suffix to the program, for
# example: prog-y := a.sh a.sh.1
#
# Arguments:
# $1: target name, like 'name' in 'name-y'
# $2: target extension, like '.sh' for shell, could be a list
# $3: log extension, like '.log', '.prog.log'
define add_prog_log
# without .N suffix
${1}-y-orig := $$(filter-out $${MK_TGT_SFX_LIST},$$(${1}-y))
# log with .N suffix
$$(if ${ext}, \
  $$(foreach ext, ${2}, \
    $$(eval ${1}-y-sfx := $$(filter-out $${${1}-y-orig},$$(${1}-y))) \
    $$(foreach sfx, $${SRC_SFX_LIST}, \
      $$(eval ${1}-y-sfx := $$(patsubst %${ext}.$${sfx},$${OUTPUT}%${ext}${3}.$${sfx},$$(${1}-y-sfx))) \
    ) \
  ), \
  $$(eval ${1}-y-sfx := $$(filter-out $${${1}-y-orig},$$(${1}-y))) \
  $$(foreach sfx, $${SRC_SFX_LIST}, \
    $$(eval ${1}-y-sfx := $$(patsubst %.$${sfx},$${OUTPUT}%${3}.$${sfx},$$(${1}-y-sfx))) \
  ) \
)
# all logs
build-targets += $$(patsubst %,$${OUTPUT}%${3},$$(${1}-y-orig)) $${${1}-y-sfx}
endef

# see targets/{prog,shell,make,python,bpftrace}.mk
$(if ${prog-y}, $(eval $(call add_prog_log,prog,,.prog.log)))
$(if ${shell-y}, $(eval $(call add_prog_log,shell,.sh,.log)))
$(if ${make-y}, $(eval $(call add_prog_log,make,.mk .mak,.log)))
$(if ${python-y}, $(eval $(call add_prog_log,python,.py,.log)))
$(if ${bpftrace-y}, $(eval $(call add_prog_log,bpftrace,.bt,.log)))

ifeq (${KMOD}, y)
  $(if ${__IN_KMOD__}, $(eval build-targets += kmods-build))
  $(if ${__IN_KMOD__}, $(eval target-clean-y += kmods-clean))
endif

# %post means post in current directory, it's must be in front of subdir, when
# current directory done first, subdir startup.
build-targets += $(post-y)
build-targets += $(subdir-y-build)

$(if ${DRY_RUN}, $(eval build-targets := $(subdir-y-build)))

ifdef DEBUG
  $(info TEMPLATE_VERSION = ${TEMPLATE_VERSION})
  $(info build-targets = ${build-targets})
  $(info SFX_MAX_N = ${SFX_MAX_N})
  $(info SRC_SFX_LIST = ${SRC_SFX_LIST})
endif

.PHONY: build
build: $(build-targets)
	@$(call log_obj,BUILD DONE,$(call strip_topdir_prefix,$(shell realpath .)))

.PHONY: clean
clean: $(subdir-y-clean) $(target-clean-y)
	@$(call log_tgt,CLEAN,${build-targets} ${target-clean-y})
	${Q}rm -rf ${build-targets}
	${Q}rm -f *.o *.o.d
	${Q}rm -f *.log *.out *.class
	${Q}rm -f *.so *.so.* *.a
	${Q}rm -f *.dat *.bin
	@$(call log_obj,CLEAN DONE,$(call strip_topdir_prefix,$(shell realpath .)))

.PHONY: reset
reset:
	$(call log_success,Reset)
	$(call log_reset)

.PHONY: done
done:
	$(call log_success,Done)
	$(call log_display_failed)

# All helpers, only include targets/helpers.mk if helpers.mk was included.
$(if ${_HELPERS_MK}, $(eval include targets/helpers.mk))
$(if ${OUTPUT}, $(eval include targets/output.mk))
$(if ${target-as-y}${target-asm-y}${target-asm-std-y}, $(eval include targets/asm.mk))
include targets/c.mk
$(if ${target-cpp-y}, $(eval include targets/cpp.mk))
$(if $(target-liba-y), $(eval include targets/liba.mk))
$(if $(target-libso-y)$(target-libso-cpp-y), $(eval include targets/libso.mk))
$(if $(target-llvm-ll-y), $(eval include targets/llvm.mk))
$(if $(target-bpf-y)$(target-btf-y)${VMLINUX_H}, $(eval include targets/bpf.mk))
$(if $(target-rust-y), $(eval include targets/rust.mk))
$(if $(target-nvcc-y)$(target-nvcc-libso-y)$(target-liba-y), $(eval include targets/cuda.mk))
$(if $(target-hipcc-y)$(target-hipcc-libso-y)$(target-liba-y), $(eval include targets/hip.mk))
$(if $(target-htcc-y)$(target-htcc-libso-y)$(target-liba-y), $(eval include targets/hpcc.mk))
$(if $(target-lscc-y)$(target-lscc-libso-y)$(target-liba-y), $(eval include targets/luca.mk))
$(if $(target-pxcc-y)$(target-pxccxx-y), $(eval include targets/xcena.mk))
$(if $(shell-y), $(eval include targets/shell.mk))
$(if $(prog-y), $(eval include targets/prog.mk))
$(if $(make-y), $(eval include targets/make.mk))
$(if $(bpftrace-y), $(eval include targets/bpftrace.mk))
$(if $(python-y), $(eval include targets/python.mk))
$(if $(target-go-y), $(eval include targets/golang.mk))
$(if $(target-java-y), $(eval include targets/java.mk))
ifeq (${KMOD}, y)
  $(if ${__IN_KMOD__}, $(eval include targets/kmod.mk))
endif
$(if $(subdir-y), $(eval include targets/subdir-footer.mk))
# VDSO_NAME defined in vdso.mk
$(if ${VDSO_NAME}, $(eval include targets/vdso.mk))
$(if ${GEN_CC_MACROS_H}, $(eval include targets/compiler.mk))

endif
