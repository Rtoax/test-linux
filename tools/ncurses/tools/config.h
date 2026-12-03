// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#pragma once

#define MY_VERSION "v1.16.4"
#define GIT_REPO "github.com/rtoax/plotcake"

#define KEY_HELP_h "'h': show the help info"
#define KEY_HELP_l "'l': show the label for each line"
#define KEY_HELP_q "'q': quit the plotcake"
#define KEY_HELP_r "'r': reset the ploting"
#define KEY_HELP_s "'s': enable/disable stacked line chart"
#define KEY_HELP_t "'t': change numerical scaling type for paint"
#define KEY_HELP_v "'v': turn on/off the verbose mode"
#define KEY_HELP_x "'x': switch x axis type"
#define KEY_HELP_ENTER "Enter: refresh plot"
#define KEY_HELP_UP "Up: uniform scaling up"
#define KEY_HELP_DOWN "Down: uniform scaling down"
#define KEY_HELP_LEFT "Left: curve shifts to the right"
#define KEY_HELP_RIGHT "Right: curve shifts to the left"

#define EXPIRED_USECS_SHIFT 60000000UL /* 60s, key left, right */
#define EXPIRED_USECS_HELP 1000000UL /* 1s, key h */
#define EXPIRED_USECS_LEGEND 1000000UL /* 1s, key l */
#define EXPIRED_USECS_WARNING 3000000UL /* 3s, warning dialog */

#define REPLACE_NEWLINE_CHAR_WITH '#'

#define ANSI_RED "\033[1;31m"
#define ANSI_GREEN "\033[1;32m"
#define ANSI_YELLOW "\033[1;33m"
#define ANSI_BLUE "\033[1;34m"

#define ANSI_BOLD "\033[1m"
#define ANSI_GRAY "\033[2m"

#define ANSI_RST "\033[m"

#define T_HLINE '-'
#define T_VLINE '|'
#define T_LLCR 'L'
#define T_LARR '<'
#define T_RARR '>'
#define T_UARR '^'
#define T_DARR '`'
#define T_POINT '.'

/**
 * _A for utf8, _AW for utf16
 */
#define U2191_AW L"\u2191" /* "↑" UPWARDS ARROW */
#define U2191_A "\xE2\x86\x91"

#define U2192_AW L"\u2192" /* "→" RIGHTWARDS ARROW */
#define U2192_A "\xE2\x86\x92"

#define U2193_AW L"\u2193" /* "↓" DOWNWARDS ARROW */
#define U2193_A "\xE2\x86\x93"

#define U2500_AW L"\u2500" /* "─" BOX DRAWINGS LIGHT HORIZONTAL */
#define U2500_A "\xE2\x94\x80"

#define U2501_AW L"\u2501" /* "━" BOX DRAWINGS HEAVY HORIZONTAL */
#define U2501_A "\xE2\x94\x81"

#define U2502_AW L"\u2502" /* "│" BOX DRAWINGS LIGHT VERTICAL */
#define U2502_A "\xE2\x94\x82"

#define U2503_AW L"\u2503" /* "┃" BOX DRAWINGS HEAVY VERTICAL */
#define U2503_A "\xE2\x94\x83"

#define U250C_AW L"\u250C" /* "┌" BOX DRAWINGS LIGHT DOWN AND RIGHT */
#define U250C_A "\xE2\x94\x8C"

#define U250F_AW L"\u250F" /* "┏" BOX DRAWINGS HEAVY DOWN AND RIGHT */
#define U250F_A "\xE2\x94\x8F"

#define U2510_AW L"\u2510" /* "┐" BOX DRAWINGS LIGHT DOWN AND LEFT */
#define U2510_A "\xE2\x94\x90"

#define U2513_AW L"\u2513" /* "┓" BOX DRAWINGS HEAVY DOWN AND LEFT */
#define U2513_A "\xE2\x94\x93"

#define U2514_AW L"\u2514" /* "└" BOX DRAWINGS LIGHT UP AND RIGHT */
#define U2514_A "\xE2\x94\x94"

#define U2517_AW L"\u2517" /* "┗" BOX DRAWINGS HEAVY UP AND RIGHT */
#define U2517_A "\xE2\x94\x97"

#define U2518_AW L"\u2518" /* "┘" BOX DRAWINGS LIGHT UP AND LEFT */
#define U2518_A "\xE2\x94\x98"

#define U251B_AW L"\u251B" /* "┛" BOX DRAWINGS HEAVY UP AND LEFT */
#define U251B_A "\xE2\x94\x9B"

#define U2580_AW L"\u2580" /* "▀" UPPER HALF BLOCK */
#define U2580_A "\xE2\x96\x80"

#define U2584_AW L"\u2584" /* "▄" LOWER HALF BLOCK */
#define U2584_A "\xE2\x96\x84"

#define U2588_AW L"\u2588" /* "█" FULL BLOCK */
#define U2588_A "\xE2\x96\x88"

#define U25A0_AW L"\u25A0" /* "■" BLACK SQUARE */
#define U25A0_A "\xE2\x96\xA0"

#define U25A1_AW L"\u25A1" /* "□" WHITE SQUARE */
#define U25A1_A "\xE2\x96\xA1"

#define U25A2_AW L"\u25A2" /* "▢" WHITE SQUARE WITH ROUNDED CORNERS */
#define U25A2_A "\xE2\x96\xA2"

#define U25A3_AW L"\u25A3" /* "▣" WHITE SQUARE CONTAINING BLACK SMALL SQUARE */
#define U25A3_A "\xE2\x96\xA3"

#define U25A4_AW L"\u25A4" /* "▤" SQUARE WITH HORIZONTAL FILL */
#define U25A4_A "\xE2\x96\xA4"

#define U25A5_AW L"\u25A5" /* "▥" SQUARE WITH VERTICAL FILL */
#define U25A5_A "\xE2\x96\xA5"

#define U25A6_AW L"\u25A6" /* "▦" SQUARE WITH ORTHOGONAL CROSSHATCH FILL */
#define U25A6_A "\xE2\x96\xA6"

#define U25A7_AW L"\u25A7" /* "▧" SQUARE WITH UPPER LEFT TO LOWER RIGHT FILL */
#define U25A7_A "\xE2\x96\xA7"

#define U25A8_AW L"\u25A8" /* "▨" SQUARE WITH UPPER RIGHT TO LOWER LEFT FILL */
#define U25A8_A "\xE2\x96\xA8"

#define U25A9_AW L"\u25A9" /* "▩" SQUARE WITH DIAGONAL CROSSHATCH FILL */
#define U25A9_A "\xE2\x96\xA9"

#define U25AA_AW L"\u25AA" /* "▪" BLACK SMALL SQUARE */
#define U25AA_A "\xE2\x96\xAA"

#define U25AB_AW L"\u25AB" /* "▫" WHITE SMALL SQUARE */
#define U25AB_A "\xE2\x96\xAB"

#define U25AC_AW L"\u25AC" /* "▬" BLACK RECTANGLE */
#define U25AC_A "\xE2\x96\xAC"

#define U25AD_AW L"\u25AD" /* "▭" WHITE RECTANGLE */
#define U25AD_A "\xE2\x96\xAD"

#define U25AE_AW L"\u25AE" /* "▮" BLACK VERTICAL RECTANGLE */
#define U25AE_A "\xE2\x96\xAE"

#define U25AF_AW L"\u25AF" /* "▯" WHITE VERTICAL RECTANGLE */
#define U25AF_A "\xE2\x96\xAF"

#define U25B0_AW L"\u25B0" /* "▰" BLACK PARALLELOGRAM */
#define U25B0_A "\xE2\x96\xB0"

#define U25B1_AW L"\u25B1" /* "▱" WHITE PARALLELOGRAM */
#define U25B1_A "\xE2\x96\xB1"

#define U25B2_AW L"\u25B2" /* "▲" BLACK UP-POINTING TRIANGLE */
#define U25B2_A "\xE2\x96\xB2"

#define U25B3_AW L"\u25B3" /* "△" WHITE UP-POINTING TRIANGLE */
#define U25B3_A "\xE2\x96\xB3"

#define U25B4_AW L"\u25B4" /* "▴" BLACK UP-POINTING SMALL TRIANGLE */
#define U25B4_A "\xE2\x96\xB4"

#define U25B5_AW L"\u25B5" /* "▵" WHITE UP-POINTING SMALL TRIANGLE */
#define U25B5_A "\xE2\x96\xB5"

#define U25BA_AW L"\u25BA" /* "►" BLACK RIGHT-POINTING POINTER */
#define U25BA_A "\xE2\x96\xBA"

#define U25BC_AW L"\u25BC" /* "▼" BLACK DOWN-POINTING TRIANGLE */
#define U25BC_A "\xE2\x96\xBC"

#define U25C4_AW L"\u25C4" /* "◄" BLACK LEFT-POINTING POINTER */
#define U25C4_A "\xE2\x97\x84"

#define U2605_AW L"\u2605" /* "★" BLACK STAR */
#define U2605_A "\xE2\x98\x85"

#define U2665_AW L"\u2665" /* "♥" BLACK HEART SUIT */
#define U2665_A "\xE2\x99\xA5"
