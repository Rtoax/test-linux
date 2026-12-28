#!/bin/bash
# butane - ignition: yaml to json
#
# Link: https://github.com/coreos/butane
#
# Copyright (C) 2022-2026 Rong Tao. All rights reserved.
#
set -e

config_yaml=

_jq=jq

if [[ -e /usr/bin/jq ]]; then
	_jq=/usr/bin/jq
elif [[ -e /usr/bin/json_reformat ]]; then
	_jq=/usr/bin/json_reformat
fi

butane_docker()
{
	# ./examples/config.yaml for example
	local _config_yaml=$1

	# ./butane butane.config.yaml
	podman run --rm -ti \
		-v ${PWD}:/var/tmp \
		quay.io/coreos/butane:release \
		/var/tmp/${config_yaml} \
		| ${_jq}
}

butane_elf()
{
	# dnf install -y butane
	butane ${config_yaml} | ${_jq}
}

__butane_usage__()
{
	echo "
butane

 -i, --yaml      input yaml config file

 -h, --help      show help info
"
	exit ${1-0}
}
__butane__()
{
	local TEMP
	TEMP=$(getopt \
		--options hi: \
		--long help \
		--long yaml: \
		-n $0 -- "$@")

	eval set -- "$TEMP"

	while true; do
		case $1 in
		-h | --help)
			shift
			__butane_usage__
			;;
		-i | --yaml)
			shift
			config_yaml=$1
			[[ ! -e $config_yaml ]] && echo "Non exist $1" && exit 1
			shift
			;;
		--)
			shift
			break
			;;
		esac
	done

	[[ -z $config_yaml ]] && echo "ERROR: Must input yaml with -i" && exit 1

	butane_elf
}

__butane__ "$@"

