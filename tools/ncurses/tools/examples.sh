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

declare -a common_args stdin_args
declare Interval=0.01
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
common_args+=( ${@} )
common_args=( -t ${TMOUT} --tmout ${TMOUT} )
common_args+=( -v --verbose )
# Give stdin buffer enough space to avoid truncated
stdin_args+=( --data-buffer-size 4096 )

# plotcake will send SIGINT to every processes in it's group, thus, we just
# catch SIGINT wo avoid this script execute failed, just for test in Build.mk's
# `prog-y`.
sigint() {
	echo "SIGINT: $?"
	return 0
}
trap sigint INT

_eval() {
	echo -e "[${USER}]\033[1;33m$ ${@}\033[m" | tee --append ${LOG}
	eval "${@}"
	echo -e "[${USER}]\033[1;32m$ ${@}\033[m" | tee --append ${LOG}
	pc_logger "RUN: '${@}'"
}

# $1: type: none rand
#     - none: 1 2 3 4 ...
#     - rand: RANDOM1 RANDOM2 ...
#     - point: (x1,y1) (x2,y2) ...
# $2: num
# $3: x value, only for $1=point
gen_seq() {
	local TYPE=$1
	shift
	local NUM=$1
	shift
	local X=$1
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
	point)
		local y
		local ys=( $(seq 1 1 ${NUM}) )
		local output=""
		for y in ${ys[@]}
		do
			output+="(${X},${y}) "
		done
		echo "${output}"
		;;
	none | *)
		seq --separator=' ' 1 1 ${NUM}
		;;
	esac
}

run() {
	_eval ${PLOTCAKE} ${common_args[@]} -I 10ms --interval=10ms "${@}"
	plotcake_reset
}

# Test stdin lines
# $1: line number
# $2: seq type, see gen_seq()'s type param
__stdin_ln() {
	local NUM=$1
	shift
	local SEQ_TYPE=$1
	shift
	while gen_seq ${SEQ_TYPE} ${NUM}; do
		sleep ${Interval}
	done | _eval ${PLOTCAKE} ${common_args[@]} ${stdin_args[@]} \
		-o stdin-ln "${@}"
	plotcake_reset
}
stdin_ln() {
	__stdin_ln ${#DRAW_OPS_TYPES[@]} none "${@}"
	__stdin_ln ${#LINE_COLORS[@]} none "${@}"
}

# Test stdin scatters
# $1: scatter line number
# $2: seq type, see gen_seq()'s type param
__stdin_scatter() {
	local NUM=$1
	shift
	local SEQ_TYPE=$1
	shift
	local x=0
	while gen_seq ${SEQ_TYPE} ${NUM} ${x}; do
		x=$((x + 1))
		sleep ${Interval}
	done | _eval ${PLOTCAKE} ${common_args[@]} ${stdin_args[@]} \
		-o stdin-sc "${@}"
	plotcake_reset
}
stdin_sc() {
	__stdin_scatter ${#DRAW_OPS_TYPES[@]} point "${@}"
	__stdin_scatter ${#LINE_COLORS[@]} point "${@}"
}

# __main__
rm -f ${LOG}

################################################################################
# Test non-stdin
run -? --help
run -V --version
run --usage
run --colors
run --draws
run -M --ram
run -T "\'Title Short\'" --title "\'Title Long\'" --xlabel XLABEL --ylabel YLABEL \
	-C red -C red
run -l "'Load 1'" -l "'Load 5'" -l "'Load 15'"
run --legend "'Load 1'" --legend "'Load 5'" --legend "'Load 15'"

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
		utf8-dot
		utf8-plus-dot
		utf8-star-dot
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

################################################################################
# Test stdin line
stdin_ln -V --version
stdin_ln --usage
stdin_ln -? --help
stdin_ln --title 'test title' --xlabel XLABEL --ylabel YLABEL -C red -C red
stdin_ln ${DRAW_OPS_TYPES_ARGS[@]} ${LINE_COLORS_ARGS[@]}
stdin_ln --logarithmic
stdin_ln --logarithmic10
stdin_ln --exponential
stdin_ln --delta
stdin_ln --enable-stacked-line-chart
stdin_ln --vertical-plotting
stdin_ln --black-background

while true; do
	for i in 2 4 1 4 6 1 9 1 2 3 4 5; do
		seq --separator=' ' 1 1 $i
		sleep ${Interval}
	done
done | ${PLOTCAKE} -o stdin_ln ${common_args[@]}
# Test file load for each stdin test from above test
run -f stdin_ln.txt
if [[ ${SUPPORT_JSON} ]]; then
	run -f stdin_ln.json
fi

################################################################################
# Test stdin scatter
stdin_sc
stdin_sc --vertical-plotting

################################################################################
# Exiting
echo "SUPPORT_JSON=${SUPPORT_JSON}"
plotcake_reset
echo "Byebye"
