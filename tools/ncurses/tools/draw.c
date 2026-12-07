// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#include <errno.h>
#include <malloc.h>
#include <string.h>
#include "config.h"
#include "compat.h"
#include "plot.h"
#include "line.h"
#include "unicode.h"

#define WCH(utf16)                                           \
	({                                                   \
		cchar_t ___wch;                              \
		setcchar(&___wch, utf16, A_NORMAL, 0, NULL); \
		___wch;                                      \
	})

#define DRAW_DOT_TMPL_UNICODE(Name, Handle, utf8, utf16)                        \
	static void unicode_##Handle##_dot(const struct plot *p, WINDOW *win,   \
					   int y, int x)                        \
	{                                                                       \
		mvwprintw(win, y, x, utf8);                                     \
	}                                                                       \
                                                                                \
	static void unicode_##Handle##_dot_vertical(                            \
		const struct plot *p, WINDOW *win, int y, int x, int n)         \
	{                                                                       \
		cchar_t wch = WCH(utf16);                                       \
		mvwvline_set(win, y, x, &wch, n);                               \
	}                                                                       \
                                                                                \
	static void unicode_##Handle##_dot_horizon(                             \
		const struct plot *p, WINDOW *win, int y, int x, int n)         \
	{                                                                       \
		for (int i = 0; i < n; i++)                                     \
			mvwprintw(win, y, x + i, utf8);                         \
	}                                                                       \
                                                                                \
	static const struct draw_operations unicode_##Handle##_dot_draw_ops = { \
		.name = "unicode-" #Name "-dot",                                \
		.horizon = unicode_##Handle##_dot_horizon,                      \
		.vertical = unicode_##Handle##_dot_vertical,                    \
		.ulcorner = unicode_##Handle##_dot,                             \
		.llcorner = unicode_##Handle##_dot,                             \
		.urcorner = unicode_##Handle##_dot,                             \
		.lrcorner = unicode_##Handle##_dot,                             \
		.uarrow = unicode_##Handle##_dot,                               \
		.darrow = unicode_##Handle##_dot,                               \
		.rarrow = unicode_##Handle##_dot,                               \
		.point = unicode_##Handle##_dot,                                \
	}

static enum draw_ops_type_enum *draws = NULL;
static int nr_draws = 0;
static int idx_draw = -1;

static void nothing(const struct plot *p, WINDOW *win, int y, int x)
{
}

static void nothing_v(const struct plot *p, WINDOW *win, int y, int x, int n)
{
}

static void nothing_h(const struct plot *p, WINDOW *win, int y, int x, int n)
{
}

static void unicode_bold_horizon(const struct plot *p, WINDOW *win, int y,
				 int x, int n)
{
	for (int i = 0; i < n; i++)
		mvwprintw(win, y, x + i, U2501_A);
}

static void unicode_bold_uarrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U25B2_A);
}

static void unicode_bold_darrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U25BC_A);
}

static void unicode_bold_rarrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U25BA_A);
}

static void unicode_bold_point(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U25A0_A);
}

static void unicode_horizon(const struct plot *p, WINDOW *win, int y, int x,
			    int n)
{
	for (int i = 0; i < n; i++)
		mvwprintw(win, y, x + i, U2500_A);
}

static void unicode_bold_horizon_dashed_line(const struct plot *p, WINDOW *win,
					     int y, int x, int n)
{
	for (int i = 0; i < n; i++) {
		if ((x + i) % 2)
			mvwprintw(win, y, x + i, U2501_A);
	}
}

static void unicode_horizon_dashed_line(const struct plot *p, WINDOW *win,
					int y, int x, int n)
{
	for (int i = 0; i < n; i++) {
		if ((x + i) % 2)
			mvwprintw(win, y, x + i, U2500_A);
	}
}

static void unicode_uarrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U2191_A);
}

static void unicode_darrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U2193_A);
}

static void unicode_rarrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U2192_A);
}

static void unicode_point(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U25AA_A);
}

static void unicode_bold_vertical(const struct plot *p, WINDOW *win, int y,
				  int x, int n)
{
	cchar_t wch = WCH(U2503_AW);
	mvwvline_set(win, y, x, &wch, n);
}

static void unicode_vertical(const struct plot *p, WINDOW *win, int y, int x,
			     int n)
{
	cchar_t wch = WCH(U2502_AW);
	mvwvline_set(win, y, x, &wch, n);
}

static void unicode_bold_vertical_dashed_line(const struct plot *p, WINDOW *win,
					      int y, int x, int n)
{
	cchar_t wch = WCH(U2503_AW);
	for (int i = 0; i < n; i += 2)
		mvwvline_set(win, y + i, x, &wch, 1);
}

static void unicode_vertical_dashed_line(const struct plot *p, WINDOW *win,
					 int y, int x, int n)
{
	cchar_t wch = WCH(U2502_AW);
	for (int i = 0; i < n; i += 2)
		mvwvline_set(win, y + i, x, &wch, 1);
}

static void unicode_bold_ulcorner(const struct plot *p, WINDOW *win, int y,
				  int x)
{
	mvwprintw(win, y, x, U250F_A);
}

static void unicode_ulcorner(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U250C_A);
}

static void unicode_bold_llcorner(const struct plot *p, WINDOW *win, int y,
				  int x)
{
	mvwprintw(win, y, x, U2517_A);
}

static void unicode_llcorner(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U2514_A);
}

static void unicode_bold_urcorner(const struct plot *p, WINDOW *win, int y,
				  int x)
{
	mvwprintw(win, y, x, U2513_A);
}

static void unicode_urcorner(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U2510_A);
}

static void unicode_bold_lrcorner(const struct plot *p, WINDOW *win, int y,
				  int x)
{
	mvwprintw(win, y, x, U251B_A);
}

static void unicode_lrcorner(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, U2518_A);
}

static void unicode_boldbold_horizon(const struct plot *p, WINDOW *win, int y,
				     int x, int n)
{
	for (int i = 0; i < n; i++)
		mvwprintw(win, y, x + i, U2584_A);
}

static void unicode_boldbold_vertical(const struct plot *p, WINDOW *win, int y,
				      int x, int n)
{
	cchar_t wch = WCH(U2588_AW);
	mvwvline_set(win, y, x, &wch, n);
}

static void unicode_boldbold_corner1(const struct plot *p, WINDOW *win, int y,
				     int x)
{
	mvwprintw(win, y, x, U2584_A);
}

static void unicode_boldbold_corner2(const struct plot *p, WINDOW *win, int y,
				     int x)
{
	cchar_t wch = WCH(U2588_AW);
	mvwvline_set(win, y, x, &wch, 1);
}

static void unicode_area_chart_horizon(const struct plot *p, WINDOW *win, int y,
				       int x, int n)
{
	cchar_t wch = WCH(U2588_AW);
	int _nx, ny;

	if (p->vertical_plotting) {
		return;
	}

	/**
	 * If it is not the main window, the length should correspond to the
	 * size of 'win' rather than the size of the plot.
	 */
	if (p->win != win) {
		getmaxyx(win, ny, _nx);
		ny -= y + 1;
		(void)_nx;
	} else
		ny = p->bnd.top + p->plotheight - y;

	for (int ix = 0; ix < n; ix++)
		mvwvline_set(win, y, x + ix, &wch, ny);
}

static void unicode_area_chart_vertical(const struct plot *p, WINDOW *win,
					int y, int x, int n)
{
	cchar_t wch = WCH(U2588_AW);
	int nx, _ny;

	if (!p->vertical_plotting) {
		return;
	}

	/**
	 * If it is not the main window, the length should correspond to the
	 * size of 'win' rather than the size of the plot.
	 */
	if (p->win != win) {
		getmaxyx(win, _ny, nx);
		nx -= x + 1;
		(void)_ny;
	} else
		nx = x - p->bnd.bottom - 1;

	for (int iy = 0; iy < n; iy++)
		mvwhline_set(win, y + iy, p->bnd.bottom + 1, &wch, nx);
}

/**
 * UTF-8
 */
static void __utf8_horizon(const struct plot *p, WINDOW *win, int y, int x,
			   int n, char *s)
{
	for (int i = 0; i < n; i++)
		mvwprintw(win, y, x + i, "%s", s);
}

static void utf8_horizon(const struct plot *p, WINDOW *win, int y, int x, int n)
{
	__utf8_horizon(p, win, y, x, n, "-");
}

static void utf8_horizon_dot(const struct plot *p, WINDOW *win, int y, int x,
			     int n)
{
	__utf8_horizon(p, win, y, x, n, ".");
}

static void utf8_horizon_plus_dot(const struct plot *p, WINDOW *win, int y,
				  int x, int n)
{
	__utf8_horizon(p, win, y, x, n, "+");
}

static void utf8_horizon_star_dot(const struct plot *p, WINDOW *win, int y,
				  int x, int n)
{
	__utf8_horizon(p, win, y, x, n, "*");
}

static void __utf8_vertical(const struct plot *p, WINDOW *win, int y, int x,
			    int n, char ch)
{
	mvwvline(win, y, x, ch, n);
}

static void utf8_vertical(const struct plot *p, WINDOW *win, int y, int x,
			  int n)
{
	__utf8_vertical(p, win, y, x, n, '|');
}

static void utf8_vertical_dot(const struct plot *p, WINDOW *win, int y, int x,
			      int n)
{
	__utf8_vertical(p, win, y, x, n, '.');
}

static void utf8_vertical_plus_dot(const struct plot *p, WINDOW *win, int y,
				   int x, int n)
{
	__utf8_vertical(p, win, y, x, n, '+');
}

static void utf8_vertical_star_dot(const struct plot *p, WINDOW *win, int y,
				   int x, int n)
{
	__utf8_vertical(p, win, y, x, n, '*');
}

static void utf8_cross(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, "+");
}

static void utf8_uarrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, "^");
}

static void utf8_darrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, "`");
}

static void utf8_rarrow(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, ">");
}

static void utf8_dot(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, ".");
}

static void utf8_plus_dot(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, "+");
}

static void utf8_star_dot(const struct plot *p, WINDOW *win, int y, int x)
{
	mvwprintw(win, y, x, "*");
}

/**
 * Line operations
 */

static const struct draw_operations unicode_boldbold_line_draw_ops = {
	.name = "unicode-boldbold-line",
	.horizon = unicode_boldbold_horizon,
	.vertical = unicode_boldbold_vertical,
	.ulcorner = unicode_boldbold_corner1,
	.llcorner = unicode_boldbold_corner2,
	.urcorner = unicode_boldbold_corner1,
	.lrcorner = unicode_boldbold_corner2,
	.uarrow = unicode_bold_uarrow,
	.darrow = unicode_bold_darrow,
	.rarrow = unicode_bold_rarrow,
	.point = unicode_bold_point,
};

static const struct draw_operations unicode_bold_line_draw_ops = {
	.name = "unicode-bold-line",
	.horizon = unicode_bold_horizon,
	.vertical = unicode_bold_vertical,
	.ulcorner = unicode_bold_ulcorner,
	.llcorner = unicode_bold_llcorner,
	.urcorner = unicode_bold_urcorner,
	.lrcorner = unicode_bold_lrcorner,
	.uarrow = unicode_bold_uarrow,
	.darrow = unicode_bold_darrow,
	.rarrow = unicode_bold_rarrow,
	.point = unicode_bold_point,
};

static const struct draw_operations unicode_bold_dashed_draw_ops = {
	.name = "unicode-bold-dashed",
	.horizon = unicode_bold_horizon_dashed_line,
	.vertical = unicode_bold_vertical_dashed_line,
	.ulcorner = unicode_bold_ulcorner,
	.llcorner = unicode_bold_llcorner,
	.urcorner = unicode_bold_urcorner,
	.lrcorner = unicode_bold_lrcorner,
	.uarrow = unicode_bold_uarrow,
	.darrow = unicode_bold_darrow,
	.rarrow = unicode_bold_rarrow,
	.point = unicode_bold_point,
};

static const struct draw_operations unicode_thin_line_draw_ops = {
	.name = "unicode-thin-line",
	.horizon = unicode_horizon,
	.vertical = unicode_vertical,
	.ulcorner = unicode_ulcorner,
	.llcorner = unicode_llcorner,
	.urcorner = unicode_urcorner,
	.lrcorner = unicode_lrcorner,
	.uarrow = unicode_uarrow,
	.darrow = unicode_darrow,
	.rarrow = unicode_rarrow,
	.point = unicode_point,
};

static const struct draw_operations unicode_line_dashed_draw_ops = {
	.name = "unicode-thin-dashed",
	.horizon = unicode_horizon_dashed_line,
	.vertical = unicode_vertical_dashed_line,
	.ulcorner = unicode_ulcorner,
	.llcorner = unicode_llcorner,
	.urcorner = unicode_urcorner,
	.lrcorner = unicode_lrcorner,
	.uarrow = unicode_uarrow,
	.darrow = unicode_darrow,
	.rarrow = unicode_rarrow,
	.point = unicode_point,
};

static const struct draw_operations unicode_area_chart_ops = {
	.name = "unicode-area-chart",
	.horizon = unicode_area_chart_horizon,
	.vertical = unicode_area_chart_vertical,
	.ulcorner = nothing,
	.llcorner = nothing,
	.urcorner = nothing,
	.lrcorner = nothing,
	.uarrow = nothing,
	.darrow = nothing,
	.rarrow = nothing,
	.point = unicode_point,
};

static const struct draw_operations utf8_line_draw_ops = {
	.name = "utf8-line",
	.horizon = utf8_horizon,
	.vertical = utf8_vertical,
	.ulcorner = utf8_cross,
	.llcorner = utf8_cross,
	.urcorner = utf8_cross,
	.lrcorner = utf8_cross,
	.uarrow = utf8_uarrow,
	.darrow = utf8_darrow,
	.rarrow = utf8_rarrow,
	.point = utf8_dot,
};

static const struct draw_operations utf8_dot_draw_ops = {
	.name = "utf8-dot",
	.horizon = utf8_horizon_dot,
	.vertical = utf8_vertical_dot,
	.ulcorner = utf8_dot,
	.llcorner = utf8_dot,
	.urcorner = utf8_dot,
	.lrcorner = utf8_dot,
	.uarrow = utf8_dot,
	.darrow = utf8_dot,
	.rarrow = utf8_dot,
	.point = utf8_dot,
};

static const struct draw_operations utf8_plus_dot_draw_ops = {
	.name = "utf8-plus-dot",
	.horizon = utf8_horizon_plus_dot,
	.vertical = utf8_vertical_plus_dot,
	.ulcorner = utf8_plus_dot,
	.llcorner = utf8_star_dot,
	.urcorner = utf8_star_dot,
	.lrcorner = utf8_star_dot,
	.uarrow = utf8_star_dot,
	.darrow = utf8_star_dot,
	.rarrow = utf8_star_dot,
	.point = utf8_star_dot,
};

static const struct draw_operations utf8_star_dot_draw_ops = {
	.name = "utf8-star-dot",
	.horizon = utf8_horizon_star_dot,
	.vertical = utf8_vertical_star_dot,
	.ulcorner = utf8_star_dot,
	.llcorner = utf8_star_dot,
	.urcorner = utf8_star_dot,
	.lrcorner = utf8_star_dot,
	.uarrow = utf8_star_dot,
	.darrow = utf8_star_dot,
	.rarrow = utf8_star_dot,
	.point = utf8_star_dot,
};

static const struct draw_operations empty_draw_ops = {
	.name = "empty",
	.horizon = nothing_h,
	.vertical = nothing_v,
	.ulcorner = nothing,
	.llcorner = nothing,
	.urcorner = nothing,
	.lrcorner = nothing,
	.uarrow = nothing,
	.darrow = nothing,
	.rarrow = nothing,
	.point = nothing,
};

// clang-format off
DRAW_DOT_TMPL_UNICODE(white-heart, white_heart, U2661_A, U2661_AW);
DRAW_DOT_TMPL_UNICODE(heart, heart, U2665_A, U2665_AW);
DRAW_DOT_TMPL_UNICODE(heavy-heart, heavy_heart, U2764_A, U2764_AW);
DRAW_DOT_TMPL_UNICODE(star, star, U2605_A, U2605_AW);
DRAW_DOT_TMPL_UNICODE(small-square, small_square, U25A0_A, U25A0_AW);
DRAW_DOT_TMPL_UNICODE(white-small-square, white_small_square, U25AB_A,
		      U25AB_AW);
DRAW_DOT_TMPL_UNICODE(square, square, U25A0_A, U25A0_AW);
DRAW_DOT_TMPL_UNICODE(white-square, white_square, U25A1_A, U25A1_AW);
DRAW_DOT_TMPL_UNICODE(triangle, triangle, U25B2_A, U25B2_AW);
DRAW_DOT_TMPL_UNICODE(white-triangle, white_triangle, U25B3_A, U25B3_AW);
DRAW_DOT_TMPL_UNICODE(small-triangle, small_triangle, U25B4_A, U25B4_AW);
DRAW_DOT_TMPL_UNICODE(white-small-triangle, white_small_triangle, U25B5_A,
		      U25B5_AW);
DRAW_DOT_TMPL_UNICODE(circle, circle, U25CF_A, U25CF_AW);
DRAW_DOT_TMPL_UNICODE(white-circle, white_circle, U25CB_A, U25CB_AW);
DRAW_DOT_TMPL_UNICODE(concentric-circles, concentric_circles, U25CE_A,
		      U25CE_AW);
DRAW_DOT_TMPL_UNICODE(dotted-circle, dotted_circle, U25CC_A, U25CC_AW);
DRAW_DOT_TMPL_UNICODE(large-circle, large_circle, U25EF_A, U25EF_AW);
DRAW_DOT_TMPL_UNICODE(diamond, diamond, U25C6_A, U25C6_AW);
DRAW_DOT_TMPL_UNICODE(white-diamond, white_diamond, U25C7_A, U25C7_AW);
DRAW_DOT_TMPL_UNICODE(white-diamond-containing-small-diamond,
		      white_diamond_containing_small_diamond, U25C8_A,
		      U25C8_AW);
DRAW_DOT_TMPL_UNICODE(fisheye, fisheye, U25C9_A, U25C9_AW);
DRAW_DOT_TMPL_UNICODE(lozenge, lozenge, U25CA_A, U25CA_AW);
DRAW_DOT_TMPL_UNICODE(diamond-minus-white-x, diamond_minus_white_x, U2756_A,
		      U2756_AW);
// clang-format on

static const struct draw_operations *draw_ops[DRAW_OPS_MAX] = {
	[DRAW_OPS_UNICODE_BOLD_LINE] = &unicode_bold_line_draw_ops,
	[DRAW_OPS_UNICODE_BOLD_LINE_DASHED] = &unicode_bold_dashed_draw_ops,
	[DRAW_OPS_UNICODE_BOLDBOLD_LINE] = &unicode_boldbold_line_draw_ops,
	[DRAW_OPS_UNICODE_THIN_LINE] = &unicode_thin_line_draw_ops,
	[DRAW_OPS_UNICODE_THIN_LINE_DASHED] = &unicode_line_dashed_draw_ops,
	[DRAW_OPS_UNICODE_AREA_CHART] = &unicode_area_chart_ops,
	[DRAW_OPS_UNICODE_HEART_DOT] = &unicode_heart_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_HEART_DOT] = &unicode_white_heart_dot_draw_ops,
	[DRAW_OPS_UNICODE_HEAVY_HEART_DOT] = &unicode_heavy_heart_dot_draw_ops,
	[DRAW_OPS_UNICODE_STAR_DOT] = &unicode_star_dot_draw_ops,
	[DRAW_OPS_UNICODE_SMALL_SQUARE_DOT] =
		&unicode_small_square_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_SMALL_SQUARE_DOT] =
		&unicode_white_small_square_dot_draw_ops,
	[DRAW_OPS_UNICODE_SQUARE_DOT] = &unicode_square_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_SQUARE_DOT] =
		&unicode_white_square_dot_draw_ops,
	[DRAW_OPS_UNICODE_TRANGLE_DOT] = &unicode_triangle_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_TRANGLE_DOT] =
		&unicode_white_triangle_dot_draw_ops,
	[DRAW_OPS_UNICODE_SMALL_TRANGLE_DOT] =
		&unicode_small_triangle_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_SMALL_TRANGLE_DOT] =
		&unicode_white_small_triangle_dot_draw_ops,
	[DRAW_OPS_UNICODE_CIRCLR_DOT] = &unicode_circle_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_CIRCLR_DOT] =
		&unicode_white_circle_dot_draw_ops,
	[DRAW_OPS_UNICODE_CONCENTRIC_CIRCLES_DOT] =
		&unicode_concentric_circles_dot_draw_ops,
	[DRAW_OPS_UNICODE_DOTTED_CIRCLR_DOT] =
		&unicode_dotted_circle_dot_draw_ops,
	[DRAW_OPS_UNICODE_LARGE_CIRCLR_DOT] =
		&unicode_large_circle_dot_draw_ops,
	[DRAW_OPS_UNICODE_DIAMOND_DOT] = &unicode_diamond_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_DIAMOND_DOT] =
		&unicode_white_diamond_dot_draw_ops,
	[DRAW_OPS_UNICODE_WHITE_DIAMOND_CONTAINING_SMALL_DIAMOND_DOT] =
		&unicode_white_diamond_containing_small_diamond_dot_draw_ops,
	[DRAW_OPS_UNICODE_FISHEYE_DOT] = &unicode_fisheye_dot_draw_ops,
	[DRAW_OPS_UNICODE_LOZENGE_DOT] = &unicode_lozenge_dot_draw_ops,
	[DRAW_OPS_UNICODE_DIAMOND_MINUS_WHITE_X_DOT] =
		&unicode_diamond_minus_white_x_dot_draw_ops,

	[DRAW_OPS_UTF8_LINE] = &utf8_line_draw_ops,
	[DRAW_OPS_UTF8_DOT] = &utf8_dot_draw_ops,
	[DRAW_OPS_UTF8_PLUS_DOT] = &utf8_plus_dot_draw_ops,
	[DRAW_OPS_UTF8_STAR_DOT] = &utf8_star_dot_draw_ops,
	[DRAW_OPS_EMPTY] = &empty_draw_ops,
};

int draw_ops_print_names(FILE *fp)
{
	for (int i = DRAW_OPS_DEFAULT; i < DRAW_OPS_MAX; i++) {
		fprintf(fp, "\t%s\n", draw_ops[i]->name);
	}
	return 0;
}

bool draw_ops_has_name(const char *name)
{
	for (int i = DRAW_OPS_DEFAULT; i < DRAW_OPS_MAX; i++)
		if (!strcmp(draw_ops[i]->name, name))
			return true;
	/**
	 * print error to stderr, hint to stdout.
	 */
	fprintf(stderr, "ERROR: not support line type '%s', please use:\n",
		name);
	draw_ops_print_names(stdout);
	return false;
}

enum draw_ops_type_enum draw_ops_name2type(const char *name)
{
	for (int i = DRAW_OPS_DEFAULT; i < DRAW_OPS_MAX; i++)
		if (!strcmp(draw_ops[i]->name, name))
			return i;
	return DRAW_OPS_DEFAULT;
}

const struct draw_operations *draw_ops_type2ops(enum draw_ops_type_enum t)
{
	if (t < DRAW_OPS_DEFAULT || t >= DRAW_OPS_MAX)
		t = DRAW_OPS_DEFAULT;
	return draw_ops[t];
}

const struct draw_operations *draw_ops_name2ops(const char *name)
{
	return draw_ops_type2ops(draw_ops_name2type(name));
}

const char *draw_ops_type2name(enum draw_ops_type_enum t)
{
	return draw_ops_type2ops(t)->name;
}

int enqueue_draw_ops(enum draw_ops_type_enum t)
{
	if (t >= DRAW_OPS_MAX || t < DRAW_OPS_DEFAULT)
		return -EINVAL;

	nr_draws++;
	draws = (enum draw_ops_type_enum *)realloc(
		draws, nr_draws * sizeof(enum draw_ops_type_enum));
	draws[nr_draws - 1] = t;
	return 0;
}

int get_nr_draw_ops(void)
{
	return nr_draws;
}

enum draw_ops_type_enum dequeue_draw_ops(void)
{
	if (nr_draws <= 0 || idx_draw >= nr_draws - 1)
		return DRAW_OPS_DEFAULT;
	return draws[++idx_draw];
}

void reset_draw_ops_queue(void)
{
	idx_draw = -1;
}
