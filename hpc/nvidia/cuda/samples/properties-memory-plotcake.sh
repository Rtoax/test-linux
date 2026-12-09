#!/bin/bash
set -e

while :; do
	total_free=( $(./properties 2>/dev/null | \
			grep -oE -e 'MemTotal [0-9]+' -e 'MemFree [0-9]+' | \
			awk '{print $2}') )
	echo ${total_free[@]}
done | plotcake -T 'GPU Memory' -l "Total" -l 'Free'
