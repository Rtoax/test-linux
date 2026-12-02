#!/bin/bash
set -e
readonly name=$(basename ${0})
declare -a args
declare is_vertical=

if [[ ${name} == multi-line-vertical.sh ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo $i $(($i + 10))
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Multi Line${is_vertical:+ Vertical}" \
	--axis-curve-type utf8-line --draw utf8-line --draw utf8-line \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
