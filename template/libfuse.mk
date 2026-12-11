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

$(call check_file_and_def,${FUSE_H},HAVE_LIBFUSE_H)
$(call find_cmd_and_def,fusermount)

endif # end of _LIBFUSE_MK
