#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../../tools/lib-plotcake.sh
. ${MYDIR}/plotting-scatters.conf

readonly name=$(basename ${0})
declare -a args
declare is_vertical=

if [[ ${name} =~ vertical ]]; then
	args+=( --vertical-plotting )
	is_vertical=ON
fi

${PLOTCAKE} --fifo ${FIFO_PATH} \
	--title "Data Line${is_vertical:+ Vertical}" \
	--axis-curve-type utf8-line \
	--draw utf8-dot \
	--draw utf8-dot \
	--draw utf8-dot \
	--x-index \
	--disable-show-loads \
	--disable-show-footer \
	${args[@]}
