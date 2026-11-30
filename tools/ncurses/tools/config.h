// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#pragma once

#define MY_VERSION "v1.13.5"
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

/* "─" */
#define U2500_A "\xE2\x94\x80" /* utf8 */
#define U2500_AW L"\u2500" /* utf16 */

/* "│" */
#define U2502_A "\xE2\x94\x82" /* utf8 */
#define U2502_AW L"\u2502" /* utf16 */

/* "┌" */
#define U250C_A "\xE2\x94\x8C" /* utf8 */
#define U250C_AW L"\u250C" /* utf16 */

/* "┐" */
#define U2510_A "\xE2\x94\x90" /* utf8 */
#define U2510_AW L"\u2510" /* utf16 */

/* "└" */
#define U2514_A "\xE2\x94\x94" /* utf8 */
#define U2514_AW L"\u2514" /* utf16 */

/* "┘" */
#define U2518_A "\xE2\x94\x98" /* utf8 */
#define U2518_AW L"\u2518" /* utf16 */

/* "↑" */
#define U2191_A "\xE2\x86\x91" /* utf8 */
#define U2191_AW L"\u2191" /* utf16 */

/* "↓" */
#define U2193_A "\xE2\x86\x93" /* utf8 */
#define U2193_AW L"\u2193" /* utf16 */

/* "→" */
#define U2192_A "\xE2\x86\x92" /* utf8 */
#define U2192_AW L"\u2192" /* utf16 */

/* "▪" */
#define U25AA_A "\xE2\x96\xAA" /* utf8 */
#define U25AA_AW L"\u25AA" /* utf16 */

/* "━" */
#define U2501_A "\xE2\x94\x81" /* utf8 */
#define U2501_AW L"\u2501" /* utf16 */

/* "┃" */
#define U2503_A "\xE2\x94\x83" /* utf8 */
#define U2503_AW L"\u2503" /* utf16 */

/* "┏" */
#define U250F_A "\xE2\x94\x8F" /* utf8 */
#define U250F_AW L"\u250F" /* utf16 */

/* "┓" */
#define U2513_A "\xE2\x94\x93" /* utf8 */
#define U2513_AW L"\u2513" /* utf16 */

/* "┗" */
#define U2517_A "\xE2\x94\x97" /* utf8 */
#define U2517_AW L"\u2517" /* utf16 */

/* "┛" */
#define U251B_A "\xE2\x94\x9B" /* utf8 */
#define U251B_AW L"\u251B" /* utf16 */

/* "▲" */
#define U25B2_A "\xE2\x96\xB2" /* utf8 */
#define U25B2_AW L"\u25B2" /* utf16 */

/* "▼" */
#define U25BC_A "\xE2\x96\xBC" /* utf8 */
#define U25BC_AW L"\u25BC" /* utf16 */

/* "►" */
#define U25BA_A "\xE2\x96\xBA" /* utf8 */
#define U25BA_AW L"\u25BA" /* utf16 */

/* "◄" */
#define U25C4_A "\xE2\x97\x84" /* utf8 */
#define U25C4_AW L"\u25C4" /* utf16 */

/* "■" */
#define U25A0_A "\xE2\x96\xA0" /* utf8 */
#define U25A0_AW L"\u25A0" /* utf16 */

/* "▀" */
#define U2580_A "\xE2\x96\x80" /* utf8 */
#define U2580_AW L"\u2580" /* utf16 */

/* "▄" */
#define U2584_A "\xE2\x96\x84" /* utf8 */
#define U2584_AW L"\u2584" /* utf16 */

/* "█" */
#define U2588_A "\xE2\x96\x88" /* utf8 */
#define U2588_AW L"\u2588" /* utf16 */

/* "♥" */
#define U2665_A "\xE2\x99\xA5" /* utf8 */
#define U2665_AW L"\u2665" /* utf16 */
