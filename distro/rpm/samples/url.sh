#!/bin/bash
# referenced by ostools/dnf
set -e

rpm_list=( "$@" )

if [[ -z ${rpm_list} ]]; then
	echo "ERROR: Must input rpm(s)"
	exit 1
fi

for r in ${rpm_list[@]}
do
	echo -n "$r: "
	rpm -q $r --queryformat="%{URL}\n" | uniq | tr '\n' ' ' || true
	echo
done
