#!/bin/bash
set -e

NAME=rv64

ALL=( $(sudo podman ps --all --format "{{.Names}}") )

if [[ " ${ALL[@]} " =~ " ${NAME} " ]]; then
	sudo podman exec -ti ${NAME} bash
else
	sudo podman run --rm -ti \
		--tty \
		-v /home/rongtao/Git:/root/Git \
		--name ${NAME} \
		--hostname rv64 \
		--privileged \
		quay.io/almalinuxorg/almalinux:10-kitten-riscv64 bash
fi
