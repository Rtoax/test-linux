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

if [[ ${name} =~ unicode-bold-line ]]; then
	args+=( --draw unicode-bold-line --draw unicode-bold-line )
elif [[ ${name} =~ unicode-bold-dashed ]]; then
	args+=( --draw unicode-bold-dashed )
	args+=( --draw unicode-bold-dashed )
else
	args+=( --axis-curve-type utf8-line )
	args+=( --draw utf8-line --draw utf8-line )
fi

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	echo $i $(($i + 10))
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Multi Line${is_vertical:+ Vertical}" \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
