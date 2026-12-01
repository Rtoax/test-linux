#!/bin/bash
set -e
echo 1 | ${PLOTCAKE} \
	--axis-curve-type utf8-line --draw utf8-line \
	--x-index \
	--disable-show-loads \
	--disable-show-footer
