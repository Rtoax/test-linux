# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Targets list:
# - target-pxcc-y
# - target-pxccxx-y
#
# Flags:
# - CFLAGS_PXCC=
# - CFLAGS_PXCCXX=
# - LDFLAGS_PXCC=
# - LDFLAGS_PXCCXX=
#
ifndef _TARGET_XCENA_MK
_TARGET_XCENA_MK = 1

include cflags.mk
include bits/targets.mk
include xcena/sdk.mk

ifdef DEBUG
  CFLAGS_PXCC += ${cflags_debug}
  CFLAGS_PXCCXX += ${cflags_debug}
endif

${OUTPUT}%.cpp.xcena.o: %.cpp | ${OUTPUT}
	@$(call log_obj,${PXCCXX},$(@))
	${Q}$(PXCCXX) -MMD -MT $(@) -MF $(@:=.d) -o $(@) -c $(<) $(CFLAGS_PXCCXX) $(CFLAGS_PXCCXX_$(*))

$(target-pxccxx-y): %:
	@$(call log_tgt,${PXCCXX} LD,$(@))
	${Q}$(PXCCXX) -o $(@) $(^) $(LDFLAGS_PXCCXX) $(LDFLAGS_PXCCXX_$(*))

${OUTPUT}%.c.xcena.o: %.c | ${OUTPUT}
	@$(call log_obj,${PXCC},$(@))
	${Q}$(PXCC) -MMD -MT $(@) -MF $(@:=.d) -o $(@) -c $(<) $(CFLAGS_PXCC) $(CFLAGS_PXCC_$(*))

$(target-pxcc-y): %:
	@$(call log_tgt,${PXCC} LD,$(@))
	${Q}$(PXCC) -o $(@) $(^) $(LDFLAGS_PXCC) $(LDFLAGS_PXCC_$(*))

$(call target_objects_append_output_prefix,${target-pxccxx-y})
$(call add_target_objects,.cpp,.cpp.xcena.o,${target-pxccxx-y})
$(call add_target_depends,${target-pxccxx-y},.cpp.xcena.o.d)

$(call target_objects_append_output_prefix,${target-pxcc-y})
$(call add_target_objects,.c,.c.xcena.o,${target-pxcc-y})
$(call add_target_depends,${target-pxcc-y},.c.xcena.o.d)

endif
