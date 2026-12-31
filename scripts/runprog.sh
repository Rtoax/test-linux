#!/bin/bash
# Running a program, this script be called in template.
#
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Usage: runprog.sh [options] -- execution [args...]
#
# m: Monitor Mode, Its core function is to let the background process started
#    with '&' have its own independent process group, rather than sharing the
#    same process group with the current script.
set -em

readonly WHERE_AM_I=$(dirname $(realpath $0))
readonly TEST_LINUX_ROOT=$(realpath ${WHERE_AM_I}/../)
readonly prog_name=runprog
readonly STARTUP_TIMESTAMP="$(date '+%Y/%m/%d %H:%M:%S')"
declare RECORD_FILE=${TEST_LINUX_ROOT}/runprog.cmd.log
declare RECORD_FILE_USER
if [[ -f ${RECORD_FILE} ]]; then
	RECORD_FILE_USER=$(stat -c '%U' ${RECORD_FILE})
else
	RECORD_FILE_USER=$(whoami)
fi
declare LOG_FILE=runprog.log
declare -a ENVS
declare verbose=
declare FORCE=
declare SUDO=
# Just running non-interactive sudo and container may not have 'sudo'
if sudo --non-interactive true 2>/dev/null; then
	declare SUDO_MAYBE="sudo -E"
fi
declare TMOUT=
declare REAL_RET=0 EXPECT_RET=0
declare NEED_TTY=

. ${WHERE_AM_I}/liblog.sh
. ${WHERE_AM_I}/libtime.sh

__usage__()
{
	echo -e "
runprog [OPTIONS] -- EXEC [args...]

OPTIONS:

-e, --env [ENV=<VAL>]  set a env (may be listed multiple times)
-T, --timeout [SEC]    set timeout seconds
--maybe-sudo           running with superuser if possible
--expect-return [RET]  expect return value, default 0

--tty                  command need tty, the --log will be empty maybe

-l, --log [FILE]       set log file name
    --nolog            skipping log
    --nocmdlog         skipping cmd log file

-f, --force            run force mode
-v, --verbose          run verbose mode
-h, --help             show this help information
" | more

	exit ${1-0}
}

GETOPT_ARGS=$(getopt \
	--options l:e:T:fvh \
	--long log: \
	--long nolog \
	--long nocmdlog \
	--long timeout: \
	--long env: \
	--long help \
	--long tty \
	--long force \
	--long verbose \
	--long maybe-sudo \
	--long expect-return: \
	-n ${prog_name} -- "$@")

eval set -- "$GETOPT_ARGS"

while true; do
	case $1 in
	-l | --log)
		shift
		LOG_FILE=$1
		shift
		;;
	--nolog)
		shift
		LOG_FILE=
		;;
	--tty)
		shift
		NEED_TTY=ON
		;;
	--nocmdlog)
		shift
		RECORD_FILE=
		;;
	-T | --timeout)
		shift
		TMOUT=$1
		shift
		;;
	-e | --env)
		shift
		ENVS+=( ${1} )
		shift
		;;
	-f | --force)
		shift
		FORCE=ON
		;;
	-v | --verbose)
		shift
		set -x
		export PS4='+${BASH_SOURCE}:${LINENO}:${FUNCNAME[0]}: '
		verbose=YES
		;;
	-h | --help)
		shift
		__usage__ 0
		;;
	--maybe-sudo)
		shift
		SUDO=${SUDO_MAYBE}
		;;
	--expect-return)
		shift
		EXPECT_RET=${1}
		if ! [[ ${EXPECT_RET} =~ ^-?[0-9]+$ ]]; then
			error "--expect-return must pass digist, got '${EXPECT_RET}'"
		fi
		shift
		;;
	--)
		shift
		break
		;;
	esac
done

if [[ ${LOG_FILE} ]]; then
	ERR_LOG_FILE=${LOG_FILE}.stderr
	if [[ ${LOG_FILE##*.} == log ]]; then
		ERR_LOG_FILE=${LOG_FILE%.*}.stderr.log
	fi
fi

SPAWN=( "${@}" )
EXEC=${SPAWN[0]}

if [[ -z ${EXEC} ]]; then
	error "Need pass execution"
fi

# If it's exist file under current directory, then, add './' prefix.
if [[ -f ${EXEC} ]] &&
   [[ "${EXEC:0:1}" != "/" ]] &&
   [[ "${EXEC:0:2}" != "./" ]] &&
   [[ "${EXEC:0:3}" != "../" ]]; then
	# If file has x permission, just add './'
	if test -x ${EXEC}; then
		SPAWN[0]="./${EXEC}"
	fi
# Otherwise, found EXEC in system env.
elif [[ $(which ${EXEC} 2>/dev/null) ]]; then
	SPAWN[0]=$(which ${EXEC})
else
	error "Not found program '${EXEC}'"
fi

First2char=$(head -c 2 ${SPAWN[0]} 2>/dev/null || true)
if [[ "${First2char}" == "#!" ]]; then
	Firstline=$(head -n 1 ${SPAWN[0]} 2>/dev/null || true)
	SHEBANG=${Firstline:2}
else
	SHEBANG=""
fi

WHOLE_CMD=""
WHOLE_CMD+="${ENVS:+env ${ENVS[@]} }"
WHOLE_CMD+="${SUDO:+${SUDO} }"
WHOLE_CMD+="${TMOUT:+timeout ${TMOUT} }"
WHOLE_CMD+="${SHEBANG:+${SHEBANG} }"
WHOLE_CMD+="${SPAWN[@]}"

# Store stderr and stdout logs separately
exec_with_log() {
	# The foreground group only echoes, and the background only drops.
	local echo_stdout=/dev/null
	local echo_stderr=/dev/null
	if [[ "$(ps -o tpgid= -p $$ | tr -d ' ')" == "$(ps -o pgid= -p $$ | tr -d ' ')" ]]; then
		if [[ -t 1 ]]; then
			echo_stdout=/dev/stdout
		fi
		if [[ -t 2 ]]; then
			echo_stderr=/dev/stderr
		fi
	fi

	# Enable monitor mode or not
	local monitor_mode=
	if [[ "$-" =~ "m" ]]; then
		monitor_mode=ON
	fi

	exec 101> >(tee --append ${LOG_FILE} >${echo_stdout})
	exec 102> >(tee --append ${ERR_LOG_FILE} >${echo_stderr})
	eval "${WHOLE_CMD}" >&101 2>&102 || {
		REAL_RET=$? || true
		if [[ ${REAL_RET} != 0 ]]; then
			# 150 = 128 + 22 means that with job control enabled via
			# set -m, the pipeline run by eval is placed in a
			# background process group, a member of that group is
			# stopped (not killed) by SIGTTOU when it writes to the
			# terminal, and bash's wait reports a stopped job as
			# 128 + WSTOPSIG, so eval returns 150.
			if [[ "${monitor_mode}" ]] && [[ ${REAL_RET} == 150 ]]; then
				warning "skip errcode 150 in monitor mode"
				REAL_RET=0
			# 141 = 128 + 13 means a process in the WHOLE_CMD
			# pipeline (typically the upstream writer, or a tee that
			# died first) was terminated by SIGPIPE when it wrote to
			# a pipe whose read end had already been closed by the
			# downstream process, and with pipefail enabled eval
			# propagates that termination code verbatim.
			elif [[ ${REAL_RET} == 141 ]]; then
				warning "skip errcode 141 if has command/script with pipe"
				REAL_RET=0
			fi
		fi
	}
	# Cleanup
	exec 101>&- 102>&-
}

exec_without_log() {
	eval "${WHOLE_CMD}" || {
		REAL_RET=$?
		true
	}
}

start_nsecs=$(get_nsecs)
if [[ ${LOG_FILE} ]]; then
	# Need TTY, do not redirect stdio.
	if [[ -n ${NEED_TTY} ]]; then
		exec_without_log
		# Create the fake log file.
		touch ${LOG_FILE} ${ERR_LOG_FILE}
	else
		exec_with_log
	fi
else
	exec_without_log
fi
end_nsecs=$(get_nsecs)
cost_nsecs=$(( end_nsecs - start_nsecs ))
cost_ms=$(( cost_nsecs / 1000000 ))
costlogmsg="cost ${cost_ms} ms"

# If you run with sudo, then we need to reset the owner of the log file.
if [[ -n "${SUDO_USER}" ]] && [[ ${RECORD_FILE} ]] &&
   [[ -f ${RECORD_FILE} ]]; then
	${SUDO} chown ${SUDO_USER}:${SUDO_USER} ${RECORD_FILE}
fi

# In almalinux 10 container, USER is empty.
if [[ -z ${USER} ]]; then
	USER="$(whoami)"
fi

if [[ ${RECORD_FILE_USER} != ${USER} ]] && [[ ${RECORD_FILE} ]] &&
   [[ -f ${RECORD_FILE} ]]; then
	${SUDO_MAYBE} chown ${USER} ${RECORD_FILE}
fi

if [[ ${REAL_RET} -ne ${EXPECT_RET} ]]; then
	[[ ${LOG_FILE} ]] && rm -f ${LOG_FILE}
	if [[ ${RECORD_FILE} ]]; then
		echo -e "[${STARTUP_TIMESTAMP}] Run '\033[31m${WHOLE_CMD}\033[m' failed in ${PWD}, \033[1;31merr=${REAL_RET}\033[m, ${costlogmsg}" >> ${RECORD_FILE}
	fi

	logmsg="${@}: run failed, exit with ${REAL_RET} (expect ${EXPECT_RET})"
	if [[ ${FORCE} ]]; then
		warning "${logmsg}"
	else
		error "${logmsg}"
	fi
else
	if [[ ${RECORD_FILE} ]]; then
		if [[ ${REAL_RET} -ne 0 ]]; then
			ret_msg=", return ${REAL_RET}"
		fi
		echo -e "[${STARTUP_TIMESTAMP}] Run '\033[32m${WHOLE_CMD}\033[m' success in ${PWD}, ${costlogmsg}${ret_msg}" >> ${RECORD_FILE}
	fi
fi
