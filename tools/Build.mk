include asciidoc.mk
include asciidoctor.mk
include fastfetch.mk
include ffmpeg.mk
include git.mk
include latexmk.mk
include libsmbios.mk
include lm_sensors.mk
include mbw.mk
include neofetch.mk
include ndctl.mk
include podman.mk
include smartmontools.mk
include tmux.mk
include vim.mk
include fs/xfsprogs.mk
include zstd.mk
include fio.mk
include supermin.mk

subdir-y += acpica-tools
subdir-${HAVE_ASCIIDOC} += asciidoc
subdir-${HAVE_ASCIIDOCTOR} += asciidoctor
subdir-y += bash
subdir-y += bc
subdir-y += binfmt
subdir-y += capability
subdir-y += capstone
subdir-y += cdrkit
subdir-y += cmake
subdir-y += coreutils
subdir-y += code-formatter
subdir-y += cpio
subdir-y += crash
subdir-y += criu
subdir-y += design-patterns
subdir-y += dialog
subdir-y += dos2unix
subdir-y += elfutils
subdir-y += ethtool
subdir-y += evtest
subdir-y += expect
subdir-${HAVE_FASTFETCH} += fastfetch
subdir-${HAVE_FFMPEG} += ffmpeg
subdir-${HAVE_FIO} += fio
subdir-y += fmtlib
subdir-y += fontconfig
subdir-y += fstabd
subdir-y += gawk
subdir-y += gdisk
subdir-${HAVE_GIT} += git
subdir-y += grep
subdir-y += heatmap
subdir-y += hwloc
subdir-y += io_uring
subdir-y += iproute
subdir-y += jq
subdir-y += json-c
subdir-y += kasan
subdir-y += kbd
subdir-${HAVE_LATEXMK} += latexmk
subdir-y += libblockdev
subdir-y += libfuse
subdir-y += libisoburn
subdir-y += nbdkit
subdir-${HAVE_LIBSMBIOS} += libsmbios
subdir-y += libguestfs
subdir-y += libosinfo
subdir-y += libtracefs
subdir-y += livepatch
subdir-${HAVE_LM_SENSORS} += lm_sensors
subdir-y += lsof
subdir-y += makeself
subdir-${HAVE_MBW} += mbw
subdir-y += memcached
subdir-y += nasm
subdir-y += nbd
subdir-${HAVE_NDCTL} += ndctl
subdir-y += net-tools
subdir-y += NetworkManager
subdir-y += ncurses
subdir-${HAVE_NEOFETCH} += neofetch
subdir-y += notcurses
subdir-y += nginx
subdir-y += ostree
subdir-y += pahole
subdir-y += perf
subdir-${HAVE_PODMAN} += podman
subdir-y += poppler
subdir-y += postgresql
subdir-y += printk
subdir-y += procps-ng
subdir-y += psmisc
subdir-y += rdma-core
subdir-y += readline
subdir-y += redis
subdir-y += sed
subdir-y += skopeo
subdir-${HAVE_SMARTMONTOOLS} += smartmontools
subdir-y += sqlite
subdir-y += static_key
subdir-y += sudo
subdir-${HAVE_SUPERMIN} += supermin
subdir-${HAVE_SYSBENCH} += sysbench
subdir-y += sysstat
subdir-y += tcpdump
subdir-${HAVE_TMUX} += tmux
subdir-y += userspace-rcu
subdir-y += util-linux
subdir-${HAVE_VIM} += vim
subdir-${HAVE_XFSPROGS} += xfsprogs
subdir-y += xterm
subdir-y += zlib
subdir-${HAVE_ZSTD} += zstd
