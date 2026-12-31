#!/bin/bash
# SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.

if [[ -z ${RED} ]]; then
	readonly LIBLOG_VERSION="v0.0.1"

	readonly RED="\033[31m"
	readonly GREEN="\033[32m"
	readonly YELLOW="\033[33m"
	readonly BLUE="\033[34m"
	readonly PURPLE="\033[35m"

	readonly BOLD="\033[1m"
	readonly GRAY="\033[2m"
	readonly ITALIC="\033[3m"
	readonly UL="\033[4m" # Underline
	readonly REVERSE="\033[7m"

	readonly RST="\033[m"
fi

error() {
	echo -e >&2 "${RED}ERROR: ${@}${RST}"
	# Do not exit driectly
	return 1
}

abort() {
	echo -e >&2 "${RED}Aborting: ${@}${RST}"
	local PGID=$(ps -o pgid= $$ | tr -d ' ')
	kill -SIGABRT -${PGID}
	exit 1
}

warning() {
	echo -e >&2 "${PURPLE}WARNING: ${@}${RST}"
}

debug() {
	if [[ -z ${DEBUG} ]]; then
		return 0
	fi
	echo -e >&2 "${GRAY}DEBUG: ${@}${RST}"
}

backlog() {
	tput el # clean whole line
	tput sc # store old curse
	echo >&2 -en "${@}\r"
	tput rc # restore old curse
}

enable_verbose() {
	export PS4='+${BASH_SOURCE}:${LINENO}:${FUNCNAME[0]}: '
	set -x
}
