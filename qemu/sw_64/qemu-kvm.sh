#!/bin/bash
# link: https://developer.wxiat.com/understand/ecologial/20
#
set -e

qemu_kvm_emulator=/usr/libexec/qemu-kvm

iso_6b=/home/rongtao/linux-build/Linux-sw_64-Minimal-202308241614.iso
iso_8a=/home/rongtao/Linux-sw_64-8A-1.3.0-Minimal-202405291835.iso
img_raw=/home/images/rt-linux-2.raw

[[ ${SW8A} ]] && img_iso=${iso_8a}
[[ ${SW6B} ]] && img_iso=${iso_6b}

[[ ${SW8A} ]] && machine=core4
[[ ${SW6B} ]] && machine=core3

if [[ -z ${img_iso} ]]; then
	echo "Usage: [SW6B=1|SW8A=1] $0"
	exit 0
fi

if [[ -e ${img_raw} ]]; then
	sudo rm -rf ${img_raw}
else
	sudo mkdir -p $(dirname ${img_raw})
fi

./ostools eval sudo qemu-img create -f raw ${img_raw} 20G

./ostools eval sudo ${qemu_kvm_emulator} \
	-machine ${machine} \
	-smp 4 \
	-m 4096 \
	-enable-kvm \
	-name rt-linux-2 \
	-device virtio-gpu-pci \
	-cdrom ${img_iso} \
	-drive file=${img_raw},if=virtio \
	-device usb-tablet \
	-vga virtio \
	-device usb-kbd \
	-monitor stdio \
	-vnc :17
