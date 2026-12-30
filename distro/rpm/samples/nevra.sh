#!/bin/bash
# referenced by ostools/dnf
set -e

declare -a rpm_list

name_only=
has_2name=

__usage__()
{
	echo -e "
-r, --rpm [RPM]    specify rpm name (may be listed multiple times)
-f, --file [TXT]   specify rpm list text file (may be listed multiple times)

--2name            print %{NAME} of rpm in 2nd col.

-n, --name, --name-only
                   only print name.

-h, --help         show this help information
"

	exit ${1-0}
}

get_rpm_name() {
	local pkg=$1
	local des=$( rpm -q ${pkg} --queryformat="%{NAME}\n" 2>/dev/null || true)
	echo $des
}

get_rpm_nevra() {
	local pkg=$1
	local des=$( rpm -q ${pkg} --queryformat="%{NAME}-%{EPOCHNUM}:%{VERSION}-%{RELEASE}.%{ARCH}\n" 2>/dev/null | \
		tr '*' '-' | \
		uniq | \
		tr '\n' ' ' || true)

	echo $des
}

TEMP=$(getopt \
	--options r:f:nh \
	--long rpm: \
	--long file: \
	--long name \
	--long name-only \
	--long 2name \
	--long help \
	-n rpm-nevra -- "$@")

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
	-n|--name|--name-only)
		shift
		name_only=YES
		;;
	--2name)
		shift
		has_2name=YES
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
	echo -n "$r: "
	if [[ ${has_2name} ]]; then
		if [[ -e $r ]]; then
			name=$( rpm -q ${r} --queryformat="%{NAME}" 2>/dev/null)
		else
			name=$r
		fi
		echo -n "$name "
	fi
	if [[ ${name_only} ]]; then
		get_rpm_name $r
	else
		get_rpm_nevra $r
	fi
done
