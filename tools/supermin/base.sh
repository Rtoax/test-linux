#!/bin/bash
# Build docker image
# ref: https://blog.csdn.net/hjh00/article/details/72859287

. /etc/os-release

name=$ID-$VERSION_ID
archive=$name.tar

supermin -v --prepare bash coreutils -o supermin.d
supermin -v --build --format chroot supermin.d -o appliance.d
echo $VERSION_ID > appliance.d/etc/yum/vars/releasever
tar --numeric-owner -cpf ${archive} -C appliance.d .

# import tar as container image
#cat ${archive} | docker import - $ID:$VERSION_ID
