#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../../tools/lib-plotcake.sh

readonly name=$(basename ${0})
declare -a args
declare is_vertical=
declare is_scatter=

if [[ ${name} =~ vertical ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

if [[ ${name} =~ scatter ]]; then
	is_scatter=ON
fi

if [[ ${name} =~ unicode-bold-line ]]; then
	args+=( --draw unicode-bold-line )
	args+=( --draw unicode-bold-line )
elif [[ ${name} =~ unicode-bold-dashed ]]; then
	args+=( --draw unicode-bold-dashed )
	args+=( --draw unicode-bold-dashed )
elif [[ ${name} =~ unicode-boldbold-line ]]; then
	args+=( --draw unicode-boldbold-line )
	args+=( --draw unicode-boldbold-line )
elif [[ ${name} =~ unicode-thin-line ]]; then
	args+=( --draw unicode-thin-line )
	args+=( --draw unicode-thin-line )
elif [[ ${name} =~ unicode-thin-dashed ]]; then
	args+=( --draw unicode-thin-dashed )
	args+=( --draw unicode-thin-dashed )
elif [[ ${name} =~ unicode-area-chart ]]; then
	args+=( --draw unicode-area-chart )
	args+=( --draw unicode-area-chart )
elif [[ ${name} =~ unicode-heart-dot ]]; then
	args+=( --draw unicode-heart-dot )
	args+=( --draw unicode-heart-dot )
elif [[ ${name} =~ unicode-white-heart-dot ]]; then
	args+=( --draw unicode-white-heart-dot )
	args+=( --draw unicode-white-heart-dot )
elif [[ ${name} =~ unicode-heavy-heart-dot ]]; then
	args+=( --draw unicode-heavy-heart-dot )
	args+=( --draw unicode-heavy-heart-dot )
elif [[ ${name} =~ unicode-star-dot ]]; then
	args+=( --draw unicode-star-dot )
	args+=( --draw unicode-star-dot )
elif [[ ${name} =~ unicode-small-square-dot ]]; then
	args+=( --draw unicode-small-square-dot )
	args+=( --draw unicode-small-square-dot )
elif [[ ${name} =~ unicode-white-small-square-dot ]]; then
	args+=( --draw unicode-white-small-square-dot )
	args+=( --draw unicode-white-small-square-dot )
elif [[ ${name} =~ unicode-square-dot ]]; then
	args+=( --draw unicode-square-dot )
	args+=( --draw unicode-square-dot )
elif [[ ${name} =~ unicode-white-square-dot ]]; then
	args+=( --draw unicode-white-square-dot )
	args+=( --draw unicode-white-square-dot )
elif [[ ${name} =~ unicode-triangle-dot ]]; then
	args+=( --draw unicode-triangle-dot )
	args+=( --draw unicode-triangle-dot )
elif [[ ${name} =~ unicode-white-triangle-dot ]]; then
	args+=( --draw unicode-white-triangle-dot )
	args+=( --draw unicode-white-triangle-dot )
elif [[ ${name} =~ unicode-small-triangle-dot ]]; then
	args+=( --draw unicode-small-triangle-dot )
	args+=( --draw unicode-small-triangle-dot )
elif [[ ${name} =~ unicode-white-small-triangle-dot ]]; then
	args+=( --draw unicode-white-small-triangle-dot )
	args+=( --draw unicode-white-small-triangle-dot )
elif [[ ${name} =~ unicode-circle-dot ]]; then
	args+=( --draw unicode-circle-dot )
	args+=( --draw unicode-circle-dot )
elif [[ ${name} =~ unicode-white-circle-dot ]]; then
	args+=( --draw unicode-white-circle-dot )
	args+=( --draw unicode-white-circle-dot )
elif [[ ${name} =~ unicode-concentric-circles-dot ]]; then
	args+=( --draw unicode-concentric-circles-dot )
	args+=( --draw unicode-concentric-circles-dot )
elif [[ ${name} =~ unicode-dotted-circle-dot ]]; then
	args+=( --draw unicode-dotted-circle-dot )
	args+=( --draw unicode-dotted-circle-dot )
elif [[ ${name} =~ unicode-large-circle-dot ]]; then
	args+=( --draw unicode-large-circle-dot )
	args+=( --draw unicode-large-circle-dot )
elif [[ ${name} =~ unicode-diamond-dot ]]; then
	args+=( --draw unicode-diamond-dot )
	args+=( --draw unicode-diamond-dot )
elif [[ ${name} =~ unicode-white-diamond-dot ]]; then
	args+=( --draw unicode-white-diamond-dot )
	args+=( --draw unicode-white-diamond-dot )
elif [[ ${name} =~ unicode-white-diamond-containing-small-diamond-dot ]]; then
	args+=( --draw unicode-white-diamond-containing-small-diamond-dot )
	args+=( --draw unicode-white-diamond-containing-small-diamond-dot )
elif [[ ${name} =~ unicode-fisheye-dot ]]; then
	args+=( --draw unicode-fisheye-dot )
	args+=( --draw unicode-fisheye-dot )
elif [[ ${name} =~ unicode-lozenge-dot ]]; then
	args+=( --draw unicode-lozenge-dot )
	args+=( --draw unicode-lozenge-dot )
elif [[ ${name} =~ unicode-diamond-minus-white-x-dot ]]; then
	args+=( --draw unicode-diamond-minus-white-x-dot )
	args+=( --draw unicode-diamond-minus-white-x-dot )
else
	echo >&2 "ERROR: could not parse '${name}'"
	exit 1
fi

for i in $(seq -10 1 10) $(seq 10 -1 -10)
do
	if [[ ${is_scatter} ]]; then
		echo "($i,$i)"
	else
		echo $i $(($i + 10))
	fi
	sleep 0.0001
done | ${PLOTCAKE} \
	--title "Multi Line${is_vertical:+ Vertical}" \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
