#!/bin/bash

readonly PLOTCAKE_ROOT=$(realpath $(dirname $(readlink -f ${BASH_SOURCE[0]}))/..)

if [[ -z ${PLOTCAKE} ]] && [[ -f ${PLOTCAKE_ROOT}/plotcake ]]; then
	PLOTCAKE=${PLOTCAKE_ROOT}/plotcake
fi

if [[ -z ${PLOTCAKE} ]]; then
	PLOTCAKE=$(which plotcake 2>/dev/null || true)
fi

error() {
	echo >&2 "ERROR: ${@}"
	exit 1
}

if [[ ! -e ${PLOTCAKE} ]]; then
	error "Not found plotcake, please compile and install it"
fi

readonly DRAW_OPS_TYPES=( $(${PLOTCAKE} --draws 2>/dev/null || true) )
readonly DRAW_OPS_TYPES_ARGS=( $(for t in ${DRAW_OPS_TYPES[@]}; do echo "-D ${t}"; done) )
readonly DRAW_OPS_TYPES_CONST=(
	unicode-bold-line
	unicode-bold-dashed
	unicode-boldbold-line
	unicode-thin-line
	unicode-thin-dashed
	unicode-area-chart
	unicode-heart-dot
	unicode-white-heart-dot
	unicode-heavy-heart-dot
	unicode-star-dot
	unicode-small-square-dot
	unicode-white-small-square-dot
	unicode-square-dot
	unicode-white-square-dot
	unicode-triangle-dot
	unicode-white-triangle-dot
	unicode-small-triangle-dot
	unicode-white-small-triangle-dot
	unicode-circle-dot
	unicode-white-circle-dot
	unicode-concentric-circles-dot
	unicode-dotted-circle-dot
	unicode-large-circle-dot
	unicode-diamond-dot
	unicode-white-diamond-dot
	unicode-white-diamond-containing-small-diamond-dot
	unicode-fisheye-dot
	unicode-lozenge-dot
	unicode-diamond-minus-white-x-dot
	utf8-line
	utf8-dot
	utf8-plus-dot
	utf8-star-dot
	empty
)

if [[ " ${DRAW_OPS_TYPES[@]} " != " ${DRAW_OPS_TYPES_CONST[@]} " ]]; then
	error "line types not match!"
fi

readonly LINE_COLORS=( $(${PLOTCAKE} --colors 2>/dev/null || true) )
readonly LINE_COLORS_ARGS=( $(for t in ${LINE_COLORS[@]}; do echo "-C ${t}"; done) )
readonly LINE_COLORS_CONST=( green red cyan white magenta blue yellow )
if [[ " ${LINE_COLORS[@]} " != " ${LINE_COLORS_CONST[@]} " ]]; then
	error "line color not match!"
fi

readonly SUPPORT_JSON="$(${PLOTCAKE} --help | grep -wo json)"
readonly IN_DEBUG_MODE="$(${PLOTCAKE} --help | grep -wo 'IN DEBUG MODE')"

# Show with:
#   $ journalctl -t plotcake -f
pc_logger() {
	logger -t "plotcake[$$]" -- "${@}"
}

plotcake_reset()
{
	#if which reset 2>&1 >/dev/null; then
	#	reset || :
	#fi
	if which resize 2>&1 >/dev/null; then
		resize 2>&1 >/dev/null || :
	fi
}

__plotcake_reset()
{
	local err=$?
	plotcake_reset
	exit ${err}
}
trap __plotcake_reset EXIT
