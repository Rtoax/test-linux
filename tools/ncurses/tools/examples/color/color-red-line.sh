#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../../tools/lib-plotcake.sh

readonly name=$(basename ${0})
declare -a args
declare is_vertical
declare color_args

if [[ ${name} =~ vertical ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

if [[ ${name} =~ red ]]; then
	color_args+=( --color red )
fi

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo $i
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Single Line${is_vertical:+ Vertical}" \
	--axis-curve-type utf8-line --draw utf8-line ${color_args[@]} \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
