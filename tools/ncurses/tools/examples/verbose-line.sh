#!/bin/bash
set -e
for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo $i $(($i + 10))
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Test Verbose Mode" \
	--axis-curve-type utf8-line --draw utf8-line --draw utf8-line \
	--win-border utf8 \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	--verbose
