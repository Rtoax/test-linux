#!/bin/bash
set -e

./version.sh --name ALL
./version.sh --name ALL --check -E -K
./version.sh --name util-linux --check -L -K V
./version.sh --name bpftrace --check -L -K -E -V
./version.sh --name bpftrace
./version.sh --k2n sphinx --k2n bcc
./version.sh --e2n bt --e2n c
