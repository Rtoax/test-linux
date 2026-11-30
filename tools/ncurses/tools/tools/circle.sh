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

			theta = 2 * pi * i / 180

			x = cos(theta)
			y = sin(theta)

			x1 = x * r1
			y1 = y * r1

			x2 = x * r2
			y2 = y * r2

			printf "(%.6f, %.6f) (%.6f, %.6f)\n", x1, y1, x2, y2;
		}'
	sleep 0.01
done | ${PLOTCAKE} --title "Circles" \
	--draw unicode-triangle-dot --color red --legend 'R=50' \
	--draw unicode-white-square-dot --color green --legend 'R=100' \
	--axis-curve-type empty \
	-o circle "${@}"
