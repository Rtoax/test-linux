#!/bin/bash
set -e
readonly name=$(basename ${0})
declare -a args
declare is_vertical

if [[ ${name} == multi-scatter-vertical.sh ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo "($i,$i) ($i,$((-1 * $i)))"
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Multi Scatter${is_vertical:+ Vertical}" \
	--axis-curve-type utf8-line --draw utf8-line --draw utf8-line \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
