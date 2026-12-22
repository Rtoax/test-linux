# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - PS=[/usr/bin/ps]
# - HAVE_PS=[y|n]
# - HAVE_PROCPS_NG_DEVEL=[y|n]
#
ifndef _PROCPS_NG_MK
_PROCPS_NG_MK = 1

include define.mk

$(call detect_cmd,ps)
$(call export_if_file_exists,/usr/include/libproc2,HAVE_PROCPS_NG_DEVEL)

endif # end of _PROCPS_NG_MK
