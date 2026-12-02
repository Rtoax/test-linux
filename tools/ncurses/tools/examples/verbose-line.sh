#!/bin/bash
set -e
echo 1 | ${PLOTCAKE} \
	--title "Test Verbose Mode" \
	--axis-curve-type utf8-line --draw utf8-line \
	--win-border utf8 \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	--verbose
