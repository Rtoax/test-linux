#!/bin/bash
set -e
for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo "($i,$i) ($i,$((-1 * $i)))"
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Multi Scatter" \
	--axis-curve-type utf8-line --draw utf8-line --draw utf8-line \
	--disable-show-loads \
	--disable-show-footer
