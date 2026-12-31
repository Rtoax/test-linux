# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).


## Unreleased

#### AI
#### Breaking Changes
#### Added
- fio: first commit;
- add edge directory;
- gnu: add gettext subdir;
- `proc_helpers`: add `proc_stat()`;
- readelf: first commit;
#### Changed
- virt: rename virttype.sh to vtype.sh;
#### Deprecated
#### Documentation
- images: add logo-penguin.svg as test-linux logo;
- cxl: add microchip.rst;
- cxl: add asteralabs.rst;
- cxl: add skhynix.rst and micron.rst;
- coreos: add rhcos.rst from ostools;
- add ignition.rst;
- add ascend.rst;
- add rpm-ostree.rst from ostools;
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Scripts
- add libserver.sh;
- libcpu.sh: add `get_cpu_vendor_module_name()`;
- libstring.sh: add `__normalize_string()`;
- add libhist.sh from bench-linux (ostools);
- liblog.sh: add abort();
- add findtl.sh to display test-linux root;
#### Tools
- add container directory;
- add supermin;
- add fio;
- add flamegraph directory;
- stress-ng: first commit;
- ignition: add examples from ostools;
- add ignition;
- lorax: add livemedia-creator from ostools;
- ostree: add ostree-build.sh from ostools;
- rpm-ostree: add compose from ostools;
- add dos2unix;
- gettext: add xgettext subdir;
- procps-ng: add pidof subdir;
#### Template
- add supermin.mk;
- define.mk: add `cmd_exists()`;
- binutils.mk: add `HAVE_LD_GOLD`;
- add coreutils.mk;
- gnu: add gettext.mk;
- add gnu subdir and move gnu.mk to gnu/logo.mk;
- user.mk: add `CONFIG_USER`;
- user.mk: define user-cflags and not append CFLAGS;
- virt.mk: add `virt-cflags`;
- add virt.mk;
- define.mk: rename `check_file_and_def()` to `export_if_file_exists()`;
- define.mk: rename `find_cmd_and_def()` to `detect_cmd()`;


## [v2.4.18] Wine 2026-12-21

#### AI
- codex: install codex with npm;
#### Breaking Changes
- riscv: first commit;
#### Added
- xcena/sdk: add fakeSDK;
- riscv64: test -march=;
- cpp/std: add sort;
- xcena/sdk: add [sort.cpp](https://xcena-dev.github.io/sdk_release/tools/pxcc.html);
- xcena/sdk: add kernels.cpp;
- almalinux10 support riscv64 container;
- xcena/sdk: test `__pxl_kernel__`;
- c: `__restrict` since C99;
- xcena/sdk: add hello.cu;
- cxl: xcena: add sdk subdir;
- dnf/yum.repos.d: add epel.repo;
- cuda/samples: add context.cu;
- qemu: add `sw_64` subdir;
- cuda: add vcuda subdir;
- cuda/blas: test cublasSetMatrix.cu;
- cuda: add cuobjdump subdir;
- clang: add clang-offload-bundler;
- glibc/wchar: test wcwidth();
- cuda/scripts: add `ioctl.bt`;
- cuda/scripts: add `nvidia_mmap.bt`;
- gpu: add [GPUDirect RDMA](https://docs.nvidia.com/cuda/gpudirect-rdma);
#### Changed
#### Deprecated
#### Documentation
- add `PRE_COMMIT`;
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Scripts
- libos.sh: move distro.sh code into libso.sh, naming `get_distro_name()`;
- add scripts/updates/upgrade-vms.sh;
- add libgit.sh;
- add compress-empty-lines;
#### Tools
- coreutils: add uname subdir;
- podman: add run subdir;
- ncurses: add terminfo subdir;
- add libfuse subdir;
- poppler/pdftoppm: add pdf2image.sh;
- add poppler: pdftoppm;
- plotcake: add some circle unicode support;
- plotcake: support "❤" HEAVY BLACK HEART;
- plotcake: support "♡" WHITE HEART SUIT;
- plotcake: add compat.h;
#### Template
- add `PRE_COMMIT`;
- ansi.mk: remove tput variables;
- add bits/check.mk `error_empty()` function;
- main.mk: not include targets/cpp.mk by default;
- main.mk: not include targets/compiler.mk by default, use `GEN_CC_MACROS_H=y`;
- main.mk: not include targets/asm.mk by default;
- vdso.mk: add `add_vdso_target()`;
- main.mk: only include targets/main.mk if Build.mk included vdso.mk;
- add targets/xcena.mk;
- add xcena/sdk.mk;
- add xcena/device.mk;
- add libfuse.mk;
- add poppler.mk;
- helpers.mk: add `add_helpers_prefix_ldflags()`;


## [v2.4.17] Visa 2026-12-03

#### Breaking Changes
#### Added
- glibc/math: add floor.c;
- glibc: add mkfifoat.c test;
- glibc/pthread: add non-portable(`_np`) subdir;
- glibc: add musl-libc subdir;
#### Changed
- plotcake: rename --stdin-buffer-size to --data-buffer-size;
#### Deprecated
#### Documentation
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Scripts
- runprog.sh: use seperate exec process substitution for log;
#### Tools
- plotcake: support read data from fifo with --fifo;
- plotcake: stdin: use EOFQUIT to stop plotcake;
- coreutils: add mkfifo subdir;
- plotcake: rename --llabel to --legend;
- plotcake: stdin input support semicolon(';');
- plotcake: add log.c;
- plotcake: rename args --lcolor to --color, --lcolors to --colors;
- plotcake: support vertical plotting with arg --vertical-plotting;
- bash: add redirect/process-substitution.sh;
- bash: add eval subdir;
- bash: add mode subdir to test `set -m`;
- plotcake: default transparent background;
- plotcake: shortcut 'x' for x axis type;
- plotcake: shortcut 's' for stacked line;
- plotcake: support stacked line chart with --enable-stacked-line-chart;
- plotcake: add man plotcake.8;
- plotcake: adapt to centos 8, glibc 2.28;
- plotcake: add plotcake.spec;
#### Template
- unicode: add heart.mk and poker.mk;
- main.mk: add `SFX_MAX_N=n` input;
- unicode: add circle.mk, diamond.mk, square.mk, star.mk, triangle.mk;
- musl-libc.mk: add `USE_GNU_LIBC=y|n`;
- binutils.mk: add version functions and support mkcache;


## [v2.4.16] Utopia 2026-11-13

#### Breaking Changes
#### Added
- cuda/samples: add cuobjdump.sh;
- cuda/adapter: add `cuda_adapter_version.h`, release 1.0.0;
- make: add strip.mak test;
- update Fedora 45;
- git: add configs/cestc from ostools;
- git: add configs/foxmail from ostools;
#### Changed
#### Deprecated
#### Documentation
- cxl/xcena: add [sdk](https://xcena-dev.github.io/sdk_release/) and [pxl](https://xcena-dev.github.io/pxl);
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Scripts
#### Tools
- `static_key`: rename s-keys-master to s-keys;
- sysbench: memory: add mode.sh;
#### Template
- procps-ng.mk: add `HAVE_PROCPS_NG_DEVEL`;


## [v2.4.15] Tokyo 2026-11-04

#### Breaking Changes
#### Added
- glibc: add ttyent dir to test ttyent.h;
- glibc: add uchar dir to test uchar.h;
- glibc: add pty dir to test pty.h;
- glibc: add paths dir to test paths.h;
- glibc: add langinfo dir to test langinfo.h;
- glibc: add ulimit dir to test ulimit.h;
- glibc: add cpio dir;
- glibc: add utmpx dir;
- glibc/arpa: add subdirs {tftp,telnet,nameser,ftp};
- glibc/aliases: add setaliasent(), getaliasent(), endaliasent() tests;
- glibc: add aliases subdir;
- glibc: add fts(traverse a file hierarchy) subdir;
- sched: add state subdir;
- sched: add scheduler subdir;
- add top CMakeLists.txt;
- rdma: add iWARP and RoCE subdirs;
- apic: test SRAT table with c;
- cxl/cdat: add cdat.h;
- cxl: add [CDAT](https://docs.kernel.org/driver-api/cxl/platform/cdat.html);
#### Changed
- libs: merge `reboot_helpers.c` into `syscall_helpers.c`;
#### Deprecated
#### Documentation
- glibc: add abbrev.rst;
- cxl: add security.rst;
- tee: add arm/trustzone, amd/sev;
- fs: add exfat.rst;
- distro: add cclinux.rst;
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Scripts
- move libs/file.sh functions into scripts/file.sh;
- move libelf.sh into scripts;
- libos.sh: rename `is_os()` to `is_os_any_of()`;
- move kversion.sh into version dir;
#### Tools
- add userspace-rcu subdir;
- rdma-core: add ibverbs dir;
- add rdma-core;
- ndctl: add nvdimm subdir;
- add fastfetch, neofetch subdir;
- add xfsprogs subdir;
- plotcake: add --stdin-buffer-size argument;
- plotcake: test with tmux;
#### Template
- add tests subdir to test .mk;
- bpftrace.mk: support mkcache;
- arch.mk: add `is_arch_any_of()`;
- os.mk: rename `is_os()` to `is_os_any_of()`;
- bits/mk-cache.mk: rename `make_gen_cachefile()` to `mkcache_generate()`, rename `make_append_var_to_file()` to `mkcache_append()`;
- file.mk: rename `fexist()` to `file_exists()`;
- string.mk: rename `c_ident()` to `to_c_ident()`;
- systemd: add coredump.mk;
- add tests.mk;
- add amd/sme.mk;
- add amd/sev.mk;
- library.mk: `find_library_path()` adapt to alpine musl-libc;
- rename ldconfig.mk to library.mk;
- cflags.mk: add `libs` to cflags include path by default;
- add neofetch.mk;
- add fastfetch.mk;
- fs: add xfsprogs.mk;
- add ffmpeg.mk;
- add expect.mk;


## [v2.4.14] Squirrel 2026-09-29

#### Breaking Changes
- template: release v1.0.0;
#### Added
- glibc: add gnu and features subdir;
- glibc/search: test insque() and remque();
- fs: add ntfs dir;
- openmp: add target subdir to test offload;
- llvm: add offload subdir;
- libs: all header symbols with extern "C";
- virt2phy.c: test CUDA kernel function address;
- llvm: add api subdir;
- test CXL Interleave Granularity with Qemu, see commit 5715ca5b705e ("cxl: test Interleave Granularity with Qemu");
- sysfs: add dmi subdir;
- ubuntu: add snap directory;
#### Changed
- move llvm/c into template/targets/test/;
- move cloud-native into tools;
- move all database into tools;
- move coredump directory into elf directory;
#### Deprecated
#### Documentation
- util-linux: add wipefs.rst;
- mm: rename c-ram.rst to pim.rst;
- add smartmontools.rst;
#### Fixed
#### Linux Kernel
- remove `strncpy()` since v7.2, https://git.kernel.org/pub/scm/linux/kernel/git/kees/linux.git/commit/?id=be568570cf71c5db5d6039ac077d90e3767c2fe1
#### Removed
#### Security
#### Scripts
- library: Set any items without a version number to v0.0.1;
- move `make_tl.sh` into template;
#### Tools
- plotcake: use epoll instead of select;
- ncurses: add alert.c samples;
- git: add describe dir;
- git: add show dir;
- git: add subtree dir;
- vim: add xxd subdir;
- coreutils: add dd, od, printf subdir;
- redis: add stress subdir;
- smartmontools: first commit;
- dracut: add modules.d directory;
#### Template
- only test if `TEST` defined to speed up Build.mk make command;
- add openmp.mk;
- targets/test: add llvm tests;
- add latexmk.mk;
- subdir-header.mk: add `SKIP_SUBDIR=`;
- move scripts/`make_tl.sh` into template;
- add VERSION;
- move Makefile.{build,kmod} into template;
- git.mk: add `HAVE_GIT_SUBTREE`;
- add vim.mk;
- add unicode/mark.mk;
- add smartmontools.mk;
- remove nbd.mk and rename nbdkit directory to nbd;
- add apt.mk, dpkg.mk;


## [v2.4.13] Rock Roll 2026-09-15

#### Breaking Changes
#### Added
- runprog.sh: add -f,--force argument;
- devtmpfs: add cxl directory;
- debugfs: add directories `tracing/events/{pci,pci_controller}`;
#### Changed
- move shell into tools and rename to base;
- git commit message: split `OS:` from `Vers:`;
- git commit message: split `Linux:` from `Vers:`;
- move cve into security directory;
- devtmpfs: move some device/ to devtmpfs directory;
- move licenses directory into Documentation;
#### Deprecated
#### Documentation
- support build `PDF`;
- cxl: add xcena.rst, montage-tech.rst, marvell.rst, ras.rst;
- mm: add c-ram.rst;
- distro: add rocky.rst;
- cxl: add hdm.rst;
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Scripts
- libos.sh: add rocky;
- add liberrno.sh and `liberrno_examples.sh`;
- libfile.sh: fprintf support set open mode -a,-w;
- qemu-vm.sh: cxl: support specify cxl fmw interleave granularity;
- libqemu-ipmi.sh: split from qemu-vm.sh;
- add remove-trailing-whitespace.sh;
- libtime.sh: add `get_nsecs()`;
- add `libtime.sh` and `libtime_examples.sh`;
- split all cxl contents from qemu-vm.sh to libqemu-cxl.sh;
- add libcxl.sh, `libcxl_examples.sh`, libqemu-cxl.sh, `libqemu-cxl_examples.sh`, libyes.sh, `libyes_examples.sh`;
#### Tools
- add bash subdir;
- git: add log subdir;
- coreutils: add tr subdir;
- add pciutils symlink subdir;
- plotcake: support CMakeLists.txt;
- add nbdkit/nbdkit directory;
- sysstat: add iostat, pidstat directory;
- add ima-evm, `lm_sensors`, mbw, sysbench, asciidoc, asciidoctor, acpica-tools, libguestfs/virt-v2v subdir;
#### Template
- gdb.mk: add `gdb_{gt,ge,eq,lt,le}(major, minor)`;
- add procps-ng.mk;
- pciutils.mk: Rename `HAVE_PCIUTILS_PCI_H` to `HAVE_PCIUTILS_HDR`;
- runprog.mk: colorful gray stdout for all targets;
- git.mk: add `git_{gt,ge,eq,lt,le}(major, minor, patchlevel)=[y|n]` functions;
- add nbdkit directory and move libnbd.mk into nbdkit;
- targets/bpftrace.mk: add `BT_ENVS` and `BT_ENVS_x`;
- net/ping.mk: add `host_is_reachable()`;
- numa.mk: add `NUMA_NODE_COUNT`, `numa-cflags`;
- add anaconda.mk, `lm_sensors.mk`, unicode/runes.mk, mbw.mk, sysbench.mk, numa.mk, flatpak.mk, asciidoc.mk, asciidoctor.mk, net/ping.mk, php.mk, libguestfs/{libguestfs.mk,virt-v2v.mk,guestfs-tools.mk};


## [v2.4.12] Queen 2026-08-28

#### Breaking Changes
#### Added
- add standard directory;
- sysfs: add tty relative subdirs;
- elfutils: first commit;
- mindspore: first commit;
- lorax: first commit;
- sysfs: add module subdir;
- cxl: inject: add debugfs and cxl subdir;
- debugfs: add cxl subdir for `/sys/kernel/debug/cxl/`;
- cxl: create region with `/sys` fs;
- sysfs: add `/sys/bus/cxl` and `/sys/devices/platform/ACPI0017:00/` subdir;
- python: test locale/getlocale.py;
- scripts/rootfs: add debian.sh;
- version: config.json: add OpenIPMI;
- acpi: add dsdt.c to test DSDT;
- libubsan: Undefined Behavior Sanitizer library which is used for `-fsanitize=undefined`;
- scripts: add libos.sh, librun.sh;
- qemu-vm.sh: cxl: add volatile-dc-memdev support;
#### Changed
- procfs: rename directory from `process` to `self`;
- copyright add `All rights reserved.` suffix;
- ndctl: cxl: add subdir persistent, volatile;
#### Deprecated
#### Documentation
- devel: add template.rst;
- cxl: add vcs.rst, add product subdir;
- qemu: add bmc.rst;
- add flamegraph.rst, restful.rst, sunfish.rst, openipmi.rst, darwin/index.rst;
- standard: add dmtf;
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Scripts
- runprog.sh: add --tty argument;
- libpcie.sh: move to scripts;
#### Tools
- move all shell/commands into tools directory;
- design-patterns: move to tools;
- procps-ng: move into tools;
- util-linux: add libuuid subdir;
- add skopeo, printk, fontconfig, kbd;
#### Template
- kernel.mk: add `kver_mod_x()` functions;
- kernel.mk: rename `kver_uapi` to `kuapi`;
- version.mk: support specify yes letter, `y|m|?`
- unicode: add arrow.mk;
- sudo.mk: rename `SUDO` to `SUDO_NOPASSWD`;
- cxl.mk: rename `HAVE_CXL_DEVICES` to `HAVE_CXL_DEVICE`;
- add sanitizer.mk, util-linux.mk, unicode/face-emojis.mk;
- file.mk: add fexist() function;
- add systemd/udev.mk, terminal.mk, lorax.mk, elfutils.mk, net/if.mk, bpf/program.mk;
- remove bpf/netfilter.mk;


## [v2.4.11] Phenomenal 2026-08-13

#### Breaking Changes
- bpf: test gcc toolchain;
#### Added
- libfile.sh: add `fprintf()`;
- shell: test `shopt -s inherit_errexit`;
- scripts: add libnet.sh, libuuid.sh, libnbd.sh;
- glibc: test bcmp() and bzero(), memccpy();
- version: config.json: add trace-cmd;
- bpf: add verifier subdir;
- glibc: test usleep(3), strftime(3);
- compiler: test `__builtin_dynamic_object_size()` and `__attribute__((__counted_by__(n)))`;
- glibc: stdlib: test abs,labs,llabs;
- glibc: math: test fabs,fabsf,fabsl;
- shell: test `mapfile` builtin;
- scripts: add libcpu.sh;
- top-Makefile: script support V=1,DEBUG=1;
- cxl/fm: add mctp subdir;
- mctp: add simple demo;
- algorithm: add align/8bits.c;
- cxl: add fm subdir;
- git: add version.sh;
- version: config.json: add libblockdev;
- glibc: add argz subdir;
- bpftrace/samples: add map and let subdir;
- systemd/udev: add kernel-install subdir;
- python: test os.fork();
#### Changed
- bpftrace: PR merged `str_concat()` https://github.com/bpftrace/bpftrace/pull/5265
#### Deprecated
#### Documentation
- release 0.1.0;
- add trace-cmd.rst;
- move cgroup/gnome/device/module/go/compiler/interrupt/cpu/bpf/cpp/kvm/ksmbd/ai/algorithm/arch/driver/hpc/insn/namespace/time/sync/storage/mm/security/qemu/sched/rtos/mm/network/database/glibc/audit/licenses markdowns into Doc;
- add cve,security,elf subdir;
- add oom.rst;
- socket: add broadcast,`SO_LINGER`,multicast,oob,raw,udp,vsodk rst;
- add socket.rst;
- cxl: add fm.rst;
- add libblockdev.rst;
- add time directory;
- add RFC directory;
- script: add deploy-website.sh;
- move trace README.md to Doc as rst;
- add crash;
- add iproute.rst;
#### Fixed
#### Linux Kernel
#### Removed
- vhost: remove upstream linux vhost test kmod code;
#### Security
#### Tools
- plotcake: release v1.6.14: show x axis range in verbose mode;
- util-linux: test 'unshare --bind' with mount-bind.sh;
- util-linux: add unshare,mount subdir;
- add iproute, libblockdev, libtracefs, nbd;
#### Template
- add libnbd.mk, nbd.mk;
- bpf: add gcc.mk, libblockdev.mk, libtracefs.mk, trace-cmd.mk;


## [v2.4.10] Omnipotent 2026-07-29

#### Breaking Changes
- add .gitconfig.sh in rootdir;
#### Added
- cxl/acpi: add cxims.c, rdpas.c;
- acpi: add table subdir;
- bpf: test kfunc `bpf_rcu_read_lock()`/`bpf_rcu_read_unlock()`;
- macro: add `__powerpc64__.c`;
- arch: add s390x, ppc64le;
- distro: install and test alpine;
- add .github/actions/info/action.yml;
- bpftrace/samples: add test subdir;
- glibc/regex: add test time.c;
- cpp/std: add string subdir;
- cxl: info.sh: more;
- e2fsprogs: add metadata.c test;
- bpftrace: playground: add asm.bt test;
- bpf: test `bpf_probe_read_kernel_str()`, `linux >= v5.5`;
- bpf: test `bpf_perf_event_output()`, `linux >= v4.4`;
- bpftrace: add playground subdir;
- uki: add makeuki.sh;
- systemd-udev: add bootctl subdir;
- glibc: add mempcpy() test;
- scripts: add docs/sphinx-serve.service;
#### Changed
- move png and svg to Documentation/images/;
#### Deprecated
#### Documentation
- add liburing.rst;
- cxl: add intel, amd, samsung;
- add boot directory;
- lang: add python;
- storage: add iscsi.rst, scsi.rst, flash.rst;
- fs: add aufs.rst, btrfs.rst, cephfs.rst, cifs.rst, configfs.rst, debugfs.rst, devtmpfs.rst, f2fs.rst, unionfs.rst, fat.rst, ext/ext2/ext3/ext4.rst, squashfs.rst, procfs.rst, ocfs2.rst, nfs.rst, lustre.rst, ksmbd.rst, glusterfs.rst, vfs.rst;
- bpf: add verifier.rst;
- add unwind, compiler;
- cxl: add paper.rst;
- images: add ebpf.png, gnu.webp, cilium.png;
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Tools
- add ndctl;
- add xterm;
- add sysstat subdir;
#### Template
- compiler/macros.mk: support ppc64le;
- compiler/machine.mk: add `CC_MACHINE_CFLAGS`;
- glibc.mk: add `USE_GNU_LIBC`;
- add musl-libc.mk;
- add ndctl.mk;
- bpf-cflags add `__IN_BPF__`;
- fs: add e2fsprogs.mk;
- bcc.mk: add `HAVE_BCC_HDR`;
- add ksyms.mk;
- log.mk: add `log_{info,warn,fail,success}_mk()`;
- bpf/libxdp.mk: add `HAVE_LIBXDP_H`, `HAVE_LIBXDP_XSK_H`, `cflags-libxdp-y`;
- bpf: add fentry.mk, netfilter.mk;
- move `target_objects_append_output_prefix()` to bits/targets.mk;


## [v2.4.9] Namespace 2026-07-09

#### Breaking Changes
#### Added
- make: test `$(or)`;
- clang: test #pragma clang loop unroll(disable);
- patchset.sh: add --single-diff argument;
- bpftrace/samples: add macro subdir;
- scripts/git: add commit-message-stat.sh;
#### Changed
- top Makefile: rename `ERROR_STOP` to `ERROR_ABORT`;
#### Deprecated
#### Documentation
- add vDSO;
- tools: add git.rst;
- cxl: add pcie.rst;
- shell: add env.rst;
#### Fixed
#### Linux Kernel
#### Removed
- cxl: remove README;
#### Security
#### Tools
- add notcurses;
- ncurses: test attribute.c, color.c, color.h;
- plotcake: Release v1.6.11;
#### Template
- add `CC_MACHINE`, `GCC_MACHINE`, `CLANG_MACHINE`;
- compiler: rename m32.mk to machine.mk;
- add bits/targets.mk `add_target_objects()`, `add_target_depends()`, `add_library_depends()` and `add_library_objects()`;
- output.mk: add `target_objects_append_output_prefix()` function;
- targets/hipcc.mk: remove `target-hipcc-liba-y`, use `target-liba-y` instead;
- targets/luca.mk: remove `target-lscc-liba-y`, use `target-liba-y` instead;
- targets/hpcc.mk: remove `target-htcc-liba-y`, use `target-liba-y` instead;
- targets/cuda.mk: remove `target-nvcc-liba-y`, use `target-liba-y` instead;
- targets/c.mk: support specify CC for each target with `CC_${target}=clang`;
- string.mk: add `c_ident()` function;


## [v2.4.8] Memory 2026-06-25

#### Breaking Changes
#### Added
- bpf: kfunc: test `bpf_strlen()`, `bpf_strnlen()`, `bpf_send_signal()`, `bpf_send_signal_thread()`;
- bpftrace/samples: add string subdir;
- rpm: add spec subdir;
- add `__VA_OPT__.cpp` test;
- compiler/types: add `double.c`,`_Float16.c`,`_Float32.c`,`_Float64.c` and move `_Float128.c`,`__bf16.c`,`__float128.c`,`__float80.c`,`__float128.h` into it;
- macro: add arg.c;
- scripts/Makefile.build: add `ALL_SUBDIR`, usage `subdir-y += ${ALL_SUBDIR}`;
#### Changed
#### Deprecated
#### Doc
- add tmux.rst, float-point/index.rst, watchdog.rst;
#### Fixed
#### Linux Kernel
#### Removed
#### Security
#### Tools
- ncurses: add tinfo subdir;
- plotcake: support scaling;
- add expect, evtest;
- util-linux: add fsck subdir;
#### Template
- mk-cache.mk: add `make_gen_cachefile()` and apply;
- file.mk: add `is_newer()` function and apply to mk cache;
- rename `target-prep-y` to `prep-y`;
- rename `target-post-y` to `post-y`;
- nvidia/device.mk: add GB20B and H800;
- pciutils.mk: add `find_pci_device()`;
- add tmux.mk, wayland.mk, rpm.mk;


## [v2.4.7] Lamada 2026-06-09

#### Breaking Changes
- rename `target-prog-y` to `prog-y`;
- rename `target-shell-y` to `shell-y`;
- rename `target-mk-y` to `make-y`;
- rename `target-python-y` to `python-y`;
- rename `target-bt-y` to `bpftrace-y`;
#### Added
- compiler/attribute: test `btf_decl_tag`;
- btf: add `btf_dump.c`;
- glibc: add limits sbudir;
- compiler: add float subdir;
- tty: add read.c;
- ncurses: add tools/loadavg.c, samples, add `ncurses_helpers`;
- scripts: add loadavg.sh;
- add design-patterns directory;
- redis: add {aof,rdb,lua,expire} directory;
- binfmt: add Build.mk;
- podman: add pod,kube subdir;
- cloud-native: add grafana subdir;
#### Changed
- kmod: rename `mod_helpers.c` to `kmod_helpers.c`;
- `make_tl.sh`: rename `__KMOD__` to `__IN_KMOD__`;
- top Makefile: rename `CHECK_ERROR` to `ERROR_STOP`;
#### Deprecated
#### Doc
- move all history.md to history.rst;
- add tools/samples.rst;
- add sched/index.rst, gnu/ncurses.rst, bpf/jit.rst, fs/xfs.rst;
- add pod.rst, efibootmgr.rst, iptables.rst, netfilter.rst, node-exporter.rst, jaeger.rst, skywalking.rst, envoy.rst;
#### Fixed
#### Linux Kernel
- `in_irq()` removed in v6.18-rc2-1-g70e0a80a1f35;
#### Removed
- remove `target-test-y` support, we never use it;
#### Security
#### Tools
- add nginx, ncurses;
#### Template
- add grafana.mk, nginx.mk, ncurses.mk, unicode/table.mk, pkg-config.mk;
- dir.mk: add `list_dir()`;


## [v2.4.6] Kappa 2026-05-14

#### Breaking Changes
- `make_tl.sh`: support kmod compile with `Kbuild`+`Ktarget.mk`, and add `kmod-build-y` target;
- compile kmod and user space code in one make by recursivly;
#### Added
- cloud-native: add prometheus subdir;
- Makefile: add `DRY_RUN`;
- compiler: attribute test packed, pragma test pack;
- sysfs: add pstore subdir;
- Makefile: add TMOUT= to set timeout seconds;
#### Changed
- top-Makefile: rename `USER=` to `USRC=`, because USER is too comment;
#### Deprecated
#### Removed
 - remove make.list;
#### Fixed
#### Security
#### Docs
- add cncf.rst, prometheus.rst, interrupt/gic.rst, interrupt/pic.rst;
#### Tools
- add gdisk, git, libsmbios;
#### Template
- git.mk: add `HAVE_GIT=y`;
- add kmod.mk, libsmbios.mk, prometheus.mk, efibootmgr.mk, uefi.mk;
- define.mk: add `find_cmd_and_def()` and apply to qemu.mk;
- string.mk: add `underscore_non_alnum()`;
- ldconfig.mk: add `find_library_path()`, `have_library()`;
- zstd.mk: add `HAVE_LIBZSTD`, `HAVE_ZSTD`;


## [v2.4.5] J2EE 2026-05-09

#### Breaking Changes
#### Added
- kubernetes: add Build.mk;
- add Unified Kernel Image (UKI);
- git/hooks: add commit-msg;
- stdc: test `c99`, `gnu99`, `c11`, `gnu11`, `c17`, `gnu17`, `c23`, `gnu23`, `c++26`, `gnu++26`;
- Add an AGENTS.md file to guide AI Agents;
- test CVE-2026-31431-Copy-Fail with python and C;
- python: add zlib subdir;
#### Changed
#### Deprecated
#### Removed
- remove all static.sh, use `make STATIC=1` instead;
- remove all pie,sh and nopie.sh, use `make [PIE|NOPIE]=1` instead;
- remove all m32.sh, use `make M32=1` instead;
- remove all clang.sh, use `make CC=clang CXX=clang++` instead;
#### Fixed
#### Security
#### Docs
- add cloud-native dir;
#### Tools
- ostree: add rpm-ostree, https://github.com/coreos/rpm-ostree;
- coreutils: add expr.sh;
- fmtlib: first commit, https://github.com/fmtlib/fmt;
- zlib: add uncompress.c samples;
#### Template
- compiler/check.mk: add `compiler_support_option()`, `compiler_support_option_link()`;
- compiler/m32.mk: remove `feature-m32`;
- compiler/check.mk: remove `check_compiler_option()`, and `check_compiler_option_noS()`;
- nvidia: add check.mk `nvcc_check()`;
- targets/cpp.mk: support compile multiple objects from one source code;
- add pciutils.mk, gdb.mk, kubernetes.mk, podman.mk;


## [v2.4.4] 2026-05-05

#### Breaking Changes
- Ubuntu 26.04 Resolute Raccoon Released;
#### Added
- aarch64/asm: add adrp.s test;
- binutils: add addr2line subdir;
- bpftrace: add tools/sigsnoop.bt, samples/import.bt, samples/`dw_ustack.bt`;
- c: add assignment.c;
- cxl: add bus subdir;
- flatpak: first commit;
- libdwarf: add dwarfdump.sh, samples;
- license: add Mulanv2;
- shell: add bash-completion subdir;
- version/config.json: add libcap-ng;
#### Changed
- move capability into tools;
- move `io_uring` into tools;
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
- add redis.rst;
#### Tools
#### Template
- add libdwarf.mk;
- add output.mk and `append_output_prefix()`;


## [v2.4.3] 2026-04-23

#### Breaking Changes
#### Added
- scripts: add libfile.sh, `qemu-vm_examples.sh`;
- scripts/version: add symlink edk2.sh, add config.c for parse json;
- git/hooks: add pre-push;
- i2c: add info.sh;
- lingspeed: add bmc subdir;
- shell: add pipe.sh test;
- scripts/version: add config.json;
- qemu-vm.sh: support monitor;
- cxl: add info.sh;
- scripts/rootfs/fedora.sh: support build fedora rootfs on ubuntu;
- libstring.sh: add sizeceilfmt();
- scripts: add libstring.sh, liblog.sh;
- libs: add `pcie_helpers.c` and pcie configuration space header type0,type1 check and print functions, `pcie_helpers.map`;
- bpftrace: add return.bt sample;
- qemu-vm.sh: add virtio-fs support;
- read(2): add `read_helpers.c`;
- vfs: add filesnoop.bt;
- syscall/samples: add read subdir;
- cuda/samples: add oom.cu;
- kmod: add alias.sh, scripts/version/kmod.sh;
- cestc: add gpuinfo.sh;
- scripts/version: add capstone.sh, ffmpeg.sh, dracut.sh, ethtool.sh, sed.sh, util-linux.sh;
#### Changed
- move algorithm/rbtree/samples to libs;
- move `cgroup_helpers`, `qcow2_helpers`, `cuda_helpers`, `btf_helpers`, `bpf_helpers`, `oom_helpers`, `trace_helpers`, `mmap_helpers`, `sched_helpers`, `pthread_helpers`, `socket_helpers`, `proc_helpers`, `ksym_helpers`, `syscall_helpers` to libs;
- kvm/playground: rename common.c to `kvm_helpers.c`;
#### Deprecated
#### Removed
- scripts/version: remove useless symlinks;
- remove libversion.sh;
- remove qemu/gdb.sh;
- remove init/initrd/mkfs.sh;
#### Fixed
- scripts: Fix library source path with `BASH_SOURCE`;
#### Security
#### Docs
- add requirements.txt;
- add freebsd.rst;
- add sphinx-static/custom.css;
- add ruankao dir;
- superpod: add history.rst;
- add pxe.rst;
#### Tools
- add json-c subdir;
- add ffmpeg subdir;
#### Template
- add json-c.mk;
- add cxl.mk;
- add qemu.mk;
- bpf/libbpf.mk: add `HAVE_LIBBPF_H`;
- helpers.mk: rename `C_HELPERS` to `TLC_HELPERS`;
- targets/asm.mk: add `%.s.o.bin` target and apply to kvm/playground;
- targets/asm.mk: add `%.asm.o.bin` target and apply to kvm/playground;
- add dracut.mk;


## [v2.4.2] 2026-03-18

#### Breaking Changes
- github: support pages;
#### Added
- add scripts/Makefile.kmod to compile kmods;
- device: add test `platform_device.c`;
- firmware: add scripts/monitor.sh and test `request_firmware()`;
- init: add firmware subdir;
- syscall/samples: add `reboot_helpers.c`;
- syscall/samples: add reboot subdir;
- pcie: add configuration-space/info.sh;
- scripts/version: add libversion.sh, sphinx.sh, latexmk.sh, ndctl.sh, NetworkManater.sh, gnuplot.sh, linux-firmware.sh;
- openmpi: add README.md;
- nvidia: add nvlink;
- add .clang-format-ignore;
- add .gitattributes;
- libvirt: add Build.mk, version.mk;
#### Changed
- move qemu/qemu-vm.sh to scripts/qemu-vm.sh;
- move qemu/libqemu.sh to scripts/libqemu.sh;
- move init/rootfs/fedora-arch.sh to scripts/rootfs/fedora.sh;
- mpi: move mpich/samples to upper directory;
- move all version.sh into scripts/version/ directory;
#### Deprecated
#### Removed
- luca: remove `LUCA_PHASE_II_PROJECT`;
- mpi/samples: remove openmpi.sh;
#### Fixed
#### Security
#### Docs
- add almalinux.rst;
- add cxl.rst, superpod/abbrev.rst;
- add scripts/docs/sphinx-serve.sh;
- add scripts/docs/sphinx-build.sh;
- add ai, shell, network, distro, bigdata, superpod, linux, standard, gpu/amd, binutils, gnuplot;
- add devel/quickstart.rst;
- add images/logo.drawio.svg;
- add bpf/{bcc,bpftrace,libbpf};
- add arch/`sw_64`/;
- remove subsystem.rst;
- add images/logo.svg from linux;
- add `make serve` target;
#### Tools
- add util-linux;
#### Template
- add firmware/linux-firmware.mk;
- add libvirt.mk;
- add mpi/{mpi,mpich,openmpi}.mk;


## [v2.4.1] 2026-03-18

#### Breaking Changes
- OUTPUT: global make variable;
#### Added
- sqlite: first commit;
- add .gitlab directory;
- shell: add `SUDO_USER.sh`;
- libxdp: add version.sh;
- libxdp: add `xdp_helpers.bpf.h`;
- bpf/xdp.mk: add `{attach,detach}_xdp()` functions;
- huawei: add ub-mesh subdir;
- amd: add ualink subdir;
- superpod: first commit;
- add scripts/scripts-install.sh;
- llvm: add llc subdir;
- uefi: add efivarfs subdir;
- cpp: add std/unique to test std::unique();
- kernel: add version.sh;
#### Changed
- top Makefile: remove `gitconfig` target;
- gprof: move to gnu/binutils/ dir;
- `make_tl`: only use `make_tl` for user `rongtao`;
#### Deprecated
#### Removed
- remove xdp/samples totally;
- remove bpf/libbpf/`libbpf_version.c` use bpf/libbpf.mk instead;
- remove `__IGNORE_NOTFOUND_ERROR__` totally;
#### Fixed
#### Security
#### Docs
- add gnu, gpu and bpf subdirectory;
- add index.rst, subsystem.rst, gnu/index.rst;
- add .github/workflows/docs.yml;
- add conf.py like linux/Documentation/conf.py;
- Add Documentation subdir like linux;
#### Tools
- add memcached;
#### Template
- git.mk: remove `git_archive()`, `git_config()`, `git_clean()` functions;
- python: add sphinx.mk;
- python/pytorch.mk: add `HAVE_PYTORCH`;
- move pytorch.mk into python/ dir;
- split python.mk to python/{python,module}.py;
- python.mk: add `python_has_module()`;
- add sqlite.mk;
- targets/asm.mk: support `.S.o` object;
- targets/bpf.mk: add `%.bpf.bc` object;
- targets/c.mk: support compile .c to .N.o;
- targets/llvm.mk: target-llvm-ll-y auto deps .llvm.ll;
- targets/helpers.mk: remove all `__USE_..._HELPERS__`;
- bpf/libbpf.mk: use version.sh;
- add bpf/iter.mk;
- Build.mk include ansi.mk;
- compiler/{m32,std,types}.mk support cache;
- add template/bits/mk-cache.mk;
- compiler/feature.mk support cache;


## [v2.4.0] 2026-03-12

#### Breaking Changes
- template: support Build.mk and need Target.mk if need;
- make: all make use `make_tl.sh`;
#### Added
- go: add version.sh;
- binutils/as: add symlink version.sh;
- btf: add `btf_h` subdir to generate all btf headers;
- java: add version.sh;
- cuda/solver: add solverSp.cu;
- cuda/adapter: add cusolverSp.h;
- ptx: add globaltimer.cu, laneid.cu;
- crypto: add fips subdir;
#### Changed
- rename all .S to .s;
- cuda: cmake: add ptx subdir;
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
#### Tools
- add nasm subdir;
- cmake/samples: add cflags/ subdir;
#### Template
- add readline.mk;
- add tcmalloc.mk;
- add libaio.mk;
- add libxml2.mk;
- add postgresql.mk;
- add capstone.mk;
- dir.mk: CURDIR and HOME is Make builtin;
- add compiler/macros.mk;
- add targets/compiler.mk;
- add targets/vdso.mk;
- targets/asm.mk: add target-asm-std-y target;
- targets/asm.mk: remove .S.o target, use .s.o instead;
- targets/asm.mk: add target-as-y and modify aarch64/asm;
- targets/asm.mk: rename .as.o to .s.o;
- targets: split exe.mk to asm.mk, c.mk, cpp.mk;
- add glib.mk, opencl.mk, mpich.mk, jemalloc.mk, libseccomp.mk, libpmem.mk;
- targets/exe.mk: Automatically add target to the .o dependency;
- rename flags.mk to mkflags.mk and export `_MKFLAGS_MK`;
- add cflags.mk;


## [v2.3.17] 2026-03-06

#### Breaking Changes
- log.mk: `log_obj()` remove 2nd argument;
#### Added
- runprog.sh: add `./` prefix if need;
- cuda/samples: add assert.cu;
- os.mk: add `__os_major__`, `__os_minor__`, `__fedora__`, `__ubuntu__`;
- macro: split `__stringify.h` from `__stringify.c`;
- macro: add os.c for testing template/os.mk;
- uefi: add version.sh;
- glibc/math: test `__Float32x4_t`, `__Float64x2_t`, `__SVFloat32_t`, `__SVFloat64_t`, `__SVBool_t` on aarch64;
- bpf: test `BPF_MAP_TYPE_PROG_ARRAY`;
- cpp/std: add cout subdir;
- cpp: add std subdir;
- binutils: add version.sh and apply to binutils.mk;
- distro: add kylinsec/ subdir;
- glibc/ctype: test isspace;
- benchmark: added;
- make: add eval.mk;
- template: add unicode.mk;
- luca,cuda: support compile simple cmake;
- template: shell.mk: support OUTPUT;
- nvidia: add nvidia-smi subdir;
- lsof: first commit;
- psmisc: add fuser subdir;
- psmisc: first commit;
- gdb: add version.sh;
- gdb/samples: test detach-on-fork and follow-fork-mode;
- cpu: add cpuname.sh;
- sched/reparent: add parent-crash.c;
- sched: add reparent subdir;
- strace: add version.sh;
- prctl(2): test `PR_SET_PDEATHSIG`;
- procps-ng: add version.sh;
- procfs: add procps-ng subdir;
- cuda/{adapter,intrinsics}: support and test fp4;
- cuda/adapter: add empty `Openacc/cupti_openacc.h` and `Openmp/cupti_openmp.h`;
- cuda/{adapter,intrinsics}: support and test all cuComplex.h;
- macro: add splice.c;
- kickstart: add minimal.ks, efi.ks, bios.ks;
- anaconda: add kickstart subdir;
- anaconda: add product.img/ from ostools;
- distro: add anaconda subdir;
- scap: add openscap,oscap subdir;
- python: add blivet subdir;
- rust: add version.sh;
- template: add rust.mk;
- device-tree: add abbrev.md;
#### Changed
- move shell/`find_elf.sh` to scripts/findelf.sh;
- rename COMPILE.md to QUICKSTART.md;
- move coredump into gnu/gdb/;
- move binfmt, criu, livepatch, `static_key` into tools;
#### Deprecated
#### Removed
- log.mk: remove `log_start()` and `log_end()`;
- log.mk: remove `log_exe()` and use `log_tgt()`;
#### Fixed
#### Security
#### Docs
#### Tools
- cmake: add Modules/CDataType/`__float128.cmake`;
- LinuxDistro.cmake: add `__os_major__` and `__os_minor__` to cflags;
- cmake/Modules: add LinuxDistro.cmake;
- cmake: add Modules subdir;
- cmake: add cmake/samples/execute subdir;
- cmake: add policy/CMP0146.sh;
- redis: add version.sh;
- add redis subdir;
#### Template
- add prog.mk;
- gcc.mk: remove `GCC_FULLVERSION` and `GCC_VERSION` is fullversion;
- add make.mk, cmake.mk;
- dir.mk: rename `remove_topdir()` to `strip_topdir_prefix()`;
- unicode: add mahjong.mk;
- add version.mk with function `version3_code1688()`, `version3_code1688_cmp()`, `version2_code100010()`, `version2_code100010_cmp()`;


## [v2.3.16] 2026-02-20

#### Breaking Changes
#### Added
- scripts: add history.sh from ostools;
- dnf: add repodiff.py,`gen_rootfs_img.sh` from ostools;
- rpm: add rpmcpy.sh from ostools;
- desktop: first commit;
- template: add gnome.mk;
- cuda/adapter: add nvml.h;
- cuda/adapter: add from `cuda_compat.h` and `cuda_adapter.h`;
- ostree: first commit;
- shell: add env-passing directory;
#### Changed
- kernel: rename kinstall.sh to compile.sh;
- main.mk: multi-suffix prog support 10 and introduce multi-suffix-n;
#### Deprecated
#### Removed
- Remove `cuda_adapter.h`;
- Remove `cuda_compat.h`;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.15] 2026-02-09

#### Breaking Changes
#### Added
- distro: add dnf/rpm directory;
- tigervnc: add server.sh from ostools;
- libguestfs: add guestmount/qcow2.sh, guestfish directory;
- raid: add boardcom/storcli/storcli.sh
- rootfs: add README.md;
- virt-install: add cdrom.sh and links;
- virt-manager: add virt-clone directory;
- tools: add libosinfo directory;
- gnu: add findutils directory;
- template: add compiler/{types,std,m32,check}.mk;
- targets/shell.mk: support `.sh.[1-9]` for test one shell for 10 times;
- cu-bridge: add metax2lingspeed.sh;
- distro: add README.md.check.sh;
- scripts: add kversion.sh, code-count.sh;
- template: add flags.mk;
- template: add nvidia/device.mk;
- podman: add privileged/reboot.sh;
- tools: add cri/crictl.sh
- tools: add containerd/containerd.sh;
- template: add rdma.mk;
- rdma: add kconfig;
- cuda: add cu-bridge and adapt to template/nvidia/cuda.mk;
- cuda/adapter: add cublas.h, cufft.h, cusparse.h, curand.h, cupti.h, cufile.h, nccl.h, cusolver.h, cudnn.h, nvrtc.h, `cuda_fp6.h`, `cuda_fp8.h`, `cuda_bf16.h`, `cuda_runtime.h`, cuda.h, `cuda_runtime_api.h`, `driver_types.h`;
- template/nvidia: add nccl.mk;
- luca: add cu-bridge-envs.sh;
- ai: add models/stella;
- qemu: add compile.sh, gdb.sh from ostools;
- ai: paddle: first commit;
- transformers: First commit;
- cmake: add version.sh, samples directory;
- template: add clang.mk, pytorch.mk, runprog.mk;
- pytorch: add compile script;
#### Changed
- template: Move bits/compiler-feature.mk to compiler/feature.mk;
- Move template/targets/libso.sh to scripts/libso-multiver.sh;
- Move vfs into fs directory;
- Move alternative directory into insn directory;
- Move aio directory into glibc;
- scripts/install-deps.sh: default install nothing;
- template: add nvidia,amd,metax,cestc directory;
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.14] 2026-01-26

#### Breaking Changes
- template: only include .mk once;
#### Added
- tput: add allcolor.sh test;
- template: add signum-{arch,generic}.mk;
- cgroup.mk: add `CGROUP_V1/CGROUP_V2`;
- template: add cgroup.mk;
- libcgroup.mk: add `HAVE_LIBCGROUP` and libcgroup-{cflags,ldflags};
- cgroup/v1: add cpu/chrt.sh to test chrt return EPERM;
- tools: add podman directory;
- pytorch: add build/Dockerfile.{fedora,debian};
- cuda: add vpu directory;
- cuda: add mempool.cu;
- cuda: add `cuda_kernel_misc.h`;
- gnome: add version.sh;
- tools: add conda directory;
- vllm: add build/ubuntu.sh;
- kmod: add dkms directory;
- uefi: add secureboot directory;
- sgx: add enclave(飞地) directory;
- openssl: add version.sh;
- template: add intel/linux-sgx.mk;
- security: add security/sgx directory;
- template: add bits/cpu-cache.mk;
- add `__USE_TEST_LINUX_MAKE__` to make definition;
- virt: add virttype.sh;
- add scripts/clang-format.sh from git/hooks/pre-commit;
- Add empty .clang-tidy;
- sglang: add README.md;
- pytest: add README.md;
- nvidia: add gpuname.sh;
- template: add fs/tracefs.mk;
- lingspeed: add gpuname.sh;
- glibc: add assert subdir;
- python: add cupy subdir;
#### Changed
- Rename distributions to distro;
- Move binutils into gnu directory;
- Move gdb into gnu directory;
#### Deprecated
#### Removed
- remove luca/luca-container.sh;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.13] 2026-01-11

#### Breaking Changes
- Obey the linux [.clang-format](https://raw.githubusercontent.com/torvalds/linux/master/.clang-format) rules;
#### Added
- template: add file.mk;
- template: add map.mk;
- add history.sh;
- add kconfig.sh;
- cuda/samples: add rtc.cu;
- luca: add cmake subdir;
- bpftool: add version.sh;
- distributions: add version.sh;
- llvm: add version.sh;
- template/bpf: add libxdp.mk;
- template/bpf: add xdp.mk;
- add .clang-format from https://raw.githubusercontent.com/torvalds/linux/master/.clang-format
- tools: add code-formatter from ostools;
- template: add gcc.mk;
- cuda/samples: add graph.cu;
- gcc: add version.sh;
- gnu: add gcc subdir;
- mm: add cim subdir;
- pahole: add version.sh;
- tools: add vim/version.sh;
- driver: add dri;
- abbrev: add GVM;
- qemu: add version.sh;
- qemu: add support-machine.sh;
- template: add lingspeed.mk;
- bpftrace: add bpftrace.vim;
- template: add targets/helpers.mk;
- template: add Makefile;
- compiler/builtin: add `__builtin_unreachable`;
- cupti: add version.cu;
- nvidia: add driver subdir;
- cupti: add range.cu;
- cupti: add sampling.cu;
- cupti: add activity.cu;
- cuda: add pti subdir;
- python: add pip subdir;
- shell/commands: add arp and ethtool subdir;
- template: add bits/compiler-feature.mk;
- template: add bits/cpu-feature.mk;
- memcpy-stress.c: add `__memcpy_aarch64_simd()`;
#### Changed
- template: move hpcc.mk,cuda.mk,lingspeed.mk,rocm.mk,luca.mk into gpu/;
- copyright 2026;
- template: rename values.mk to defined.mk;
- Move smp into cpu directory;
#### Deprecated
#### Removed
- remove all symlinks `cuda_compat.h`, `cuda_adapter.h`;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.12] 2025-12-17

#### Breaking Changes
- luca: Phase II project tested;
#### Added
- infiniband: add info.sh;
- nvidia: add gpuinfo.sh;
- pciutils: add version.sh;
- pcie: add libpcie.sh;
- git: add version.sh;
- add ai/vllm/nvidia-spark-docker.sh;
- numa: add memory.c from ostools;
- targets/shell.mk: support `SHELL_ENVS_`;
- Support target-bt-y;
- distributions: add kali;
- sysfs: add mounts.sh;
- fs: add sysfs to subdir;
- python/matplotlib: add 3d-demos.py;
- proc: add diskstats.sh;
- nvme: add nvme2pcie.sh;
- dma: add dmaengine directory;
- numactl: add version.sh;
- scripts: add update-copyright;
- gdsio: add `gdsio_awk.sh`;
- python/matplotlib: add 3d subdir;
- template: add libatomic.mk;
- cufile: add gpsio.cu;
- procfs: add Makefiles for subdirs;
- nccl: add `nccl_helpers.h`;
- cuda/file: compile for LUCA and HPCC;
- cuda/file: add hello.cpp test;
- nvidia: introduce GPUDirect Storage;
- nccl: add communicator.cu test;
- git/hooks/prepare-commit-msg: add bpftrace version if need;
- driver: add swiotlb;
- fakeCUDA: add libnccl.so.2, liblccl.so;
- fakeCUDA: add libcusolver.so.12, libhcsolver.so, liblcsolver.so, libhipsolver.so.0;
- fakeCUDA: add librccl.so.1;
- fakeCUDA: support LUCA phase II;
- ai: add os subdir;
#### Changed
- Move io-sched into storage;
- Move kprobes into trace directory;
- Move {ftrace,fentry} into trace directory;
- Move uprobes into trace directory;
- move tracepoint into trace directory;
- numa: move samples/ to numactl directory;
- Move vhost into virt directory;
- Move virtio into virt directory;
- compiler/atomic: remove prefix `__atomic_` of source code files;
- template/targets: rename nvidia.mk to cuda.mk;
- template/targets: rename amd.mk to hip.mk;
- template/targets: rename cestc.mk to luca.mk;
- template/targets: rename metax.mk to hpcc.mk;
#### Deprecated
#### Removed
- Remove ./template/template.drawio;
- Remove `fs/configfs/samples/configfs_sample.c`;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.11] 2025-12-01

#### Breaking Changes
#### Added
- rocm.mk: add `gen_hipcc_macro_hdr()`;
- cuda/dnn: support LUCA;
- cuda/dnn: support HPCC;
- cuda: add dnn subdir;
- os.mk: add `OS_ID` and `OS_VERSION_ID`;
- template: add values.mk;
- amd/rocm.mk: add `HAVE_HIPSOLVER`;
- cuda.mk: add `HAVE_CUDNN`;
- cuda: introduce solver;
- git/hooks/prepare-commit-msg: get ROCm, LUCA, HPCC version;
- cuda/samples: apply template/helpers.mk;
- template/helpers.mk: add `LUCA_HELPERS`, `HPCC_HELPERS`, `HIP_HELPERS`;
- luca: add `libluca_helper.so`;
- hpcc: add `libhpcc_helper.so`;
- amd/rocm: add `libhip_helper.so`;
- cuda: add fft subdir;
- makeself: introduce and test;
- template: add bpf/scx.mk;
- template: add python.mk;
- python: add version.sh;
- top Makefile: add `CHECK_ERROR`;
- template: add shell.mk, string.mk;
- add arch/aarch64/abbrev.md;
- cpp: test `unordered_map.cpp`;
- template/bpf: symlink kfunc.mk to helpers.mk;
- libbpf: test `bpf_cgroup_acquire()` kfunc must pass a good ptr;
- bpf/insn/samples: add `cgroup_acquire.c`, `get_current_cgroup_id.c`, `arena_alloc_pages.c`, `arena_reserve_pages.c`;
- bpf/insn/samples: check for helper supported or not.
- template/bpf: add helper.mk;
- sched: add ext.c test;
- sched-ext: add hello.c sample;
- sched: add deadline.c, rr.c, fifo.c;
#### Changed
- cuda: Split sparse from samples;
- cuda: Split rand from samples;
- cuda: Split blas from samples;
- `pthread_helpers`: rename `sys_affinity_bind` to `thread_affinity_bind_cpu`;
#### Deprecated
#### Removed
- os.mk: Remove OS var;
- remove algorithm/crc32/modules/, it's not my code;
- `sched_helpers`: remove `struct __sched_attr`;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.10] 2025-11-18

#### Breaking Changes
- luca support .cu suffix.
- metax hpcc support .cu suffix.
- amd rocm hip support .cu suffix.
- profile.d: add `make_tl.sh` to alias system make command;
- template: include pure header for main.mk, etc.;
#### Added
- sched-ext: add ai-scheduler/ and samples/;
- bpf/{insn,kfunc}/samples: test `bpf_get_func_ip()`, `bpf_loop()`;
- bpf/{insn,kfunc}/samples: test `bpf_cgrp_storage_get()`;
- bpf/insn/samples: add `bpf_task_from_pid()` test;
- bpf/insn/samples: add `bpf_cgroup_from_id()` test;
- libbpf: add cgroup.bpf.h to test `bpf_cgroup_from_id()`;
- bpf/btf: add `libbtf_helpers.{a,so}`;
- bpf/kfunc: add `bpf_strncmp()`/`bpf_trace_printk()` test;
- syscall: add empty fadvise(2) to test;
- fs: add f2fs, lustre;
- bpf/kfunc: add samples;
- main.mk: add target-btf-y target;
- bpf: add `libbpf_helpers.so`;
- bpf/insn: add `libbpf_insn_samples.so`;
- bcc: add version.sh;
- cuda: add version.mk and used in git/hooks/prepare-commit-msg;
- template: add bcc.mk;
- git/hooks: add prepare-commit-msg, get-commit-file-list;
- bpf: add insn subdir;
- template: add bpftrace.mk;
- syscall: test `move_pages(2)`;
- targets/nvidia.mk: support static/dynamic library and add `libcuda_helper.so`, `libcuda_helper.a`;
- insn/examples: add syscall.c from libbpf-bootstrap;
- libbpf: `stack_helpers`: add `init_stackmap()` and apply to tracepoint test;
- libbpf: add `stack_helpers`.{c,h,bpf.h}
- blazesym: add capi to subdir;
- bpf: add blazesym to subdir;
- luca: add luca-envs.sh;
- syscall: add samples/execve/;
- mlx5: test macro `MLX5_GET()`;
- virt: add virt-manager/virt-install/uefi.sh;
- cloud-native: add Containerfile/;
- luca: add luca-container.sh;
- compiler: test attribute visibility;
- kallsyms: add `libksym_helpers.{so,a}` and apply to libbpf;
- mmap: add `libmmap_helpers.a`;
- sched: add `libsched_helpers.a`;
- pthread: add `libpthread_helpers.a`;
- helpers.mk and oom support STATIC;
- oom: Makefile: add `liboom_helpers.a`;
- libs: add str.h, constants.h;
- helpers: add libtest-linux-c.so;
- cuda/samples: add memory.cu, mallocHost.cu;
- SR-IOV: add abbrev.md;
- glibc: test `__GLIBC_USE()`;
- shell: add some commands from ostools;
#### Changed
- Move `sched_ext` to bpf/;
- bpf/insn/samples: add `bpf_samples_get_insns_from_string()`;
- log.mk: rename log functions name;
- bpf: add `insn/samples/trace_printk.c` from kprobe.c;
- Move bpf/{bpf.mk,logo.mk} to template/bpf/;
- Move libvirt directory into virt/;
- Split NCCL from cuda/samples/;
- Rename `socket_helpers.a` to `libsocket_helpers.a`;
- Move str2size() from `oom_helpers.c` to libs/str.c;
- libs: Rename macro `TEST` to `TEST_MAIN`;
- pthread: use fhexdump() instead of memshow();
- Move hexdump() from fakeCUDA to libs/memshow.c;
- Move vfio into virt/;
- make: Support NOSUBDIR definition;
#### Deprecated
#### Removed
- Remove target kconfig-display;
- libs/memshow.h: remove memshow() api;
- Remove symlinks of hpc/{amd/rocm,metax}/{samples,intrinsics};
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.9] 2025-11-05

#### Breaking Changes
- mk: Rename all `sub-dir` to `subdir-y`;
- mk: Rename all `targets` to `target-y`;
- cuda/samples: Rename code to remove cuda,hip,hc prefix;
#### Added
- ioctl: test BLKGETSIZE, BLKZEROOUT, BLKSSZGET;
- rtos/rtlinux: first commit;
- pushsection: add `btf_ids.c`;
- compiler: add gnu/pushsection/;
- template: add user.mk and apply to libbpf/Makefile;
- libbpf: add task.bpf.h;
- module: add abbrev.md;
- compiler/runtime: add FAQ.md;
- compiler: add info.sh;
- compiler: add runtime/;
- template/targets: add make.sh
- stdc: test c11, c++03, c++11, c++14, c++17, c++20, c++23;
- iso: add ISO/IEC 9899 and ISO/IEC 14882 and symlinks;
- network: add README.OSI.md;
- bpf: add logo.mk;
- bpftrace: add `is_kprobe.bt` test;
- syscall/samples: add write subdirectory;
- cuda/intrinsics: add int.cu, simd.cu;
- c: add `_Float128.c` test;
- syscall: add syscalls.sh;
- bcc: add xdp/bufaddr.py;
- make: add foreach.mk test;
- `libproc_helpers.so`: add `proc_helpers.map`;
- helpers.ko: add `libtrace_helpers.so`;
- helpers.ko: add `liboom_helpers.so`;
- helpers.ko: add `libmmap_helpers.so`;
- luca: add SMI LingSpeed X710-M;
- helpers.mk: add `libsched_helpers.so`;
- helpers.mk: add `libpthread_helpers.so`;
- helpers.mk: add `libsocket_helpers.so`;
- template: add helpers.mk;
- procfs: add `libproc_helpers.{a,so}`;
- distributions: add NixOS;
- luca: align all cuda/intrinsics;
- luca: align all cuda/samples;
- hpc: introduce luca;
- compiler: test `__float128`, `__float80/_Float64x`;
- procfs: add sys/kernel/random/uuid.sh;
- c: add overflow.c;
- cuda/intrinsics: add fp128.cu, double.cu, fp8.cu, fp6.cu, types.h;
- bpftrace/samples: add auxv.bt;
- cuda/intrinsics: add test bfloat16.cu;
- ubuntu: add sources.list.d/ubuntu25.04.sources;
- make: add MAKECMDGOALS.mk, filter-out.mk;
- rootfs: add multistrap.sh to build rootfs for ubuntu;
#### Changed
- helpers.mk: Pretty call;
- compiler.mk: Set all definitions to 'y';
- cuda/samples: Rename cudaGetDeviceProperties.cu to properties.cu;
- Move rootfs/qemu.sh to qemu/qemu-vm.sh;
#### Deprecated
#### Removed
- bpftrace/samples: remove macro.bt;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.8] 2025-10-10

#### Breaking Changes
#### Added
- amd/rocm: introduce RCCL;
- nvidia: introduce NCCL;
- rccl: try test ncclGetVersion.hip;
- nccl: try test ncclGetVersion.cu;
- trace: add kconfig;
- cuda: add `cuda_compat.h`;
- hpc/nvidia/cuda/intrinsics/ support HPCC, HIP;
- Add hpc/nvidia/cuda/intrinsics/;
- Makefile: add config target to no interaction configuration;
- nvidia: add ptx/;
- amd: add amdgcn/;
- c: add `__bf16.c`;
- clang: plugins: add pid.cpp;
- fakeCUDA/frontend: add attribute-device.cpp, attribute-global.cpp;
- add scripts/dialog/config.sh;
- sw: add README.md;
- fakeCUDA: add fakeCUDA/frontend;
- compiler: add plugins;
- Add zluda;
- Add ieee/;
- Add init/kernel/cmdline.md;
#### Changed
- hpc: compile cuda/samples for ROCm HIP directly, not use symlink;
- oom: add adaptive-oom-score sub-dir;
- kernel.mk: Rename kernel version compare functions.
- cuda/samples: all apply `cuda_compat.h`;
- fakeCUDA: Move compat.hpp to cuda/`cuda_compat.h`;
- Move kernel.mk into template/;
- menuconfig: rename scripts/dialog/main.sh to scripts/config/dialog.sh;
- hpc: Rename `HAVE_HCCL` to `HAVE_HPCC`;
- targets: don't use `LD_LIBRARY_PATH` CC PFX;
- kconfig.mk: Move it into template/;
#### Deprecated
#### Removed
- Remove Dockerfile of test-linux and docker target of Makefile;
- hpc: remove HAVE_HCCL;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.7] 2025-09-22

#### Breaking Changes
#### Added
- fakeCUDA: add libhipblas.map, libhipblaslt.map;
- template: add sudo.mk;
- bpf: test map-in-map;
- fakeCUDA: hip: add libhipsparse.so.1 librocsparse.so.1;
- fakeCUDA: hip: add libhipfft.so.0 and librocfft.so.0;
- fakeCUDA: add libcublas.so.12 and cublasGetStatusString();
- libbpf: add string_helpers.bpf.h;
- fakeCUDA: support ROCm HIP;
- fakeCUDA: add libamdhip64.map;
- targets: add amd.mk;
- amd: add ROCm samples;
- fakeCUDA: add device-mars-x203.h;
- targets/nvidia.mk: add .nv_fatbin and .nvFatBinSegment targets;
- fakeCUDA: add fatbin.hpp, fatbin.cpp, fatbin-hip.hpp;
- fakeCUDA: add runtime.hpp;
- fakeCUDA: add utils.cpp;
#### Changed
- fakeCUDA: only extern "C" in header;
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.6] 2025-09-18

#### Breaking Changes
- Rename synchronization/ to sync/;
- Rename instructions/ to insn/;
- template: add targets directory and move all target mk into it;
- Makefile: Rename target installdeps to deps;
#### Added
- fakeCUDA: add hccl.cpp;
- fakeCUDA: add libhcblas.map,libhcblasLt.map,libhccl.map,libhcfft.map,libhcrand.map,libhcruntime.map,libhcsparse.map;
- fakeCUDA: add libhccompiler.map for hpcc;
- targets/libso.mk: support C++;
- hpc: add ROCm;
- metax: add hpcc.mk from template/targets/metax.mk;
- cuda: add cuda.mk;
- fakeCUDA: add libcudart.map, libcusparse.map, libcufft.map, libcublas.map, libcublasLt.map, libcuda.map, libcurand.map;
- linker: add libhello.map and test --version-script;
- cuda: add fakeCUDA;
- tmux: add tmux.md;
- tools: add trans/trans.sh;
- xmllint: Add from ostools;
- python: add crypt/password.py;
- storage: add disk_helpers.sh;
- cloud-native: add kubernetes;
- scripts/git: add config.sh from ostools;
- qcow2: add qcow2-extend.sh;
- kata-containers: add kylin from ostools;
- kata-containers: add kata-agent-kmod.sh from ostools;
- tools: add fstabd from ostools;
- tools: add samba directory;
- shell: add mpstat;
- initramfs: add README.md;
- shell: add genisoimage from ostools;
- tools: add heatmap/ from ostools;
- network: add http directory;
- network: add dhcp directory;
- network: add bond config example;
- network: Add snmp directory and speed from ostools;
- qcow2: add guestmount.sh from ostools;
- openssh: add scripts from ostools;
- shell/commands: add sar, nmcli directory;
- Add tcp-sysrq-trigger/ from ostools;
- dir.mk: add CURDIR;
- opencv: Introduce;
- linker: add LD_SHOW_AUXV.sh;
- hpc: add gpu/abbrev.md;
- kunlunxin: add info.sh;
- hpc/kunlunxin: Introduce;
#### Changed
- fakeCUDA: Swap to C++, use g++ compile it;
- fakeCUDA: adaptive to hpcc 3.0.0;
- ftrace: Move mcount-nop.c to ftrace/samples/;
- ftrace: Move ftrace/demos to ftrace/samples;
- targets/nvidia.mk: split some code to cuda.mk;
- cuda_adapter.h: Rename macros __pfx and __PFX to __cu,__CU;
- linker: Rename linker-script to script;
- Move SR-IOV into virt/;
- systemtap: Move to tools/;
- kconfig: split CONFIG to seperate files;
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.5] 2025-09-05

#### Breaking Changes
#### Added
- metax: add hcTracer.sh;
- cuda_helpers: add cufft_version(), cusparse_version() API;
- python: add scipy/fft.py;
- hpc: add fft.cu, sparse.cu demo;
- svr: add svr directory;
- Add debug/kconfig;
- Add virt directory;
- kgdb: add kconfig;
- bpftrace: add macro.bt test;
- target-metax.mk: support .devbin and .fatbin target;
- target-nvidia.mk: support .cubin and .fatbin target;
- hpc: add amd/README.md;
- cuda_helpers: add gpu_compute_cap_str();
- template: add os.mk;
- kinstall: Install init/kernel/install.sh to /usr/bin/kinstall;
- cuda: add cudaMallocManaged.cu, module.cu;
- oom: add `oom_minimal.c`;
#### Changed
- cuda: Rename cuda2hccl.h to cuda_adapter.h;
- Update top README.md;
#### Deprecated
#### Removed
- nvidia: Remove README.benchmark.md;
- bpftrace: remove runqlat.bt;
- pthread/samples: Remove `sys_affinity_bind.c`, `create_thread.h`;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.4] 2025-09-01

#### Breaking Changes
#### Added
- hpc: blas: add blas-md5.sh, matrix-md5.sh;
- python/numpy: add array test;
- keras: Train MNIST with keras;
- python: add numpy;
- pthread: move `pthread_helpers` to top pthread directory;
- ai: Introduce tensorflow, mnist, keras;
- glibc/string: test strspn.c and strcspn.c;
#### Changed
- main.mk: add PIE cflags/ldflags from pie.mk;
- template: Rename target-cuda.mk to target-nvidia.mk;
- template: Rename topdir.mk to dir.mk;
- pthread/samples: Remove `pthread_` prefix of source code;
#### Deprecated
#### Removed
- pie.mk: Remove cflags/ldflags;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.3] 2025-08-22

#### Breaking Changes
#### Added
- pytorch: Added;
- libbpf: add symlink `ksym_helpers` and apply to stack;
- aslr: add info.sh;
#### Changed
- Makefile: rename target config to gitconfig;
- template: mk: Define DEBUG=${DEBUG}
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.2] 2025-08-19

#### Breaking Changes
#### Added
- cuda: add cooperative.cu;
- ksym: add kallsyms/ksym_helpers.c;
- security: add openssh;
- bpf: add wordcloud from ostools;
- metax/samples: add __GNUC__ and __STDC__ test;
- HPC: add README.GPU.md;
- coredump: add info.sh;
- sched_ext: add kconfig;
- metax: add smi.sh;
- template: add arch.sh, cpu.sh, topdir.mk, git.mk, verbose.mk;
- debian: add upgrade.sh;
- fedora: add upgrade.sh;
- ubuntu: add upgrade.sh;
#### Changed
#### Deprecated
#### Removed
- remove tlbuild.mk;
- remove tlconfig;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.1] 2025-08-12

#### Breaking Changes
#### Added
- ipc: introduce iovec_helpers.c;
- ipc/socket/iovec: remove send_fd() and recv_fd() from socketpair.c;
- metax: add more htvs benchmark results;
- c: add float.c;
- instructions: add breakpoint.h;
- interrupt: add cli.c;
- mm: add scripts/`handle_mm_fault.bt`;
- template: add log.mk;
- Add INSTALL.md;
- kmod: add kcompile.mk;
- bpf: add kconfig;
- btf: add kconfig;
- btf: parse kernel structure;
- bpf: add pure userspace code tcpdump.c;
- kprobe: add README.md;
- scripts: add termplot.sh;
#### Changed
- Rename all abbreviation.md to abbrev.md;
- make,script: Remove sudo from scripts;
#### Deprecated
#### Removed
- bpftool: remove vmlinux.h.mk;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.3.0] 2025-08-06

#### Breaking Changes
#### Added
- hpc: add README.benchmark.md;
- oom.c: support memory cgroup limit, and add global env;
- libcgroup: add libcgroup.mk;
- procfs: add sysrq-trigger tool;
- `proc_helpers`: Rename `proc_for_each_mnt_point()` to `proc_for_each_mount()`;
- cgroup: add `cgroup_helpers`;
- gtk: add deepseek.c;
- module: add license direcory;
- cuda: nvcc: display __GNUC__ and __STDC__;
- hpc: blas: fp32+fp64 at the same time, and remove symlink blas-double;
- metax: Symlink `hpcc_helpers` to `cuda_helpers`;
- cuda: add cudaEvent.cu;
- metax: add symlink hcEvent.hpcc;
- hpc: `gpu_name()` add `dev_id` param;
#### Changed
- hpc: Rename matrix-mul to matrix;
#### Deprecated
#### Removed
- oom: remove symlink popen.c;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.2.19] 2025-07-29

#### Breaking Changes
- mk: All targets use small case words, this is a big change;
#### Added
- ascend: add abbreviation.md;
- metax: add hcGetDeviceProperties.hpcc, cuda2hccl.h, hcDeviceGetAttribute.hpcc, hcDeviceGetP2PAttribute.hpcc, blas.hpcc, symlink dim3.hpcc, matrix-mul-int8.hpcc, matrix-mul-fp16.hpcc, rand.hpcc;
- cuda: add dim3.cu, symlink cudaDeviceGetP2PAttribute.cu, matrix-mul.sh, matrix-mul-double.cu, matrix-mul-int8.cu, blas.cu;
- nvidia: add README.Nsight.md from ostools, add rand.cu;
#### Changed
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.2.18] 2025-07-20

#### Breaking Changes
#### Added
- c: add approaching.c;
- make: add filter.mk;
- wayland: add info.sh;
- X11/Xorg: Introduce;
- metax: add ht-envs.sh to set ENVs of hpcc, add abbreviation.md, parallel.hpcc, hcclGetVersion.hpcc, `hpcc_helpers.hpcc`, hcMalloc.hpcc, matrix-mul.hpcc;
- hpc: add metax/ directory;
- cuda: add driver-version.c from ostools, add parallel.cu, cudaMalloc.cu, `cuda_helpers.cu`, metax symlink matrix-mul.cu;
- compiler: Introduce OpenACC directory;
- ai: Introduce AI directory;
- git: add push-remote-all.sh, rm-permanent.sh from ostools;
- dnf: add cuda rhel9 yum repo;
#### Changed
- bpf: Move `libbpf/btf_helpers.c` to `btf/`;
#### Deprecated
#### Removed
#### Fixed
- OUTPUT must end with '/';
#### Security
#### Docs
#### Tools


## [v2.2.17] 2025-07-12

#### Breaking Changes
#### Added
- compiler: add jit/libgccjit/;
- syscall/samples: add `bpf/bpf_helpers.c`, bpf.bt;
- bpf: add history.md, c/foo.bpf.c, kfunc/modules/`bpf_task_cwd_from_pid.c`, README.ISA.md, tcpdump.bpf.c;
- qemu: add replay directory, symlink record.
#### Changed
- `socket_helpers`: Rename `open_raw_sock` to `socket_raw`;
#### Deprecated
#### Removed
- Remove `ipc/socket/raw/raw_helpers.c`, use `socket_helpers.c` instead;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.2.16] 2025-07-04

#### Breaking Changes
- Introduce scripts/dialog/main.sh;
#### Added
- glibc: test fread.c,sprintf.c;
- oom: introduce adaptive-oom-score tools, and test it;
- gdb/samples: add mmap-file.gdb to test mmap syscall, add signal.gdb, fcntl.gdb, mman.gdb;
#### Changed
- gdb/samples: use -x instead of `<` to pass gdb script;
#### Deprecated
#### Removed
- Remove libs/libs.mk;
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.2.15] 2025-07-01

#### Breaking Changes
- Remove **user** and **kernel** target in main Makefile, use build,test,clean instead;
#### Added
- licenses: add BSD/BSD-2-Clause.txt;
- python: add import/log.py to test import from python source code;
#### Changed
- helpers: change license to (LGPL-2.1 OR BSD-2-Clause).
#### Deprecated
#### Removed
- Remove selftests directory.
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.2.14] 2025-06-30

#### Breaking Changes
- main.mk: all Makefile use main.mk;
- main.mk: cflags: default `-Werror -Wall -D_GNU_SOURCE -Wstrict-prototypes`.
#### Added
- distributions: add asterinas;
- make: test gnu/make/addsuffix.mk;
- foption: test -fsanitize=address for g++, test -fsanitize={leak,thread}, add libtsan.bt;
- go: Add C/malloc.go,mmap.go.
- pcie: add configuration-space and pciutils directory.
- make.list: add driver, python directory.
- cgroup/v1: add some controller.
- template: Add target/shell.mk, target/golang.mk, target/java.mk, target/libso.sh, target/python.mk, target/rust.mk, target/llvm.mk, target/cuda.mk, target/make.mk, target/bpf.mk;
#### Changed
- macro: support cross-compile.
- syscall: Use main.mk.
#### Deprecated
#### Removed
- Remove `bpf/tools/bpf_dbg.c`;
- Remove `bpf/socket/packet-filtering-raw-sockets/*`;
- Remove `bpf/samples/bpf_fs/`;
- Remove `arch/x86_64/asm/minilibc`;
- Remove `tracepoint/trace_events/samples/trace-events-sample.c`.
- Remove numa/numa.mk.
- Remove fs/procfs/procfs-lib-target.mk.
- Remove tlconfig.
- Remove scripts/makefile-modify.sh.
- Remove rust/rust.mk.
- Remove `fprobe/samples/fprobe_example.c`.
- Remove go/go.mk.
- Remove compiler/force-cflags.mk, move FORCE to main.mk.
- Remove shell/shell-run.mk.
#### Fixed
#### Security
#### Docs
#### Tools

## [v2.2.13] 2025-06-19

#### Breaking Changes
- cxl: Support create vmem/pmem Qemu VM.
#### Added
- ntp: First commit.
- oom: add cgroup-oom.sh.
- rootfs/qemu.sh: support sata,nvme,virtio-blk,virtio-scsi.
- wayland: Add helloworld.c demo.
- python: add split.py,hexdump().
- libvirt: Add pci xml demos.
- qemu/libvirt: Test cxl persistent,volatile memory.
- kmod: Add libkmod test directory.
- systemd: Add udev.
- network: Add mctp directory.
- cxl: Add kconfig, abbreviation.md, history.md, libcxl, qemu/cxl/, CEDT/CHBS/CFMWS, cxl.sh.
- mm: Add README.dimm.md.
- blazesym: Introduce and add capi/compile.
- libbpf: Add test `ring_buffer`,`perf_buffer` symlink.
- libbpf: Test `bpf_loop()` helper.
#### Changed
- main.mk: Rename `TARGETS_PRE` to `TARGETS_PREP`.
#### Deprecated
#### Removed
- cxl: Temp remove driver directory.
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.2.12] 2025-06-06

#### Breaking Changes
- template: introduce main.mk, and all Makefile should use main.mk.
- pmem: Introduce (and libpmem).
- pxe: Introduce from ostools.
- libvirt: Introduce from ostools.
- top-Makefile: Apply sub-dir to user targets.
- bpf/libbpf: compile with -std=gnu89.
#### Added
- signal: Test `sigabbrev_np()`.
- libbpf: Add `skel_defs.h`.
- libbpf: Add `BPF__OPEN_AND_LOAD()` macro.
- libbpf: add `bpf_experimental.h` from linux upstream.
- libbpf: Test `bpf_get_task_exe_file()/bpf_path_d_path()` in lsm.
- libbpf: Test spin lock and add wrapper `libbpf_bpf_map_update_elem()`.
- template: Add target-liba.mk,target-libso.mk,target-exe.mk,main.mk,target-output.mk.
- bpf: test `bpf_task_cwd_from_pid()`.
- fs/modules: add getcwd.c get task cwd from pid.
- scripts/git: add bigfile.sh, statistic.sh, statistic.py from ostools.
- shell: add align.sh, alias.sh.
- cpp: Test `std::weak_ptr expired()`.
- tkill(2): add tkill.c demo.
- tgkill(2): add tgkill.c demo.
- flock(2): add `flock_helpers.c`.
- qemu: qcow2: Parse qcow2 file.
- libvirt: add memory directory.
- initrd: Add minimal image from ostools.
- install-deps.sh: add --srvs argument.
- elf/plt: add overwrite-plt.c.
- linker-script: Test multi scripts(.text+.data).
- nvdimm: Introduce, kconfig, ndctl/dax.md.
- network/9p: Introduce.
- virtio/9p: Introduce.
- virtio/fs: Introduce.
- distributions: add sources.list.d,yum.repos.d from ostools.
- add admin.sh,password.sh from ostools.
- coredump: add dump.sh.
- kata-containers: Add config-kata.toml, deploy.sh and create.sh.
- opcode: Add samples.
#### Changed
- libbpf: wrapper use `libbpf_` prefix instead of `tl_` prefix.
- Move libs/proc.c to `fs/procfs/proc_helpers.c`.
- Move libs/qemu.sh to qemu/libqemu.sh.
#### Deprecated
#### Removed
- libbpf: remove macro `STRICT_SEC_NAME`.
#### Fixed
#### Security
#### Docs
#### Tools
- Install firecracker.
- Add patchset.sh examples scripts.


## [v2.2.11] 2025-05-21

#### Breaking Changes
#### Added
- kata-containers: First commit.
- procfs: add mounts.sh.
- cpp: try test fmtlib.
- cgroup: Support sub-dir.
- add posix sub-directory.
- scripts: add ascii.mk.
- vsock: samples,kconfig and add link to qemu/virtio/vhost.
- scripts: Add kconfig_compare.sh to compare kernel config file.
- ipc/socket/syscall: add socket.bt
- netlink: Add samples/NETLINK_KOBJECT_UEVENT.c
- syscall/samples: Add close(2) test.
- errno: Add test EAFNOSUPPORT.c
- rootfs,initrd: add qemu.sh
- c: add C standard comment, and test c17,c98,c++98,gnu++98.
- libbpf: parse auxv in bpf prog.
#### Changed
#### Deprecated
#### Removed
#### Fixed
#### Security
#### Docs
#### Tools


## [v2.2.10] 2025-05-16

#### Breaking Changes
#### Added
- cpp: Add std::format test.
- macros: Test **-std=c++20** for `__cplusplus`.
- distributions: add abbreviation.md.
- Top Makefile add kconfig target to display all kconfig.
- network: add symlink qdisc to qdiscs.
- compiler: add libasan directory.
- storage: add info.sh
- algorithm/list/modules: Add os.h
- algorithm: Symlink hlist,llist to list, add symlink md5/openssl.
- compiler/attribute: Add `patchable_function_entry` and `hotpatch`.
- interrupt: Add `tracing_irq.sh` and msi directory.
- Add LTTng.
- time: add modules/{msleep.c,mdelay.c} test.
- rcu: Add info.sh, `{urcu,liburcu}`, modules/stall.c(symlink to sched/softlockup/modules), kconfig and scripts/`check_cpu_stall.bt`.
- synchronization: Add abbreviation.md
- shell: Add commands/dmesg directory.
- kernel.mk: add kuapi functions and macros `KUAPIVERSION`,`KUAPIPATCHLEVEL`,`KUAPISUBLEVEL`,`KUAPIVERSION_CODE`.
- libbpf: Test `bpf_rbtree_{add_impl,first,remove}` kfuncs helpers.
- lvm: Add create2.sh to test lv name length of df -hT.
- pahole: First commit (add Makefile, pahole.mk).
- libbpf: Test `BTF_KIND_DECL_TAG` (17).
- glibc/ucontext: Add setcontext.c
- pthread: samples: Rename `helpers.c` to `pthread_helpers.c`
- syscall: fork: Rename `helpers.c` to `fork_helpers.c`
- syscall: sched: Rename `helpers.c` to `sched_helpers.c`
- instructions/examples: Add compiler.h
- module: Add info.sh, kconfig and kmod/ directory.
- instructions: Add asm 'ret' test.
- gdb: Add info-address.gdb
- c: Add return.c, string.c, argv.c
- syscall/module: Add `init_module(2)` and `finit_module(2)` tests
- syscall/module: Add `mod_helpers.c` and test `create_module(2)` for linux v2.6
- module: Test linux/vermagic.h `VERMAGIC_STRING`
- Add openssl.mk
- Add distributions UOS
- OpenSSL add md5 samples
- Support Fedora Linux 42
- Add depends screenshot software shutter
- Add more aarch64 elf/rela tests
- Add compiler/force-cflags.mk
#### Changed
- Move smt/ into sched/.
- libbpf: Move `libbpf_print_fn()` to `trace_helpers.c`.
- lvm: create.sh: Test with loop device and add to sub-dir.
- Change AUTHORS text format.
- Add the prefix of the corresponding project to the `helpers.c` file name.
- Move helpers from `pthread_helpers.c` to `sched_helpers.c`
- Move helpers from `instructions` to `pthread_helpers.c`
#### Deprecated
#### Removed
- modules/Makefile: Remove include tlbuild.mk.
- Makefile: Remove white lines in front of Makefile.
#### Fixed
- elf/reloc: Fix typos
- Fix lots of `__attribute__` warnings
- argp.h: Remove VERBOSE from `struct argp_option`
#### Security
#### Docs
- Add COMPILE.md and modify README.md
#### Tools

## [v2.2.10-rc4] 2025-04-30
## [v2.2.10-rc3] 2025-04-28
## [v2.2.10-rc2] 2025-04-23
## [v2.2.10-rc1] 2025-04-17
