#!/bin/bash
# RISC-V container image
set -e

# almalinux
sudo docker pull quay.io/almalinuxorg/almalinux:10-kitten --platform linux/riscv64
