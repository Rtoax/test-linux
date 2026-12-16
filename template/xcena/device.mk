# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Output definitions:
# - XCENA_PCI_VENDOR_ID=[20A6]
# - HAVE_XCENA_DEV=[y|n]
#
# Refs:
# - https://github.com/xcena-dev/public_sdk_release/releases
# - https://admin.pci-ids.ucw.cz/read/PC/20A6
#
ifndef _XCENA_DEVICE_MK
_XCENA_DEVICE_MK = 1

include pciutils.mk

XCENA_PCI_VENDOR_ID := 20A6

HAVE_XCENA_DEV := n

# Your system has Nvidia DEV card
# FIXME: not accurate, pci bridge in here too
ifneq ($(shell lspci -d ${XCENA_PCI_VENDOR_ID}:*),)
  HAVE_XCENA_DEV := y
endif

ifdef DEBUG
  $(info HAVE_XCENA_DEV = ${HAVE_XCENA_DEV})
endif

export HAVE_XCENA_DEV

endif
