#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/../tools/lib-plotcake.sh

echo '1 2' | ${PLOTCAKE} \
	--legend "LLL1" \
	--legend "LLL2" \
	--axis-curve-type utf8-line --draw utf8-dot --draw utf8-dot \
	--disable-show-loads \
	--disable-show-footer
