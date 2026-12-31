#!/bin/bash
# SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# TODO: use plotcake instead
#
# referenced by bench-linux.
set -e

readonly LIBHIST_VERSION="v0.0.1"
readonly TTY_COL=$(stty size | awk '{print $2}')
readonly max_col=80

readonly COLORS=( white green yellow blue light_blue purple gray red )

readonly B00='+'
readonly B01='|'
readonly B02='-'
readonly B03='>'
readonly B04='/'

readonly B10='┌'
readonly B11='│'
readonly B12='─'
readonly B13='►'
readonly B14='▼'

readonly B0=${B10}
readonly B1=${B11}
readonly B2=${B12}
readonly B3=${B13}
readonly B4=${B14}

lib_color_white() {
	printf "\033[7m"
}
lib_color_red() {
	printf "\033[31;7m"
}
lib_color_green() {
	printf "\033[32;7m"
}
lib_color_yellow() {
	printf "\033[33;7m"
}
lib_color_blue() {
	printf "\033[34;7m"
}
lib_color_purple() {
	printf "\033[35;7m"
}
lib_color_light_blue() {
	printf "\033[36;7m"
}
lib_color_gray() {
	printf "\033[37;7m"
}

lib_color_start() {
	case $1 in
	red) lib_color_red ;;
	green) lib_color_green ;;
	yellow) lib_color_yellow ;;
	blue) lib_color_blue ;;
	light_blue) lib_color_light_blue ;;
	purple) lib_color_purple ;;
	gray) lib_color_gray ;;
	white) lib_color_white ;;
	*) lib_color_white ;;
	esac
}
lib_color_reset() {
	printf "\033[m"
}

lib_hist_one()
{
	local i j x
	local _name _name_alias _name_align_len _max _max_col _val char length
	local whiteline=""
	local GETOPT_ARGS

	# support: see COLORS[]
	local color=white

	GETOPT_ARGS=$(getopt \
		--options N:A:M:C:V: \
		--long name: \
		--long alias: \
		--long name-align-len: \
		--long max: \
		--long max-col: \
		--long val: \
		--long char: \
		--long whiteline \
		--long color: \
		-n ${0} -- "$@")

	eval set -- "$GETOPT_ARGS"

	while true; do
		case $1 in
		-N | --name)
			shift
			_name=$1
			shift
			;;
		--alias)
			shift
			_name_alias="$1"
			shift
			;;
		-A | --name-align-len)
			shift
			_name_align_len=$1
			shift
			;;
		-M | --max)
			shift
			_max=$1
			shift
			;;
		-C | --max-col)
			shift
			_max_col=$1
			shift
			;;
		-V | --val)
			shift
			_val=$1
			shift
			;;
		--char)
			shift
			char=$1
			shift
			;;
		--whiteline)
			shift
			whiteline=YES
			;;
		--color)
			shift
			color=$1
			if ! [[ " ${COLORS[@]} " =~ " ${color} " ]]; then
				echo "ERROR: only support color: ${COLORS[@]}"
				exit 1
			fi
			shift
			;;
		--)
			shift
			break
			;;
		esac
	done

	[[ -z ${_name} ]] && echo "ERROR: need --name"
	[[ -z ${_name_align_len} ]] && echo "ERROR: need --name-align-len"
	[[ -z ${_max_col} ]] && _max_col=${max_col}

	printf "%*.*s ${B1}" ${_name_align_len} ${_name_align_len} ${_name}

	length=$( echo "${_val} / ${_max} * ${_max_col}" | bc -l )
	length=$(printf "%.0f" ${length})

	lib_color_start ${color}
	for ((x = 0; x < ${length}; x++)); do
		if [[ ${char} ]]; then
			printf "%c" ${char}
		else
			printf " "
		fi
	done
	lib_color_reset

	printf "| %s" ${_val}
	[[ ${_name_alias} ]] && printf " (%s)" "${_name_alias}"
	printf "\n"

	[[ ${whiteline} ]] && printf "%*.*s ${B1}\n" ${_name_align_len} 1 " "

	return 0
}

lib_display_hist()
{
	local i j
	local title_str
	local max=0.0
	local min=9999999999.0

	local -a serials aliass values

	# serial0: grp0, grp1, grp2
	# serial1: grp0, grp1, grp2
	# ...
	local grp_num=1
	local serial_max_name_len=0
	local label_x="X"
	local label_y="Y"
	local no_whiteline=

	local GETOPT_ARGS

	GETOPT_ARGS=$(getopt \
		--options S:V:X:Y: \
		--long title: \
		--long serial: \
		--long alias: \
		--long grp-num: \
		--long val: \
		--long label-x: \
		--long label-y: \
		--long no-whiteline \
		-n ${0} -- "$@")

	eval set -- "$GETOPT_ARGS"

	while true; do
		case $1 in
		--title)
			shift
			title_str="$1"
			shift
			;;
		-S | --serial)
			shift
			serials+=( $1 )
			shift
			;;
		--alias)
			shift
			aliass+=( "$1" )
			shift
			;;
		--grp-num)
			shift
			grp_num=$1
			shift
			;;
		-V | --val)
			shift
			values+=( $1 )
			shift
			;;
		-X | --label-x)
			shift
			label_x="$1"
			shift
			;;
		-Y | --label-y)
			shift
			label_y="$1"
			shift
			;;
		--no-whiteline)
			shift
			no_whiteline=YES
			;;
		--)
			shift
			break
			;;
		esac
	done

	if [[ $((${#serials[@]} * ${grp_num} )) != ${#values[@]} ]]; then
		echo "ERROR: number of '--serial * --grp-num'($((${#serials[@]} * ${grp_num} ))) not equal to --val(${#values[@]})"
		exit 1
	fi

	if [[ "${aliass[@]}" ]]; then
		if [[ $((${#values[@]} )) != ${#aliass[@]} ]]; then
			echo "ERROR: number of '--val'(${#values[@]}) not equal to --aliass(${#aliass[@]})"
			exit 1
		fi
	fi

	for (( i = 0; i < ${#values[@]}; i++ )); do
		if [[ $(echo "${max} < ${values[$i]}" | bc) == 1 ]]; then
			max=${values[$i]}
		fi
		if [[ $(echo "${min} > ${values[$i]}" | bc) == 1 ]]; then
			min=${values[$i]}
		fi
	done

	for (( i = 0; i < ${#serials[@]}; i++ )); do
		if [[ ${#serials[$i]} > ${serial_max_name_len} ]]; then
			serial_max_name_len=${#serials[$i]}
		fi
	done

	# echo "serial_max_name_len = ${serial_max_name_len}"
	# echo "min: ${min}, max: ${max}"

	if [[ "${title_str}" ]]; then
		printf "\033[1m%*.*s<<${title_str}>>\033[m\n" $((${max_col} / 2 - ${#title_str} / 2)) 1 " "
	fi

	printf "\n"
	printf "%*.*s ${B0}" ${serial_max_name_len} 1 " "
	for (( i = 0; i < $(( ${max_col} + 2 )); i++ )); do
		printf "${B2}"
	done
	printf "${B3} ${label_x}\n"
	printf "%*.*s ${B1}\n" ${serial_max_name_len} 1 " "

	for (( i = 0; i < ${#values[@]}; i++ )); do
		local whiteline=""
		local s_idx=$(( $i / ${grp_num} ))
		local grp_idx=$(( $i % ${grp_num} ))
		local color_idx

		if [[ ${grp_num} == 1 ]]; then
			color_idx=$(( ${s_idx} % ${#COLORS[@]} ))
		else
			color_idx=$(( ${grp_idx} % ${#COLORS[@]} ))
		fi

		[[ ${grp_idx} == $(( ${grp_num} - 1 )) ]] && whiteline=" --whiteline "
		[[ ${no_whiteline} ]] && whiteline=""

		lib_hist_one --name ${serials[$s_idx]} \
			${aliass:+--alias "${aliass[$i]}"} \
			--name-align-len ${serial_max_name_len} \
			-M ${max} -V ${values[$i]} --char '#' \
			${whiteline} --color ${COLORS[$color_idx]}
	done
	printf "%*.*s ${B1}\n" ${serial_max_name_len} 1 " "
	printf "%*.*s ${B4}\n" ${serial_max_name_len} 1 " "
	printf "%*.*s %s\n" ${serial_max_name_len} 1 " " "${label_y}"
	printf "\n"
}
