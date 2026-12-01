#!/bin/bash
set -e
echo 1 2 3 | ${PLOTCAKE} \
	--axis-curve-type utf8-line --draw utf8-line \
	--x-index \
	--win-border utf8 \
	--disable-show-loads \
	--disable-show-footer
