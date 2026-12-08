#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../../tools/lib-plotcake.sh

readonly name=$(basename ${0})
declare -a args
declare is_vertical

if [[ ${name} =~ vertical ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo $i
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Single Line${is_vertical:+ Vertical}" \
	--axis-curve-type utf8-line --draw utf8-line --color red \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
