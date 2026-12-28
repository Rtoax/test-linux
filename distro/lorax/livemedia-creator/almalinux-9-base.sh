#!/bin/bash
# ref: https://github.com/AlmaLinux/docker-images

sudo livemedia-creator \
	--no-virt \
	--make-tar \
	--ks almalinux-9-base.ks \
	--image-name=almalinux-docker.tar.xz \
	--project "AlmaLinux OS Docker" \
	--releasever 9 \
	--resultdir $PWD/rootfs.out/ \
	--anaconda-arg "--nosave all"
