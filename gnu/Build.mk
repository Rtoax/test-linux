# SPDX-License-Identifier: GPL-3.0
subdir-y := binutils
subdir-y += findutils
subdir-y += gcc
subdir-y += gdb
subdir-y += gettext
subdir-y += glibc
subdir-y += gnupg
subdir-y += make

target-y := __GNUC__

prog-y += asciilogo.sh
