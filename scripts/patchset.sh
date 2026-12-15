#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
#
# Generate patch set in git repo. With this script, you can easily obtain a
# patchset that can be used for Linux kernel development.
#
# Copyright (C) 2022-2026 Rong Tao. All rights reserved.
#
# https://gist.github.com/Rtoax/15abb95b38ba3d4fbb5e7271f2502c61
#
set -e

readonly VERSION="v1.1.7"
readonly WHERE_AM_I=$(dirname $(realpath $0))

subject_prefix=
readonly SUBJECT_PREFIX_EXAMPLE="PATCH bpf-next v3"
downer_commit=
upper_commit=

pure_diff=
single_diff=
no_cover_letter=

enable_verbose=
dry_run=
output_dir=patchset.patch

declare -a patch_files
declare -a abbrev_commits

. ${WHERE_AM_I}/liblog.sh

__patchset_usage__()
{
	echo -e "
${BOLD}NAME${RST}
	patchset - Generate patchset

${BOLD}SYNOPSIS${RST}
	patchset [options] -- [COMMIT1|COMMIT2|...] [FILE1|FILE2|...]

${BOLD}DESCRIPTION${RST}
	Generate patchset to send email.

${BOLD}ARGUMENT${RST}
	${BOLD}Generate patchset arguments:${RST}
	--subject-prefix [STR]   specify Subject prefix, for example: ${UL}${SUBJECT_PREFIX_EXAMPLE}${RST}
	--from [COMMIT]          specify downer/older commit, see git log --oneline
	--to [COMMIT]            specify upper/newer commit, see git log --oneline
	--no-cover-letter        no cover letter
	--pure-diff              Output pure 'diff' format.
	--single-diff            Output single diff to stdout.
	-o, --output [DIR]       specify output directory, default: ${output_dir}

	${BOLD}Patch operate arguments:${RST}
	-p, --patch [FILE]       specify a patch file to extra 'Subject'.

	${BOLD}Common arguments:${RST}
	-n, --dry-run            dump command instead execute
	-h, --help               show this help information
	-v, --verbose            enable verbose mode
	-V, --version            show version

${BOLD}DEVELOPE GIT PATCHSET${RST}
	$ git rebase ${BOLD}<parent commit of modified commit>${RST} --interactive
	${GRAY}# Then, change the '${RST}${GREEN}pick${RST}${GRAY}' in front of the commit that needs to be
	# changed to '${RST}${GREEN}edit${RST}${GRAY}', then, save and exit;${RST}
	${GRAY}# Then, modify the code.${RST}
	$ git add ${BOLD}<files>${RST} ${GRAY}[--all]${RST}
	$ git commit --amend
	$ git rebase --continue

${BOLD}BARE GIT EXAMPLES${RST}
	${GRAY}# Generate single one pretty patch${RST}
	$ git format-patch ${UL}-1${RST} --pretty=fuller HEAD
	${GRAY}# Generate single one patch with e-mail${RST}
	$ git format-patch ${UL}-1${RST} HEAD --to=${UL}rtoax@foxmail.com${RST} \\
				 --cc=${UL}linux-kernel@vger.kernel.org${RST}
	${GRAY}# Generate 2 patches patchset with cover letter${RST}
	$ git format-patch ${UL}-2${RST} -s --cover-letter --thread \\
			--subject-prefix=\"${UL}${SUBJECT_PREFIX_EXAMPLE}${RST}\"
	${GRAY}# Then, send-email, see below.${RST}

${BOLD}PATCHSET EXAMPLES${RST}
	${GRAY}# Submit a patchset:${RST}
	$ patchset --from ${UL}[commit1]${RST} --to ${UL}[commit2]${RST} --subject-prefix=\"${UL}${SUBJECT_PREFIX_EXAMPLE}${RST}\"
	${GRAY}# Then, modify 0000-cover-letter.patch${RST}
	${GRAY}# check patches (scripts/checkpatch.pl if linux)${RST}
	$ git send-email ${dry_run:+--dry-run} ${GRAY}[--to|--cc|--to-cmd=] --confirm=[always|never|cc|compose|auto]${RST} ${output_dir}/*.patch

${BOLD}GIT EXAMPLES${RST}
	${GRAY}# Check patchset for single file between two commits/tags:${RST}
	$ git log v5.15.131^..v5.15.191 -p Makefile
	${GRAY}# Compare two branches${RST}
	$ git diff ${UL}BRANCH1${RST} ${UL}BRANCH2${RST} ${GRAY}-- ${UL}FILE${RST}
	$ git log ${UL}BRANCH1${RST}..${UL}BRANCH2${RST} ${GRAY}--oneline${RST}

${BOLD}SEE ALSO${RST}
	git(1), git‐format‐patch(1), git‐send‐email(1)

${BOLD}AUTHOR${RST}
	Rong Tao

${BOLD}LINKS${RST}
	1. https://kernelnewbies.org/FirstKernelPatch
	2. https://www.kernel.org/doc/html/latest/process/submitting-patches.html
" | more
	exit ${1-0}
}

warning() {
	echo -e >&2 "${RED}WARNING: ${@}${RST}"
}

__patchset_getopt__()
{
	local TEMP

	TEMP=$(getopt \
		--options o:p:nvhV \
		--long subject-prefix: \
		--long from: \
		--long to: \
		--long no-cover-letter \
		--long pure-diff \
		--long single-diff \
		--long output: \
		--long patch: \
		--long dry-run \
		--long verbose \
		--long version \
		--long help \
		-n patchset -- "$@")

	eval set -- "$TEMP"

	while true; do
		case $1 in
		--subject-prefix)
			shift
			subject_prefix="$1"
			if ! [[ " ${subject_prefix} " =~ " PATCH " ]]; then
				error "Not found 'PATCH' in subject prefix, example: '${SUBJECT_PREFIX_EXAMPLE}'"
			fi
			shift
			;;
		--from)
			shift
			downer_commit="$1"
			shift
			;;
		--to)
			shift
			if [[ -z ${downer_commit} ]]; then
				error "specify --from first"
			fi
			upper_commit="$1"
			shift
			;;
		--no-cover-letter)
			shift
			no_cover_letter=YES
			;;
		--pure-diff)
			shift
			pure_diff=YES
			;;
		--single-diff)
			shift
			single_diff=YES
			;;
		-o|--output)
			shift
			output_dir=$1
			shift
			;;
		-p|--patch)
			shift
			if [[ ! -f $1 ]]; then
				error "File $1 is not exist."
			fi
			patch_files+=( $1 )
			shift
			;;
		-n|--dry-run)
			shift
			dry_run=YES
			;;
		-h|--help)
			shift
			__patchset_usage__
			;;
		-v|--verbose)
			shift
			export PS4='+${BASH_SOURCE}:${LINENO}:${FUNCNAME[0]}: '
			set -x
			enable_verbose=YES
			;;
		-V|--version)
			shift
			echo "${VERSION}"
			exit 0
			;;
		--)
			shift
			abbrev_commits+=( $@ )
			break
			;;
		esac
	done

	if [[ "${subject_prefix}" ]]; then
		local ver=$(echo "${subject_prefix}" | grep -owE 'v[0-9]+')
		if [[ "${ver}" ]]; then
			output_dir+=".${ver}"
		fi
	fi
}

my_eval()
{
	if [[ $dry_run == YES ]]; then
		echo "$@"
	else
		eval "$@"
	fi
}

# $1 - one file
file2commits() {
	git log --follow --abbrev=12 --pretty=format:%h $1 2>/dev/null
}

check_two_commits()
{
	if [[ -z ${downer_commit} ]] || [[ -z ${upper_commit} ]]; then
		__patchset_usage__ | cat
		error "Must specify --from and --to at the same time"
	fi
}

# Submit multi-patches at one time
# ref: https://kernelnewbies.org/FirstKernelPatch
generate_patchset()
{
	local args

	check_two_commits

	if [[ -e ${output_dir} ]] && [[ ! -d ${output_dir} ]]; then
		error "${output_dir} is already exist and is not directory"
	fi

	args+=( --numbered )
	args+=( --thread=shallow )

	if [[ ${no_cover_letter} ]]; then
		args+=( --no-cover-letter )
	else
		args+=( --cover-letter )
	fi

	if [[ ${pure_diff} ]]; then
		if [[ -z ${no_cover_letter} ]]; then
			error "Pure diff must without cover letter"
		fi
		args+=( --pretty=format:'' --no-prefix --no-stat )
		# Git 2.11+, disable seperator '--' in the end of patch.
		args+=( --no-signature )
	fi

	my_eval git format-patch \
		${args[@]} \
		${subject_prefix:+--subject-prefix="'${subject_prefix}'"} \
		${downer_commit}^..${upper_commit} \
		-o ${output_dir}
}

generate_single_diff()
{
	check_two_commits

	my_eval git diff \
		${args[@]} \
		${downer_commit} ${upper_commit}
}

patch_operate()
{
	local patch subject
	for patch in ${patch_files[@]}; do
		subject="$(grep -A1 ^Subject: ${patch} | \
			   tr -d '\n' | \
			   sed 's/^Subject: //g' | \
			   sed 's#\[PATCH [0-9]\+/[0-9]\+\] ##')"
		echo "${subject}"
	done
}

__patchset_getopt__ "$@"

# If the -- parameter is specified, a summary of the
# commit is displayed.
if [[ " ${@} " =~ " -- " ]]; then
	git_cmd="git log"
	if [[ ${#abbrev_commits[@]} -ge 1 ]]; then
		git_cmd="git show --no-patch"
		for ((i = 0; i < ${#abbrev_commits[@]}; i++)); do
			commit=${abbrev_commits[$i]}
			if [[ -f ${commit} ]]; then
				unset abbrev_commits[$i]
				abbrev_commits+=( $(file2commits ${commit}) )
			fi
		done
	fi
	# NOTE: linux kernel 'Fixes:' don't need 'commit' prefix.
	body_arg=${enable_verbose:+%n%b}
	my_eval ${git_cmd} --abbrev=12 \
		--pretty=format:\''commit %h ("%s")'${body_arg}\' \
		${abbrev_commits[@]}
fi

if [[ ${downer_commit} ]] || [[ ${upper_commit} ]]; then
	if [[ ${single_diff} ]]; then
		generate_single_diff
	else
		generate_patchset
	fi
fi

patch_operate
