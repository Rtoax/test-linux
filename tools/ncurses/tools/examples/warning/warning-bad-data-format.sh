#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../../tools/lib-plotcake.sh
. ${MYDIR}/warning-bad-data-format.conf

readonly name=$(basename ${0})
declare -a args
declare is_vertical=

if [[ ${name} =~ vertical ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

${PLOTCAKE} --fifo ${FIFO_PATH} \
	--title "Warning${is_vertical:+ Vertical}" \
	--axis-curve-type utf8-line \
	--draw utf8-dot \
	--win-border utf8 \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
