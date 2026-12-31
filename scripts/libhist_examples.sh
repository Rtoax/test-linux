#!/bin/bash
set -e

. libhist.sh

lib_display_hist --title "TITLE" --label-x "X" --label-y "Y" \
	-S A -V 32 \
	-S B -V 48 \
	-S C -V 64 \
	-S D -V 96
