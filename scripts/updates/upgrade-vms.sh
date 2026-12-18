#!/bin/bash
set -e

vm_exec() {
	ssh fedora43 "pushd /home/rongtao/Git/tst-linux; ${@}"
}

vm_exec sudo dnf up -y
vm_exec sudo reboot
