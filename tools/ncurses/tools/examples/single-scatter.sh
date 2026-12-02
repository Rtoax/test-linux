#!/bin/bash
set -e
readonly name=$(basename ${0})
declare -a args
declare is_vertical

if [[ ${name} == single-scatter-vertical.sh ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo "($i,$i)"
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Single Scatter${is_vertical:+ Vertical}" \
	--axis-curve-type utf8-line --draw utf8-line \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
