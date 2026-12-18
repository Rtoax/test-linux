#!/bin/bash
# Usage: distro.sh [short|short-name]
#
# Referenced by:
# - scripts/docs/linux-reference.sh
# - scripts/git/hooks/prepare-commit-msg
set -e

readonly DISTRO_ROOT=$(dirname $(realpath $0))

source ${DISTRO_ROOT}/../libos.sh

get_distro_name "${@}"
