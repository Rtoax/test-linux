# SPDX-License-Identifier: GPL-3.0
ifndef _TARGET_VDSO_MK
_TARGET_VDSO_MK = 1

# If your Build.mk include vdso.mk, then, you could use prep-y+=${VDSO_NAME}
$(eval $(call add_vdso_target,${VDSO_NAME}))

endif
