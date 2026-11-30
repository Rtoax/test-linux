#!/bin/bash
# Test plotcake.
#
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Depends: jq
#
# Usage: ./examples.sh
#

# -m: (set -o monitor) monitor mode
set -em
readonly LOG=${0}.log
readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/tools/lib-plotcake.sh

declare -a args
declare Interval=0.001
declare TMOUT=200ms

__usage__() {
	echo -e "
${BOLD}NAME${RST}
    plotcake-examples - Test plotcake

${BOLD}SYNOPSIS${RST}
    plotcake-examples [opts]

${BOLD}OPTIONS${RST}
    -i, --interval                specify interval of data generate, default: ${Interval}
    -h, --help                    show this information
"
	exit ${1-0}
}

OPTS=$(getopt --options hi:t: \
		--long help \
		--long interval: \
		--long tmout: \
		--name plotcake-examples -- "$@")

eval set -- "$OPTS"

while true; do
	case $1 in
	-i | --interval)
		shift
		Interval=${1}
		shift
		;;
	-t | --tmout)
		shift
		TMOUT=${1}
		shift
		;;
	-h | --help)
		shift
		__usage__
		;;
	--)
		shift
		break
		;;
	esac
done

# Pass to plotcake
args+=( ${@} )
args=( -t ${TMOUT} --tmout ${TMOUT} )
args+=( -v --verbose )

# plotcake will send SIGINT to every processes in it's group, thus, we just
# catch SIGINT wo avoid this script execute failed, just for test in Build.mk's
# `prog-y`.
sigint() {
	echo "SIGINT: $?"
	return 0
}
trap sigint INT

error() {
	echo >&2 "ERROR: ${@}"
	exit 1
}

_eval() {
	echo -e "[${USER}]\033[1;33m$ ${@}\033[m" | tee --append ${LOG}
	eval "${@}"
	echo -e "[${USER}]\033[1;32m$ ${@}\033[m" | tee --append ${LOG}
}

# $1: type: none rand
#     - none: 1 2 3 4 ...
#     - rand: R1 R2 R3 R4 ...
# $2: num
_seq() {
	local TYPE=$1
	shift
	local NUM=$1
	shift
	case $TYPE in
	rand)
		local x
		for x in $(seq 1 1 ${NUM})
		do
			printf "$RANDOM "
		done
		echo
		;;
	none | *)
		seq --separator=' ' 1 1 ${NUM}
		;;
	esac
}

run() {
	_eval ${PLOTCAKE} ${args[@]} -I 10ms --interval=10ms "${@}"
	plotcake_reset
}

# $1: line number
# $2: seq type, see _seq()'s type param
__stdin() {
	local NUM=$1
	shift
	local SEQ_TYPE=$1
	shift
	while _seq ${SEQ_TYPE} ${NUM}; do
		sleep ${Interval}
	done | _eval ${PLOTCAKE} ${args[@]} -o stdin "${@}"
	plotcake_reset
}
stdin() {
	__stdin ${#DRAW_OPS_TYPES[@]} none "${@}"
	__stdin ${#LINE_COLORS[@]} none "${@}"
}

# __main__
rm -f ${LOG}

if [[ " ${DRAW_OPS_TYPES[@]} " != " ${DRAW_OPS_TYPES_CONST[@]} " ]]; then
	error "line types not match!"
fi

if [[ " ${LINE_COLORS[@]} " != " ${LINE_COLORS_CONST[@]} " ]]; then
	error "line color not match!"
fi

run -? --help
run --usage
run --colors
run --draws
run -V --version
run -M --ram
run --title TITLE --xlabel XLABEL --ylabel YLABEL -C red -C red

output="multi-words-label"
title="Multiple Words Title"
xlabel="Multiple Words X Label"
ylabel="Multiple Words Y Label"
run --title \"${title}\" --xlabel \"${xlabel}\" --ylabel \"${ylabel}\" -o ${output}
if [[ ${SUPPORT_JSON} ]]; then
	if [[ "$(jq -r '.plot.title' ${output}.json)" != "${title}" ]]; then
		error "test '${title}' failed, see ${output}.json"
	fi
	if [[ "$(jq -r '.plot.xlabel' ${output}.json)" != "${xlabel}" ]]; then
		error "test '${xlabel}' failed, see ${output}.json"
	fi
	if [[ "$(jq -r '.plot.ylabel' ${output}.json)" != "${ylabel}" ]]; then
		error "test '${ylabel}' failed, see ${output}.json"
	fi
fi

run ${DRAW_OPS_TYPES_ARGS[@]} ${LINE_COLORS_ARGS[@]}

AXIS_CURVE_NOT_SUPPORT_TYPES=(
		unicode-bold-dashed
		unicode-thin-dashed
		unicode-area-chart
		unicode-heart-dot
		unicode-star-dot
		unicode-small-square-dot
		unicode-white-small-square-dot
		unicode-square-dot
		unicode-white-square-dot
		utf8-dot
)
for axis in ${DRAW_OPS_TYPES[@]}
do
	if [[ " ${AXIS_CURVE_NOT_SUPPORT_TYPES[@]} " =~ " ${axis} " ]]; then
		continue
	fi
	run --axis-curve-type=${axis}
done
run --win-border utf8
run -o loadavg
run -o loadavg2 -f loadavg.txt
if [[ ${SUPPORT_JSON} ]]; then
	run -o loadavg3 -f loadavg.json
fi
run --ram -o memory
run --ram -o memory2 -f memory.txt
if [[ ${SUPPORT_JSON} ]]; then
	run --ram -o memory3 -f memory.json
fi
run --logarithmic
run --logarithmic10
run --exponential
run --delta
run --x-index -o x-index
if [[ ${SUPPORT_JSON} ]]; then
	run -f x-index.json
fi
run -f x-index.txt
run --enable-stacked-line-chart
run --vertical-plotting
run --black-background

stdin -V --version
stdin --usage
stdin -? --help
stdin --title 'test title' --xlabel XLABEL --ylabel YLABEL -C red -C red
stdin ${DRAW_OPS_TYPES_ARGS[@]} ${LINE_COLORS_ARGS[@]}
stdin --logarithmic
stdin --logarithmic10
stdin --exponential
stdin --delta
stdin --stdin-buffer-size 1024
stdin --enable-stacked-line-chart
stdin --vertical-plotting
stdin --black-background

while true; do
	for i in 2 4 1 4 6 1 9 1 2 3 4 5; do
		seq --separator=' ' 1 1 $i
		sleep ${Interval}
	done
done | ${PLOTCAKE} -o stdin ${args[@]}
# Test file load for each stdin test from above test
run -f stdin.txt
if [[ ${SUPPORT_JSON} ]]; then
	run -f stdin.json
fi

echo "SUPPORT_JSON=${SUPPORT_JSON}"
plotcake_reset
echo "Byebye"
