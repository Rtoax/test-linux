#!/bin/bash 
# ref: https://coreos.github.io/rpm-ostree/compose-server/

# download RPMs from the referenced repos
# and commit the result to the OSTree repository, using the ref named by ref.
rpm-ostree compose tree --unified-core --cachedir=cache --repo=./repo manifest.yaml

# Once we have that commit, let’s export it:
ostree --repo=/srv/deploy-repo pull-local ./repo exampleos/8/x86_64/stable

#
rpm-ostree compose install --unified-core --cachedir=cache --repo=./repo manifest.yaml ./sysroot

# 
rpm-ostree compose postprocess ./sysroot/rootfs manifest.yaml

# 
rpm-ostree compose commit --repo=./repo manifest.yaml ./sysroot/rootfs

# 
ostree --repo=/srv/deploy-repo pull-local ./repo exampleos/8/x86_64/stable
