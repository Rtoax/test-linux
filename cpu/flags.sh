#!/bin/bash
set -e

print_flags()
{
	local f=$1

	awk '/Flags:/ {
			for(i=2;i<=NF;i++)
				printf $i"\n"
		}' $f
}

for f in $(ls *.txt)
do
	print_flags $f | sort | tee ${f}.flags
done
