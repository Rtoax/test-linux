#!/bin/bash
set -e

if  [[ -e /proc/driver/nvidia/version ]]; then
	cat /proc/driver/nvidia/version
fi

for drv in nvidia nvidia-drm nvidia-uvm nvidia_modeset
do
	version=$(modinfo ${drv} | grep ^version: | awk '{print $2}')
	echo "${drv} ${version}"
done
