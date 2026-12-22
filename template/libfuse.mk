# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - HAVE_LIBFUSE_H=[y|n]
#
# - FUSERMOUNT=[/usr/bin/tmux]
# - HAVE_FUSERMOUNT=[y|n]
#
ifndef _LIBFUSE_MK
_LIBFUSE_MK = 1

include define.mk

FUSE_H := /usr/include/fuse.h

$(call export_if_file_exists,${FUSE_H},HAVE_LIBFUSE_H)
$(call detect_cmd,fusermount)

endif # end of _LIBFUSE_MK
