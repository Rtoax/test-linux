#!/bin/bash
# referenced by ostools/dnf
set -e

no_space=

while true;
do
	case $1 in
	--no-space)
		shift
		no_space=YES
		;;
	*)
		break
		;;
	esac
done

rpm_list=( "$@" )

if [[ -z ${rpm_list} ]]; then
	echo "ERROR: Must input rpm(s)"
	exit 1
fi


for r in ${rpm_list[@]}
do
	echo -n "$r: "
	license=$(rpm -q $r --queryformat="%{LICENSE}\n" | uniq | tr '\n' ' ' || true)
	if [[ $no_space ]]; then
		echo "$license" | tr ' ' '#'
	else
		echo "$license"
	fi
done
