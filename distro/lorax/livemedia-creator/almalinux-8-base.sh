#!/bin/bash -e

KS_PATH=./almalinux-8-base.ks
ARCH=$(uname -m)
RELEASE_VER=8
TYPE=base
IMAGE_NAME=./almalinux-8-$ARCH-$RELEASE_VER-$TYPE.tar.xz

OUTPUT_DIR=./result_$ARCH

sudo livemedia-creator --no-virt --make-tar \
	--ks "${KS_PATH}" \
	--image-name="${IMAGE_NAME}" \
	--project "AlmaLinux OS ${RELEASE_VER}-${TYPE} Docker" \
	--releasever "${RELEASE_VER}" \
	--resultdir "${OUTPUT_DIR}" \
	--anaconda-arg "--nosave all"
