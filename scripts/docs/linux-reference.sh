#!/bin/bash
# Usage: [FLR/FORCE=1] [VLR=1|VERBOSE=1] ./linux-reference.sh
# - FORCE/FLR: Enable force mode
# - VERBOSE/VLR: Enable verbose mode
set -e

echo "$(uname -n) [linux-reference]"

readonly THISPATH=$(dirname $(realpath $0))

readonly kver_short=$(${THISPATH}/../version/kversion.sh short)
readonly os_short=$(${THISPATH}/../version/distro.sh short)
readonly os_short_name=$(${THISPATH}/../version/distro.sh short-name)

readonly README_DOC=$(realpath ${THISPATH}/../../Documentation/distro/linux-reference.rst)
readonly DISTRO_DOC=$(realpath ${THISPATH}/../../Documentation/distro/${os_short_name}.rst)

readonly VIRT="$(systemd-detect-virt)"

# If in container, linux kernel version comes from host, not relative to
# container.
if [[ " podman docker " =~ " ${VIRT} " ]]; then
	echo >&2 "WARNING: container no need to check linux-reference"
	exit 0
fi

if [[ -f ${THISPATH}/../../.gitconfig.sh ]]; then
	. ${THISPATH}/../../.gitconfig.sh
fi
# Note: MUST after .gitconfig.sh
[[ -z ${FLR} ]] && FLR=${FORCE}
[[ -z ${VLR} ]] && VLR=${VERBOSE}
[[ ! -z "${VLR}" ]] && set -x

force_exit() {
	if [[ -z ${FLR} ]]; then
		echo >&2 "ERROR: set env FLR=1/FORCE=1 to skip or VERBOSE=1/VLR=1 for detail"
		exit 1
	fi
}

if [[ ! -f ${DISTRO_DOC} ]]; then
	echo >&2 "ERROR: ${DISTRO_DOC} is not exist, please create it"
	force_exit
fi

if ! grep --quiet "^- $(uname -r)$" ${DISTRO_DOC}; then
	echo >&2 "ERROR: ${DISTRO_DOC} is not contains '$(uname -r)', please add it"
	force_exit
fi

# Show all
[[ ${VLR} ]] && grep -E '^\* [0-9]+\.[0-9]+\.[0-9]+ \([^)]+\)$' ${README_DOC}

if [[ -z "$(grep -E "^\* ${kver_short} \(.*${os_short}.*\)$" ${README_DOC})" ]]; then
	oldline=$(grep -E "^\* ${kver_short} \([^)]+\)$" ${README_DOC} || :)
	if [[ ! -z ${oldline} ]]; then
		echo >&2 "ERROR: Missing '${os_short}' in '${oldline}' in ${README_DOC}"
	else
		echo >&2 "ERROR: Missing '* ${kver_short} (${os_short})' in ${README_DOC}"
	fi
	force_exit
fi
