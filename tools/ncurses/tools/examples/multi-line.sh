#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../tools/lib-plotcake.sh

readonly name=$(basename ${0})
declare -a args
declare is_vertical=

if [[ ${name} =~ vertical ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

args+=( --axis-curve-type utf8-line )
args+=( --draw utf8-line )
args+=( --draw utf8-line )
args+=( --draw utf8-line )

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo $i $(($i + 10)) $(($i + 20))
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Multi Line${is_vertical:+ Vertical}" \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
