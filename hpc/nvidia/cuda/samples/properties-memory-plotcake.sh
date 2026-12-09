#!/bin/bash
set -e

TITLE="$(nvidia-smi | grep -Eo 'NVIDIA [A-Za-z0-9-]+')"

while :; do
	total_free=( $(./properties 2>/dev/null | \
			grep -oE -e 'MemTotal [0-9]+' -e 'MemFree [0-9]+' | \
			awk '{print $2 / 1024 / 1024}') )
	echo ${total_free[@]}
	sleep 1
done | plotcake -T "${TITLE} Memory Usage (MiB)" \
	-l "Total (MiB)" -l 'Free (MiB)'
