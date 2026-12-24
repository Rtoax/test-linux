include coreutils.mk

# AlmaLinux Kitten 10 (Lion Cub) riscv64 /usr/bin/ls is script with shebang
# #!/usr/bin/coreutils
subdir-${HAVE_CMD_COREUTILS} += coreutils
subdir-y += dd
subdir-y += mkfifo
subdir-y += nl
subdir-y += od
subdir-y += printf
subdir-y += split
subdir-y += stat
subdir-y += tr
subdir-y += tty
subdir-y += uname

prog-y += expr.sh
prog-y += stty.sh
prog-y += timeout.sh
