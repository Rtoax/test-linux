#!/bin/bash
set -e

sudo podman run --rm -ti \
	-v /home/rongtao/Git/tst-linux:/root/Git/tst-linux \
	--name rv64 \
	--hostname rv64 \
	--privileged \
	quay.io/almalinuxorg/almalinux:10-kitten-riscv64 bash
