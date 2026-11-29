#!/bin/bash
set -e

awk -v n=2000 'BEGIN{
    pi = atan2(0, -1);
    for (i = 0; i <= n; i++) {
        t = 2*pi*i/n;
        x = 16*sin(t)^3;
        y = 13*cos(t) - 5*cos(2*t) - 2*cos(3*t) - cos(4*t);
        printf "%.6f %.6f\n", x, y;
    }
}'
