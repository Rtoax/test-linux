# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Input definitions:
#
# Output definitions:
#
ifndef _RDMA_MK
_RDMA_MK = 1

include define.mk

$(call export_if_file_exists,/usr/include/infiniband/ib.h,HAVE_INFINIBAND_IB_H)
$(call export_if_file_exists,/usr/include/rdma/rsocket.h,HAVE_RDMA_RSOCKET_H)

endif
