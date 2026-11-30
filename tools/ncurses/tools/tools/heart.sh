#!/bin/bash
# display the Trigonometric Functions
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/lib-plotcake.sh

cols=$(tput cols)
i_interval=$(( 360 / cols + 1 ))

for ((i = 0; i < 360; i++))
do
	awk -v i=${i} '
		BEGIN {
			pi = atan2(0, -1);
			t = 2 * pi * i / 360;
			x = 16 * sin(t)^3;
			y = 13*cos(t) - 5*cos(2*t) - 2*cos(3*t) - cos(4*t);
			printf "(%.6f, %.6f)\n", x, y;
		}'
	sleep 0.01
done | ${PLOTCAKE} --title "I love you!!" \
	--draw unicode-heart-dot --color red \
	--axis-curve-type empty \
	--legend 'Heart 1' \
	-o heart --x-index "${@}"
