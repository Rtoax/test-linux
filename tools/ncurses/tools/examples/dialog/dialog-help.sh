#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../../tools/lib-plotcake.sh

echo 1 2 3 | ${PLOTCAKE} \
	--title "Dialog Help&Legend" \
	--axis-curve-type utf8-line \
	--draw utf8-line --draw utf8-line --draw utf8-line \
	--win-border utf8 \
	--x-index \
	--disable-show-loads \
	--disable-show-footer
