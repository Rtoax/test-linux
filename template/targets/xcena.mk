# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Targets list:
# - target-pxcc-y
#
ifndef _TARGET_XCENA_MK
_TARGET_XCENA_MK = 1

include bits/targets.mk
include xcena/sdk.mk

${OUTPUT}%.cpp.xcena.o: %.cpp | ${OUTPUT}
	@$(call log_obj,${PXCC},$(@))
	${Q}$(PXCC) -MMD -MT $(@) -MF $(@:=.d) -o $(@) -c $(<) $(CFLAGS_PXCC) $(CFLAGS_PXCC_$(*))

$(target-pxcc-y): %:
	@$(call log_tgt,${PXCC} LD,$(@))
	${Q}$(PXCC) -o $(@) $(^) $(LDFLAGS_PXCC) $(LDFLAGS_PXCC_$(*))

$(call target_objects_append_output_prefix,${target-pxcc-y})
$(call add_target_objects,.cpp,.cpp.xcena.o,${target-pxcc-y})
$(call add_target_depends,${target-pxcc-y},.cpp.xcena.o.d)

endif
