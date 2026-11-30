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

			x1 = 16 * sin(t)^3;
			y1 = 13*cos(t) - 5*cos(2*t) - 2*cos(3*t) - cos(4*t);

			x2 = x1 / 5 * 4 + 20;
			y2 = y1 / 5 * 4 - 4;

			printf "(%.6f, %.6f) (%.6f, %.6f)\n", x1, y1, x2, y2;
		}'
	sleep 0.01
done | ${PLOTCAKE} --title "I love you!!" \
	--draw unicode-heart-dot --color red --legend 'Rong Tao' \
	--draw unicode-heart-dot --color red --legend 'Xue Yuehua' \
	--axis-curve-type empty \
	-o heart --x-index "${@}"
