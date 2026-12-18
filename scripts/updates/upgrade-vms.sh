#!/bin/bash
set -e

vm_exec() {
	local vm=$1
	shift
	ssh ${vm} "pushd /home/rongtao/Git/tst-linux; ${@}"
}

vm_start() {
	local vm=$1
	shift
	sudo virsh start ${vm}

	while ! timeout 1 ssh ${vm} ls; do
		echo -e "[$(date)] Waiting vm '${vm}' startup...."
	done
}

DNF_VMS=(
	almalinux9
	cclinux-v5
	cclinux2108
	cclinux2209
	centos-stream10
	centos-stream9
	centos7
	centos8
	fedora43
	kylin-v10
	kylin-v11
	opencloudos8
	openeuler24
	rocky9
	tencentos3
)

APT_VMS=(
	debian12
	ubuntu22.04
)

# TODO
#	alpine3
#	opensuse15

for name in ${DNF_VMS[@]}
do
	vm_start ${name}
	vm_exec ${name} sudo dnf up -y
	sleep 1
	vm_exec ${name} sudo poweroff
done

for name in ${APT_VMS[@]}
do
	vm_start ${name}
	vm_exec ${name} sudo apt upgrade -y
	sleep 1
	vm_exec ${name} sudo poweroff
done
