#!/bin/bash
# git: https://gitee.com/phytium_embedded/phytium-linux-kernel.git

cp arch/arm64/configs/phytium_defconfig .config
make menuconfig
make -j32
make Image -j32
