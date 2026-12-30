#!/bin/bash
# referenced by ostools/dnf
set -e

declare -a rpm_list

__usage__()
{
	echo -e "
-r, --rpm          specify rpm name or file (may be listed multiple times)
-f, --file         specify rpm list text file (may be listed multiple times)

-h, --help         show this help information
"

	exit ${1-0}
}

get_rpm_description() {
	local pkg=$1
	local des=$( rpm -q ${pkg} --queryformat="%{DESCRIPTION}\n" 2>/dev/null | \
		tr '*' '-' | \
		uniq | \
		tr '\n' ' ' || true)

	echo $des
}

TEMP=$(getopt \
	--options r:f:h \
	--long rpm: \
	--long file: \
	--long help \
	-n rpm-description -- "$@")

eval set -- "$TEMP"

while true; do
	case $1 in
	-r|--rpm)
		shift
		rpm_list+=( $1 )
		shift
		;;
	-f|--file)
		shift
		rpm_list+=( $(cat $1) )
		shift
		;;
	-h|--help)
		shift
		__usage__
		;;
	--)
		shift
		break
		;;
	esac
done

for r in ${rpm_list[@]}
do
	name=
	if [[ -e $r ]]; then
		name=$( rpm -q ${r} --queryformat="%{NAME}" 2>/dev/null)
	else
		name=$r
	fi
	echo -ne "$name: "
	get_rpm_description $r
done
