#!/bin/bash
set -e

declare -a mnt_args_drv

mnt_args_drv+=(
	-v /usr/local/Ascend/driver:/usr/local/Ascend/driver
	-v /usr/local/bin/:/usr/local/bin/
)

image=$orig_centos7

# Preferred huawei official image
sudo podman inspect $orig_centos7 && image=$orig_centos7

sudo podman run --rm -ti --privileged \
	--user root \
	-v $(./ostools env --get-root):/home/HwHiAiUser/ostools/ \
	${mnt_args_drv[@]} \
	$image bash

# In container running: source set-docker-env.sh
