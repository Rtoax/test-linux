#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../../tools/lib-plotcake.sh

readonly name=$(basename ${0})
declare -a args
declare is_vertical=

if [[ ${name} =~ vertical ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

if [[ ${name} =~ unicode-multi-line ]]; then
	args+=( ${DRAW_OPS_TYPES_ARGS[@]} )
else
	echo >&2 "ERROR: could not parse '${name}'"
	exit 1
fi

for i in $(seq 0 1 10)
do
	seq -s ' ' 0 1 ${#DRAW_OPS_TYPES[@]}
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "All --draws" \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
