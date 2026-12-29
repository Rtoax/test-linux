# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - FIO=[/usr/bin/fio]
# - HAVE_FIO=[y|n]
#
ifndef _FIO_MK
_FIO_MK = 1

include define.mk

$(call detect_cmd,fio)

endif # end of _FIO_MK
