// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#pragma once
#include <stdio.h>
#include "config.h"
#include "compat.h"

enum draw_ops_type_enum {
	DRAW_OPS_DEFAULT = 0,
	DRAW_OPS_UNICODE_BOLD_LINE = DRAW_OPS_DEFAULT,
	DRAW_OPS_UNICODE_BOLD_LINE_DASHED,
	DRAW_OPS_UNICODE_BOLDBOLD_LINE,
	DRAW_OPS_UNICODE_THIN_LINE,
	DRAW_OPS_UNICODE_THIN_LINE_DASHED,
	DRAW_OPS_UNICODE_AREA_CHART,
	DRAW_OPS_UNICODE_HEART_DOT,
	DRAW_OPS_UNICODE_WHITE_HEART_DOT,
	DRAW_OPS_UNICODE_HEAVY_HEART_DOT,
	DRAW_OPS_UNICODE_STAR_DOT,
	DRAW_OPS_UNICODE_SMALL_SQUARE_DOT,
	DRAW_OPS_UNICODE_WHITE_SMALL_SQUARE_DOT,
	DRAW_OPS_UNICODE_SQUARE_DOT,
	DRAW_OPS_UNICODE_WHITE_SQUARE_DOT,
	DRAW_OPS_UNICODE_TRANGLE_DOT,
	DRAW_OPS_UNICODE_WHITE_TRANGLE_DOT,
	DRAW_OPS_UNICODE_SMALL_TRANGLE_DOT,
	DRAW_OPS_UNICODE_WHITE_SMALL_TRANGLE_DOT,
	DRAW_OPS_UNICODE_CIRCLR_DOT,
	DRAW_OPS_UNICODE_WHITE_CIRCLR_DOT,
	DRAW_OPS_UNICODE_CONCENTRIC_CIRCLES_DOT,
	DRAW_OPS_UNICODE_DOTTED_CIRCLR_DOT,
	DRAW_OPS_UNICODE_LARGE_CIRCLR_DOT,
	DRAW_OPS_UNICODE_DIAMOND_DOT,
	DRAW_OPS_UNICODE_WHITE_DIAMOND_DOT,
	DRAW_OPS_UNICODE_WHITE_DIAMOND_CONTAINING_SMALL_DIAMOND_DOT,
	DRAW_OPS_UNICODE_FISHEYE_DOT,
	DRAW_OPS_UNICODE_LOZENGE_DOT,
	DRAW_OPS_UNICODE_DIAMOND_MINUS_WHITE_X_DOT,
	DRAW_OPS_UTF8_LINE,
	DRAW_OPS_UTF8_DOT,
	DRAW_OPS_UTF8_PLUS_DOT,
	DRAW_OPS_UTF8_STAR_DOT,
	DRAW_OPS_EMPTY,
	DRAW_OPS_MAX,
};

struct plot;

struct draw_operations {
	const char name[64];
	void (*horizon)(const struct plot *p, WINDOW *win, int y, int x, int n);
	void (*vertical)(const struct plot *p, WINDOW *win, int y, int x,
			 int n);
	/* upper left corner */
	void (*ulcorner)(const struct plot *p, WINDOW *win, int y, int x);
	/* lower left corner */
	void (*llcorner)(const struct plot *p, WINDOW *win, int y, int x);
	/* upper right corner */
	void (*urcorner)(const struct plot *p, WINDOW *win, int y, int x);
	/* lower right corner */
	void (*lrcorner)(const struct plot *p, WINDOW *win, int y, int x);
	/* up arrow */
	void (*uarrow)(const struct plot *p, WINDOW *win, int y, int x);
	/* down arrow */
	void (*darrow)(const struct plot *p, WINDOW *win, int y, int x);
	/* right arrow */
	void (*rarrow)(const struct plot *p, WINDOW *win, int y, int x);
	/* dot point */
	void (*point)(const struct plot *p, WINDOW *win, int y, int x);
};

int draw_ops_print_names(FILE *fp);
bool draw_ops_has_name(const char *name);
enum draw_ops_type_enum draw_ops_name2type(const char *name);
const struct draw_operations *draw_ops_type2ops(enum draw_ops_type_enum t);
const struct draw_operations *draw_ops_name2ops(const char *name);
const char *draw_ops_type2name(enum draw_ops_type_enum t);

int enqueue_draw_ops(enum draw_ops_type_enum t);
enum draw_ops_type_enum dequeue_draw_ops(void);
int get_nr_draw_ops(void);

void reset_draw_ops_queue(void);
