#!/bin/bash
set -e

. libos.sh
. liblog.sh

if [[ -z "$(is_os_any_of ${OS})" ]]; then
	error "is_os_any_of() failed"
fi

get_distro_name
get_distro_name short
get_distro_name short-name
