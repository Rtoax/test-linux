# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
# ref: https://github.com/dell/libsmbios
#
# Output definitions:
# - HAVE_LIBSMBIOS=[y|n]
#
ifndef _LIBSMBIOS_MK
_LIBSMBIOS_MK = 1

include library.mk
include define.mk

export HAVE_LIBSMBIOS := $(call have_library,libsmbios_c.so)
$(call export_if_file_exists, /usr/include/smbios_c, HAVE_LIBSMBIOS_H)
$(call detect_cmd,smbios-sys-info)
$(call detect_cmd,smbios-sys-info-lite)

ifdef DEBUG
  $(info HAVE_LIBSMBIOS = ${HAVE_LIBSMBIOS})
endif

endif
