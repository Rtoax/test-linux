#!/bin/bash
# display the Circles
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/lib-plotcake.sh

for ((i = 0; i < 180; i++))
do
	awk -v i=${i} '
		BEGIN {
			pi = 3.1415926
			r1 = 50
			r2 = 100
			r3 = 150

			theta = 2 * pi * i / 180

			x = cos(theta)
			y = sin(theta)

			x1 = x * r1
			y1 = y * r1

			x2 = - x * r2
			y2 = y * r2

			x3 = - x * r3
			y3 = - y * r3

			printf "(%.6f, %.6f) (%.6f, %.6f) (%.6f, %.6f)\n", x1, y1, x2, y2, x3, y3;
		}'
	sleep 0.01
done | ${PLOTCAKE} --title "Circles" \
	--draw unicode-triangle-dot --color red --legend 'R=50' \
	--draw unicode-white-square-dot --color green --legend 'R=100' \
	--draw unicode-diamond-dot --color blue --legend 'R=150' \
	--axis-curve-type empty \
	-o circle "${@}"
