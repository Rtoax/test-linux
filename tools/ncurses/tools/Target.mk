# This file be used in test-linux, unuseful in github.com/rtoax/plotcake
#
# Examples need to depends on plotcake, make sure re-run if plotcake
# re-compiled.
${OUTPUT}examples.sh.prog.log: plotcake
${OUTPUT}examples.exp.prog.log: plotcake
${OUTPUT}examples-tmux.sh.prog.log: plotcake
${OUTPUT}examples-tmux.sh.prog.log.1: plotcake
${OUTPUT}examples-tmux.sh.prog.log.2: plotcake
${OUTPUT}examples-tmux.sh.prog.log.3: plotcake
${OUTPUT}examples-tmux.sh.prog.log.11: plotcake
${OUTPUT}examples-tmux.sh.prog.log.12: plotcake
${OUTPUT}examples-tmux.sh.prog.log.13: plotcake
${OUTPUT}examples-tmux.sh.prog.log.14: plotcake
${OUTPUT}examples-tmux.sh.prog.log.20: plotcake

include make.mk

build/plotcake: CMakeLists.txt plotcake
	${Q}mkdir -p build
	${Q}cmake -B build .
	${Q}make -C build
	${Q}sudo make -C build install

.PHONY: id-handler-glibc
id-handler-glibc: id-handler.c id-handler.h
	${MAKE} -C ${TOPDIR}/glibc/search
