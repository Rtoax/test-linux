#!/bin/bash
# SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
# Copyright (C) 2026 Rong Tao. All rights reserved.

readonly LIBSERVER_VERSION="v0.0.1"
readonly LIBSERVER_ROOT=$(dirname $(readlink -f ${BASH_SOURCE[0]}))

. ${LIBSERVER_ROOT}/libstring.sh

__get_server_vendor() {
	if [[ ${ENV_SERVER_VENDOR_NAME} ]]; then
		echo ${ENV_SERVER_VENDOR_NAME}
		return 0
	fi

	if which dmidecode >/dev/null 2>&1; then
		sudo dmidecode -s system-manufacturer
	elif test -e /sys/class/dmi/id/sys_vendor; then
		sudo cat /sys/class/dmi/id/sys_vendor
	else
		echo >&2 "ERROR: get server verdor name failed."
		exit 1
	fi
}

__get_server_product_name() {
	if [[ ${ENV_SERVER_PRODUCT_NAME} ]]; then
		echo ${ENV_SERVER_PRODUCT_NAME}
		return 0
	fi

	if which dmidecode >/dev/null 2>&1; then
		sudo dmidecode -s system-product-name
	elif test -e /sys/class/dmi/id/product_name; then
		sudo cat /sys/class/dmi/id/product_name
	else
		echo >&2 "ERROR: get server product name failed."
		exit 1
	fi
}

__get_server_serial_number() {
	if [[ ${ENV_SERVER_SERIAL_NUMBER} ]]; then
		echo ${ENV_SERVER_SERIAL_NUMBER}
		return 0
	fi

	if which dmidecode >/dev/null 2>&1; then
		sudo dmidecode -s system-serial-number
	elif test -e cat /sys/class/dmi/id/product_serial; then
		sudo cat /sys/class/dmi/id/product_serial
	else
		echo >&2 "ERROR: get server serial number failed."
		exit 1
	fi
}

get_server_vendor() {
	__normalize_string $(__get_server_vendor)
}

get_server_product_name() {
	__normalize_string $(__get_server_product_name)
}

get_server_serial_number() {
	__normalize_string $(__get_server_serial_number)
}
