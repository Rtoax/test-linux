include arch.mk
include musl-libc.mk
include os.mk
include user.mk

SFX_MAX_N := 13

target-y += arch
target-y += os
target-y += user
target-${USE_MUSL_LIBC} += musl-libc

CFLAGS += ${cflags-arch}
CFLAGS += ${OS_CFLAGS}
CFLAGS += ${musl-libc-cflags}
CFLAGS += ${user-cflags}

prog-y += ${target-y}
prog-y += prep.sh
