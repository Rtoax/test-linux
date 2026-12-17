#!/bin/bash
set -e

CC=gcc

march=( $(${CC} --target-help | \
	awk '/Known valid arguments for -march= option:/{getline; print}') )
mcpu=( $(${CC} --target-help | \
	awk '/Known valid arguments for -mcpu= option:/{getline; print}') )
mtune=( $(${CC} --target-help | \
	awk '/Known valid arguments for -mtune= option:/{getline; print}') )

if [[ ${march} ]]; then
	echo "-march: ${march[@]}"
fi
if [[ ${mcpu} ]]; then
	echo "-mcpu: ${mcpu[@]}"
fi
if [[ ${mtune} ]]; then
	echo "-mtune: ${mtune[@]}"
fi
