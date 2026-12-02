#!/bin/bash
set -e
echo '(1,1)(2,2)' | ${PLOTCAKE} \
	--title "TTTTTTTTT" \
	--xlabel "XXX" \
	--ylabel "YYY" \
	--axis-curve-type utf8-line --draw utf8-dot --draw utf8-dot \
	--disable-show-loads \
	--disable-show-footer
