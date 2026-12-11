#!/bin/bash
set -e

FILES=( *.pdf )

if [[ -z ${FILES} ]]; then
	echo >&2 "ERROR: not found any PDF in this directory"
	exit 1
fi

for F in "${FILES[@]}"
do
	echo "========== ${F}"
	dir=${F%.*}
	mkdir "${dir}"
	pdftoppm -png "${F}" "${dir}/image"
done
