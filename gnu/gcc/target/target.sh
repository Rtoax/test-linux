#!/bin/bash
set -e

CC=gcc

targets() {
	# like --target-help
	${CC} --help=target
}

march=( $(targets | awk '/Known valid arguments for -march= option:/{getline; print}') )
mcpu=( $(targets | awk '/Known valid arguments for -mcpu= option:/{getline; print}') )
mtune=( $(targets | awk '/Known valid arguments for -mtune= option:/{getline; print}') )

if [[ ${march} ]]; then
	echo "-march: ${march[@]}"
fi
if [[ ${mcpu} ]]; then
	echo "-mcpu: ${mcpu[@]}"
fi
if [[ ${mtune} ]]; then
	echo "-mtune: ${mtune[@]}"
fi
