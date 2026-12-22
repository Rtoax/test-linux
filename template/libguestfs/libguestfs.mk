# SPDX-License-Identifier: GPL-3.0
#
# https://github.com/libguestfs/libguestfs
#
# Output definitions:
# - GUESTFISH=[/usr/bin/guestfish]
# - GUESTMOUNT=[/usr/bin/guestmount]
# - GUESTUNMOUNT=[/usr/bin/guestunmount]
# - HAVE_GUESTFISH=[y|n]
# - HAVE_GUESTMOUNT=[y|n]
# - HAVE_GUESTUNMOUNT=[y|n]
#
ifndef _LIBGUESTFS_LIBGUESTFS_MK
_LIBGUESTFS_LIBGUESTFS_MK = 1

include define.mk

$(call detect_cmd,guestfish)
$(call detect_cmd,guestmount)
$(call detect_cmd,guestunmount)

endif # end of _LIBGUESTFS_LIBGUESTFS_MK
