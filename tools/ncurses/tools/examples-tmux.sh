#!/bin/bash
# Test plotcake with tmux.
#
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Depends: tmux
#          old version:
#          - Centos8 tmux 2.7
#
# Envs:
#
# - NCURSES_NO_HARD_TABS=1
#
#   To prevent misaligned output when using `tmux capture-pane` which can occur
#   because ncurses may replace spaces with tab characters—we disable this
#   behavior via an environment variable.
#
set -e

title="This is Title"
xlabel="Axis X"
ylabel="Axis Y"
legend0="Legend 0"
legend1="Legend 1"
legend2="Legend 2"

prog_plotcake=$(mktemp -u ./tmp-plotcake-XXXXXX.sh)
tmux_session=$(mktemp -u plotcake-XXXXXX)
tmux_width=150
tmux_heigh=40
vertical_plotting=
stdin_data_format=
readonly STDIN_DATA_FMTS=(
	# default is line-no-separator
	line-separator-newline
	line-separator-semicolon
	scatter-no-separator
)
skip_cleanup=
declare -a sent_keys
enable_run_examples=
declare -A examples_rslt
filter_examples=
declare -a skip_examples
update_examples=
enable_verbose_mode=

readonly tmux_version=$(tmux -V | grep -Eo '[0-9]+\.[0-9]+')
readonly tmux_major=$(echo ${tmux_version} | tr '.' ' ' | awk '{print $1}')
readonly tmux_minor=$(echo ${tmux_version} | tr '.' ' ' | awk '{print $2}')

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/tools/lib-plotcake.sh

__usage__() {
	echo -e "
${BOLD}NAME${RST}
    plotcake-examples-tmux - Test plotcake with tmux

${BOLD}SYNOPSIS${RST}
    plotcake-examples-tmux [opts]

${BOLD}OPTIONS${RST}
    --width [WIDTH]               specify terminal width
    --heigh [HEIGH]               specify terminal heigh
    --vertical-plotting           test plotcake vertical plotting
    --stdin-data-format [FORMAT]  test stdint data format: '${STDIN_DATA_FMTS[@]}'
    --skip-cleanup                skip cleanup
    --run-examples                run examples
    --filter-examples [PATTERN]   filter-in examples for --run-examples
    --skip-examples [PATTERN]     filter-out examples for --run-examples
    --update-examples             update examples logs
    -h, --help                    show this information
    -v, --verbose                 enable verbose mode
"
	exit ${1-0}
}

OPTS=$(getopt --options hv \
		--long help \
		--long verbose \
		--long width: \
		--long heigh: \
		--long vertical-plotting \
		--long stdin-data-format: \
		--long skip-cleanup \
		--long run-examples \
		--long filter-examples: \
		--long skip-examples: \
		--long update-examples \
		--name plotcake-examples-tmux -- "$@")

eval set -- "$OPTS"

while true; do
	case $1 in
	--width)
		shift
		tmux_width=${1}
		shift
		;;
	--heigh)
		shift
		tmux_heigh=${1}
		shift
		;;
	--vertical-plotting)
		shift
		vertical_plotting=ON
		;;
	--stdin-data-format)
		shift
		if ! [[ " ${STDIN_DATA_FMTS[@]} " =~ " ${1} " ]]; then
			error "bad --stdin-data-format '${1}'"
		fi
		stdin_data_format=${1}
		shift
		;;
	--skip-cleanup)
		shift
		skip_cleanup=ON
		;;
	--run-examples)
		shift
		enable_run_examples=ON
		;;
	--filter-examples)
		shift
		filter_examples=${1}
		shift
		;;
	--skip-examples)
		shift
		skip_examples+=( ${1} )
		shift
		;;
	--update-examples)
		shift
		update_examples=ON
		;;
	-h | --help)
		shift
		__usage__
		;;
	-v | --verbose)
		shift
		enable_verbose_mode=ON
		;;
	--)
		shift
		break
		;;
	esac
done

if [[ ${enable_verbose_mode} ]]; then
	export PS4='+${BASH_SOURCE}:${LINENO}:${FUNCNAME[0]}: '
	set -x
fi

print_info() {
	echo "==========vertical_plotting=${vertical_plotting}"
	echo "==========stdin_data_format=${stdin_data_format}"
	echo "==========skip_cleanup=${skip_cleanup}"
}

is_scatter() {
	if [[ ${stdin_data_format} =~ scatter ]]; then
		echo YES
		return 0
	fi
	return 1
}

is_line() {
	if [[ -z ${stdin_data_format} ]] ||
	   [[ ${stdin_data_format} =~ line- ]]; then
		echo YES
		return 0
	fi
	return 1
}

# $1: x,width
# $2: y,heigh
resize_window() {
	pc_logger "tmux[${tmux_session}]: resize window x=${1} y=${2}"
	tmux resize-window -t ${tmux_session} -x ${1} -y ${2}
}

# env PLOTCAKE NCURSES_NO_HARD_TABS
new_session_new() {
	# Centos8 tmux 2.7 not support '-e'
	tmux new-session -d -s ${tmux_session} \
		-e NCURSES_NO_HARD_TABS=1 -e PLOTCAKE=${PLOTCAKE} \
		-x ${tmux_width} -y ${tmux_heigh}
	resize_window ${tmux_width} ${tmux_heigh}

	tmux send-keys -t ${tmux_session} "clear" Enter

	PLOTCAKE="${PLOTCAKE}" \
		tmux send-keys -t ${tmux_session} "${prog_plotcake}" \
			Enter
}

new_session_old() {
	export NCURSES_NO_HARD_TABS=1
	export PLOTCAKE=${PLOTCAKE}
	tmux new-session -d -s ${tmux_session} \
		-x ${tmux_width} -y ${tmux_heigh} ${prog_plotcake}
}

new_session() {
	pc_logger "tmux: new session ${tmux_session}, prog: ${prog_plotcake}"
	# Centos8 tmux 2.7 not support '-e'
	if [[ ${tmux_major} -gt 2 ]] || \
	   [[ ${tmux_major} -eq 2 && ${tmux_minor} -gt 7 ]]; then
		new_session_new
	else
		new_session_old
	fi
}

list_sessions() {
	tmux list-sessions
}

kill_session() {
	pc_logger "tmux: kill session ${tmux_session}"
	tmux kill-session -t ${tmux_session} 2>/dev/null || true
}

send_keys() {
	local key=${1}
	tmux send-keys -t ${tmux_session} "${key}"
	sent_keys+=( ${key} )
	pc_logger "tmux[${tmux_session}]: send key '${key}'"
}

# $1: "colorful"
capture_pane() {
	local color=$1
	NCURSES_NO_HARD_TABS=1 tmux capture-pane -t ${tmux_session} -p ${color:+-e}
}

check_content() {
	local pattern="${@}"
	local pane="$(capture_pane)"
	local match="$(echo -e "${pane}" | grep -oE "${pattern}")"

	pc_logger "tmux[${tmux_session}]: check content: '${pattern}'"
	if [[ -z "${match}" ]]; then
		echo -e >&2 "\033[1;31mERROR: pattern '${pattern}' was not matched in:\033[m\n\n'${pane}'"
		exit 1
	fi
}

check_help_dialog() {
	check_content "\[ HELP \]"
	check_content "\+-\[ HELP \]-----------------------------------\+"
	check_content "\+--------------------------------------------\+"
	check_content "Enter: refresh plot"
	check_content "Up: uniform scaling up"
	check_content "Down: uniform scaling down"
	check_content "Left: curve shifts to the right"
	check_content "Right: curve shifts to the left"
	check_content "'h': show the help info"
	check_content "'l': show the label for each line"
	check_content "'q': quit the plotcake"
	check_content "'r': reset the ploting"
	check_content "'s': enable/disable stacked line chart"
	check_content "'t': change numerical scaling type for paint"
	check_content "'v': turn on/off the verbose mode"
	check_content "'x': switch x axis type"
}

check_legends_dialog() {
	if [[ $(is_line) ]]; then
		check_content "\[ LINES \]"
		check_content "\+-\[ LINES \]---------\+"
		check_content "\|------ ${legend0}    \|"
		check_content "\|------ ${legend1}    \|"
		check_content "\|------ ${legend2}    \|"
		check_content "\+-------------------\+"
	elif [[ $(is_scatter) ]]; then
		check_content "\[ SCATTER \]"
		check_content "\+-\[ SCATTER \]------\+"
		check_content "\|. ${legend0}        \|"
		check_content "\|. ${legend1}        \|"
		check_content "\|. ${legend2}        \|"
		check_content "\+------------------\+"
	fi
}

run_examples() {
	local EXAMPLES_DIR=${MYDIR}/examples
	local scripts=( $(find ${EXAMPLES_DIR} -name '*.sh' | sort) )
	local script key

	tmux_session="plotcake-test-examples"
	for script in ${scripts[@]}
	do
		local example_name="$(basename ${script%.*})"
		local example_dir="$(dirname ${script})"
		local example_type="$(basename ${example_dir})"
		local expect_log=${script%.*}.log
		local conf=${script%.*}.conf
		local run_log=${example_dir}/.${example_name}.run.log
		local with_color=

		if [[ ${filter_examples} ]]; then
			local filter=$(echo ${example_name} | grep -E "${filter_examples}")
			if [[ -z "${filter}" ]]; then
				echo "SKIP: ${example_type}/${example_name}"
				examples_rslt[${example_type}/${example_name}]="SKIP"
				continue
			fi
		fi

		if [[ ${skip_examples} ]]; then
			local skip cont=
			for skip in ${skip_examples[@]}
			do
				local match=$(echo ${example_name} | grep -E "${skip}")
				if [[ ! -z "${match}" ]]; then
					echo "SKIP: ${example_type}/${example_name}"
					examples_rslt[${example_type}/${example_name}]="SKIP"
					cont=YES
					break
				fi
			done
			if [[ ${cont} ]]; then
				continue
			fi
		fi

		if [[ ${example_type} == examples ]]; then
			example_type=base
		fi

		if ! [[ " base color line scatter dialog plotting unicode warning " =~ " ${example_type} " ]]; then
			error "Unknown example type '${example_type}'"
		fi

		if [[ ${example_type} == color ]]; then
			with_color=colorful
		fi

		echo "#########################################################"
		echo "# Name: ${example_type}/${example_name}"
		echo "# Dir: ${example_dir}"
		echo "# plotcake: ${PLOTCAKE}, $(${PLOTCAKE} --version | awk '{print $2}')"

		if [[ -f ${conf} ]]; then
			echo "# Conf: ${conf}"
			source ${conf} $(basename ${conf})

			if [[ ${example_type} == plotting ]]; then
				if [[ -z ${FIFO_PATH} ]]; then
					error "'plotting' type must define 'FIFO_PATH='"
				fi
				if [[ -z ${FIFO_COMMANDS} ]]; then
					error "'plotting' type must define 'FIFO_COMMANDS=()'"
				fi
			fi
		fi

		tmux_width=${TMUX_WIDTH:-50}
		tmux_heigh=${TMUX_HEIGH:-30}

		local resize_cols=( ${RESIZE_COLS[@]} )
		local resize_rows=( ${RESIZE_ROWS[@]} )

		if [[ ${#resize_cols[@]} -ne ${#resize_rows[@]} ]]; then
			error "Number of window resize cols and rows are not matched!"
		fi

		# Give enough time to finish drawing.
		local sleep_new=${SLEEP_NEW:-0.8}
		local sleep_keys=${SLEEP_KEYS:-0.1}
		local sleep_resize=${SLEEP_RESIZE:-0.1}
		local sleep_fifocmd=${SLEEP_FIFOCMD:-0.1}

		if [[ -z ${update_examples} ]] && [[ ! -f ${expect_log} ]]; then
			error "Not found ${expect_log}"
		fi

		prog_plotcake="${script}"

		echo "# program: ${prog_plotcake}"
		echo "# Width: ${tmux_width}"
		echo "# Heigh: ${tmux_heigh}"
		echo "# ResizeCols: ${resize_cols[@]}"
		echo "# ResizeRows: ${resize_rows[@]}"
		echo "# SleepNew: ${sleep_new} seconds"
		echo "# SleepKeys: ${sleep_keys} seconds"
		echo "# SleepResize: ${sleep_resize} seconds"
		echo "# SleepFIFOcmd: ${sleep_fifocmd} seconds"
		echo "# SEND_KEYS: ( ${SEND_KEYS[@]} )"

		rm -f ${run_log}
		#${PLOTCAKE} --version | tee ${run_log}

		new_session
		sleep ${sleep_new}
		capture_pane ${with_color} | tee --append ${run_log}

		for key in ${SEND_KEYS[@]}
		do
			send_keys ${key}
			sleep ${sleep_keys}
			capture_pane ${with_color} | tee --append ${run_log}
		done

		for ((i=0;i<${#resize_cols[@]};i++))
		do
			local col=${resize_cols[$i]}
			local row=${resize_rows[$i]}
			resize_window ${col} ${row}
			sleep ${sleep_resize}
			capture_pane ${with_color} | tee --append ${run_log}
		done

		if [[ ${FIFO_PATH} ]]; then
			for cmd in "${FIFO_COMMANDS[@]}"
			do
				if [[ "${cmd:0:10}" == "WINRESIZE:" ]]; then
					local col=$(echo ${cmd} | tr ':' ' ' | awk '{print $2}')
					local row=$(echo ${cmd} | tr ':' ' ' | awk '{print $3}')
					resize_window ${col} ${row}
					sleep ${sleep_resize}
					capture_pane ${with_color} | tee --append ${run_log}
				else
					eval "${cmd}" | tee ${FIFO_PATH}
					sleep ${sleep_fifocmd}
					capture_pane ${with_color} | tee --append ${run_log}
				fi
			done
			sleep 0.1
			echo EOFQUIT | tee ${FIFO_PATH}
		fi

		sleep 0.1
		echo "---------------------------------------------------------"
		echo -e "\033[31m"
		if [[ ! -f ${expect_log} ]]; then
			# Generate the examples logs
			if [[ ${update_examples} ]]; then
				cp ${run_log} ${expect_log}
			fi
		else
			diff -up ${expect_log} ${run_log} || {
				# Update the examples logs
				if [[ ${update_examples} ]]; then
					cp ${run_log} ${expect_log}
				else
					echo -e "\033[m"
					exit 1
				fi
			}
		fi
		echo -e "\033[m"
		kill_session

		examples_rslt[${example_type}/${example_name}]="SUCCESS"

		TMUX_WIDTH=
		TMUX_HEIGH=
		RESIZE_COLS=()
		RESIZE_ROWS=()
		SLEEP_NEW=
		SLEEP_KEYS=
		SLEEP_RESIZE=
		SLEEP_FIFOCMD=
		SEND_KEYS=()
		FIFO_PATH=
		FIFO_COMMANDS=()
	done

	echo "#################################################################"
	local idx=1
	for example in ${!examples_rslt[@]}
	do
		printf "%-4d %-64s %-8s\n" ${idx} ${example} ${examples_rslt[${example}]}
		idx=$((idx + 1))
	done
}

################################################################################
#                                    main                                      #
################################################################################

cleanup()
{
	local err=$?
	kill_session
	if [[ ${enable_run_examples} ]]; then
		if [[ ${err} -ne 0 ]]; then
			echo >&2 "ERROR: test failed, err ${err}."
		fi
	else
		if [[ ${err} -ne 0 ]]; then
			echo >&2 "ERROR: test failed, err ${err}."
			echo >&2 "----------------- ${prog_plotcake} ---------------------"
			cat >&2 ${prog_plotcake}
			echo >&2 "----------------- keys ---------------------"
			echo >&2 "${sent_keys[@]}"
			echo >&2 "----------------- info ---------------------"
			print_info >&2
			exit ${err}
		else
			if [[ -z ${skip_cleanup} ]] && [[ -f ${prog_plotcake} ]]; then
				rm ${prog_plotcake}
			fi
		fi
	fi
}
trap cleanup EXIT

################################################################################
#                                  examples                                    #
################################################################################
if [[ ${enable_run_examples} ]]; then
	run_examples
	exit 0
fi

################################################################################
#                                 check content                                #
################################################################################
cat >${prog_plotcake}<<EOF
#!/bin/bash
set -e
interval=1
case "${stdin_data_format}" in
line-separator-newline | line-separator-semicolon | scatter-no-separator)
	interval=3
	;;
esac
for ((i = 1; i <= 10000; i+=interval))
do
	case "${stdin_data_format}" in
	line-separator-newline | line-separator-semicolon)
		data1=( \$(seq --separator=' ' \$i 20 \$((i + 2 * 20))) )
		j=\$((i + 1))
		data2=( \$(seq --separator=' ' \$j 20 \$((j + 2 * 20))) )
		j=\$((j + 1))
		data3=( \$(seq --separator=' ' \$j 20 \$((j + 2 * 20))) )
		case "${stdin_data_format}" in
		line-separator-newline)
			echo -en "\${data1[@]}\\n\${data2[@]}\\n\${data3[@]}\\n"
			;;
		line-separator-semicolon)
			echo -en "\${data1[@]};\${data2[@]};\${data3[@]};"
			;;
		esac
		;;
	scatter-no-separator)
		j=\$((i + 1))
		k=\$((i + 2))
		echo "(\${i},\${i}) (\${j}, \${j}) (\${k}, \${k})"
		;;
	# line-no-separator
	*)
		seq --separator=' ' \$i 20 \$((i + 2 * 20))
		;;
	esac
	sleep 0.1
done | ${PLOTCAKE} ${vertical_plotting:+--vertical-plotting} \\
	--title "${title}" \\
	--xlabel "${xlabel}" \\
	--ylabel "${ylabel}" \\
	--axis-curve-type utf8-line \\
	--win-border utf8 \\
	-l "${legend0}" -D utf8-line \\
	-l "${legend1}" -D utf8-line \\
	-l "${legend2}" -D utf8-line
EOF
chmod +x ${prog_plotcake}

new_session

list_sessions
sleep 0.5

check_content "${title}"
# loadavg: 2.41 2.56 2.13
check_content '[-+]?[0-9]+\.[0-9]{2} [-+]?[0-9]+\.[0-9]{2} [-+]?[0-9]+\.[0-9]{2}'
check_content "${ylabel}"
if [[ $(is_line) ]]; then
	check_content "${legend0}"
	check_content "${legend1}"
	check_content "${legend2}"
elif [[ $(is_scatter) ]]; then
	check_content "(12\.000,12\.000|11\.000,11\.000|9\.000,9\.000|8\.000,8\.000)"
else
	capture_pane
	error "'${stdin_data_format}' is neither line nor scatter"
fi
if [[ ${vertical_plotting} ]]; then
	check_content "\`"
else
	check_content "\^"
fi
check_content "\--------->"

# Turn on the verbose mode
send_keys 'v'

if [[ $(is_line) ]]; then
	check_content "lgroup cnt 3, arg nline 3"
elif [[ $(is_scatter) ]]; then
	check_content "scatter cnt 3"
fi

check_content "plot\(redraw=[0-9]+"
check_content "key\(left=[0-9]+"
check_content "enter=0"
check_content "left=0"
check_content "right=0"
check_content "up=0"
check_content "down=0"
if [[ $(is_line) ]]; then
	check_content "scale 1"
	check_content "shft 0/0"
elif [[ $(is_scatter) ]]; then
	echo -n # TODO
fi
check_content "$(hostname)"
check_content "1: ${legend0}"
check_content "2: ${legend1}"
check_content "3: ${legend2}"
if [[ ${IN_DEBUG_MODE} ]]; then
	check_content "<pid:[0-9]+>"
fi

send_keys Enter
send_keys Enter
check_content "enter=2"
send_keys Up
send_keys Up
send_keys Up
check_content "left=0,right=0,up=3,down=0"
if [[ $(is_line) ]]; then
	check_content "scale 4"
elif [[ $(is_scatter) ]]; then
	echo -n # TODO
fi
send_keys Down
send_keys Down
send_keys Down
check_content "left=0,right=0,up=3,down=3"
if [[ $(is_line) ]]; then
	check_content "scale 1"
elif [[ $(is_scatter) ]]; then
	echo -n # TODO
fi
send_keys Left
send_keys Left
send_keys Left
check_content "left=3,right=0,up=3,down=3"
send_keys Right
send_keys Right
send_keys Right
check_content "left=3,right=3,up=3,down=3"

# Turn off the verbose mode
send_keys 'v'

send_keys 'h'
check_help_dialog

send_keys 'l'
check_legends_dialog

send_keys 'h'
check_help_dialog

send_keys 'l'
check_legends_dialog

send_keys Enter

send_keys 's'
check_content "[stacked]"
send_keys 's'

send_keys 't'
if [[ $(is_line) ]]; then
	check_content "${title} \(signed logarithmic\)"
	check_content "s\*log\(1\+"
elif [[ $(is_scatter) ]]; then
	echo -n # TODO
fi
send_keys 't'
if [[ $(is_line) ]]; then
	check_content "${title} \(base-10 signed logarithmic\)"
	check_content "s\*log10\(1\+"
elif [[ $(is_scatter) ]]; then
	echo -n # TODO
fi
send_keys 't'
if [[ $(is_line) ]]; then
	check_content "${title} \(base-e exponential\)"
	check_content "exp\("
elif [[ $(is_scatter) ]]; then
	echo -n # TODO
fi
send_keys 't'
if [[ $(is_line) ]]; then
	check_content "${title} \(delta\)"
	check_content "delta\("
elif [[ $(is_scatter) ]]; then
	echo -n # TODO
fi
send_keys 't'
send_keys 't' # Back to origin plot type

send_keys 'x'
if [[ ${vertical_plotting} ]]; then
	if [[ $(is_line) ]]; then
		check_content "1"
		check_content "2"
		check_content "9"
	elif [[ $(is_scatter) ]]; then
		echo -n # TODO
	fi
else
	if [[ $(is_line) ]]; then
		check_content "1[[:space:]]+" # '+' for multi whitespace
	elif [[ $(is_scatter) ]]; then
		echo -n # TODO
	fi
fi

# Turn on the verbose mode
send_keys 'v'
check_content "h=2"
check_content "l=2"
check_content "s=2"
check_content "t=6"
check_content "x=1"

capture_pane

kill_session
plotcake_reset

print_info
echo -e "==========\033[1;32mSUCCESS\033[m"
