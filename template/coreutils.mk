# SPDX-License-Identifier: GPL-3.0
#
# Output definitions:
# - HAVE_COREUTILS=[y|n]
#
# - HAVE_CMD_COREUTILS=[y|n]
# - CMD_COREUTILS=[/usr/bin/coreutils]
#
ifndef _COREUTILS_MK
_COREUTILS_MK = 1

include define.mk

# AlmaLinux Kitten 10 (Lion Cub) riscv64 /usr/bin/ls is script with shebang
# #!/usr/bin/coreutils
$(call detect_cmd,coreutils,cmd_coreutils)

$(call export_if_file_exists,/usr/bin/echo,HAVE_COREUTILS)

endif # end of _COREUTILS_MK
