// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#include <assert.h>
#include <errno.h>
#include <ctype.h>
#include <float.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "file.h"
#include "plot.h"
#include "keyboard.h"
#include "utils.h"
#include "dialog.h"
#include "plotcake.h"
#include "color.h"
#include "log.h"
#include "stdin.h"
#include "loadavg.h"
#include "unicode.h"
#include "help.h"

static const char *verstring = GIT_REPO " " MY_VERSION;

static int __paint_help_win(struct plot *p, bool init);
static int __paint_legends_win(struct plot *p, bool init, bool reset);
static int __paint_warning_win(struct plot *p, bool init, bool reset);

static int restart_warning_dialog_timer(struct plot *p);
static int restart_legends_dialog_timer(struct plot *p);

static int win_dialog_timer_timeout_handler(long fd, int *reset_fd,
					    struct plot *p, struct dialog *d);
static void dialog_del_from_window(struct plot *p, struct dialog *d);
static void dialog_add_to_window(struct plot *p, struct dialog *d);

int plot_height(const struct plot *p)
{
	return p->vertical_plotting ? p->horizontal : p->vertical;
}

int plot_width(const struct plot *p)
{
	return p->vertical_plotting ? p->vertical : p->horizontal;
}

void plot_update_size(struct plot *p, bool init)
{
	if (init) {
		p->bnd.top = BND_TOP(p);
		p->bnd.bottom = BND_BOTTOM(p);
		p->bnd.left = BND_LEFT(p);
		p->bnd.right = BND_RIGHT(p);
	} else {
		/**
		 * Just use left and right to make sure y axis values and line
		 * names show correctly.
		 */
		p->bnd.left = p->bnd.left > p->bnd_prev_max.left ?
				      p->bnd.left :
				      p->bnd_prev_max.left;
		p->bnd.right = p->bnd.right > p->bnd_prev_max.right ?
				       p->bnd.right :
				       p->bnd_prev_max.right;
		p->bnd.top = p->bnd.top > p->bnd_prev_max.top ?
				     p->bnd.top :
				     p->bnd_prev_max.top;
		p->bnd.bottom = p->bnd.bottom > p->bnd_prev_max.bottom ?
					p->bnd.bottom :
					p->bnd_prev_max.bottom;
	}

	getmaxyx(p->win, p->vertical, p->horizontal);

	p->plotheight = plot_height(p) - p->bnd.bottom - p->bnd.top;
	p->plotwidth = plot_width(p) - p->bnd.left - p->bnd.right;

	/**
	 * When refreshing or modifying the drawing type, the boundary size may
	 * change. We need to reset the maximum value to avoid excessive blank
	 * space at the boundary.
	 */
	switch (p->kb->current_key) {
	case 'r':
	case 's':
	case 't': /* 't' need update non-vertical plotting mode */
	case 'x': /* 'x' need update in vertical plotting mode */
		p->bnd.top = p->bnd_prev_max.top;
		p->bnd.bottom = p->bnd_prev_max.bottom;
		p->bnd.left = p->bnd_prev_max.left;
		p->bnd.right = p->bnd_prev_max.right;
		p->need_redraw = true;
		break;
	}

	p->bnd_prev_max.top = BND_TOP(p);
	p->bnd_prev_max.bottom = BND_BOTTOM(p);
	p->bnd_prev_max.left = BND_LEFT(p);
	p->bnd_prev_max.right = BND_RIGHT(p);
}

int get_plot_value_heigh(const struct plot *p, double min, double max, double v)
{
	double span = .0f, diff = .0f;
	int ret;

	if (max == min || max == 0.0 || max < min) {
		diff = 0;
		span = 1;
	} else {
		diff = v - min;
		span = max - min;
	}

	int val = diff * (p->plotheight - 2) / span;

	if (p->vertical_plotting) {
		ret = p->bnd.bottom + 1 + val;
	} else {
		ret = p->plotheight + p->bnd.top - 1 - val;
	}

	return ret;
}

int get_plot_value_width(const struct plot *p, double min, double max, double v)
{
	double span = .0f, diff = .0f;
	int ret;

	if (max == min || max == 0.0 || max < min) {
		diff = 0;
		span = 1;
	} else {
		diff = v - min;
		span = max - min;
	}

	int val = diff * (p->plotwidth - 2) / span;

	if (p->vertical_plotting) {
		ret = p->bnd.left + 1 + val;
	} else {
		if (p->plot_type == PLOT_TYPE_LINE) {
			ret = p->plotwidth + p->bnd.right - 1 - val;
		} else if (p->plot_type == PLOT_TYPE_SCATTER) {
			ret = p->bnd.left + 1 + val;
		}
	}

	return ret;
}

bool enabled_stacked_line_chart(const struct plot *p)
{
	if (p->plot_type == PLOT_TYPE_LINE) {
		return p->__line.enable_stacked_line_chart;
	}
	return false;
}

void set_stacked_line_chart(struct plot *p, bool t)
{
	p->__line.enable_stacked_line_chart = t;
}

static void __draw_title(const struct plot *p)
{
	double loads[3];
	char loads_str[64];
	char buf[sizeof(p->title) + 128];
	int col = p->vertical_plotting ? plot_height(p) : plot_width(p);

	if (p->math_trans == MATH_TRANS_LOGARITHMIC)
		snprintf(buf, sizeof(buf), "%s (signed logarithmic)", p->title);
	else if (p->math_trans == MATH_TRANS_LOGARITHMIC10)
		snprintf(buf, sizeof(buf), "%s (base-10 signed logarithmic)",
			 p->title);
	else if (p->math_trans == MATH_TRANS_EXPONENTIAL)
		snprintf(buf, sizeof(buf), "%s (base-e exponential)", p->title);
	else if (p->math_trans == MATH_TRANS_DELTA &&
		 !enabled_stacked_line_chart(p))
		snprintf(buf, sizeof(buf), "%s (delta)", p->title);
	else
		snprintf(buf, sizeof(buf), "%s", p->title);

	if (enabled_stacked_line_chart(p)) {
		strncat(buf, "[stacked]", sizeof(buf) - strlen(buf) - 1);
	}

	/* plot title */
	wattron(p->win, getflavor(C_BLUE) | A_BOLD);
	mvaddstr(0, (col - strlen(buf)) / 2, buf);
	wattroff(p->win, getflavor(C_BLUE) | A_BOLD);

#ifdef DEBUG
	if (p->debug) {
		char buf2[64];
		snprintf(buf2, sizeof(buf2), "<pid:%d>", getpid());
		mvaddstr(1, (col - strlen(buf2)) / 2, buf2);
	}
#endif

	/* plot loadavg */
	if (p->show_loads) {
		get_loads(loads);
		snprintf(loads_str, sizeof(loads_str), "%.2f %.2f %.2f",
			 loads[0], loads[1], loads[2]);
		mvwprintw(p->win, 0, p->horizontal - strlen(loads_str), "%s",
			  loads_str);
	}
}

const char *get_plot_xlabel(const struct plot *p)
{
	return p->label_x[0] != '\0' ?
		       p->label_x :
		       (p->plot_type == PLOT_TYPE_LINE ?
				ln_x_label_str(p->__line.x_type) :
				"x" /* TODO: for scatter */);
}

static void __draw_axes(const struct plot *p)
{
	const struct draw_operations *ops =
		draw_ops_type2ops(p->axis_curve_type);
	const char *labelx = get_plot_xlabel(p);

	if (p->vertical_plotting) {
		/* x axis */
		ops->vertical(p, p->win, p->bnd.left, p->bnd.bottom,
			      p->plotwidth);
		ops->darrow(p, p->win, p->plotwidth + p->bnd.left,
			    p->bnd.bottom);
		/* y axis */
		ops->horizon(p, p->win, p->bnd.left, p->bnd.bottom,
			     p->plotheight);
		ops->rarrow(p, p->win, p->bnd.left,
			    p->plotheight + p->bnd.bottom);
		/* [0,0] corner */
		ops->ulcorner(p, p->win, p->bnd.left, p->bnd.bottom);
		if (!plot_axis_curve_type_empty(p)) {
			/* y axis labels */
			mvaddstr(p->bnd.left - 2,
				 p->plotheight + p->bnd.bottom + p->bnd.top -
					 strlen(p->label_y),
				 p->label_y);
			/* x axis labels */
			mvaddstr(p->plotwidth + p->bnd.left + 1, 1, labelx);
		}
	} else {
		/* x axis */
		ops->horizon(p, p->win, p->plotheight + p->bnd.top, p->bnd.left,
			     p->plotwidth);
		ops->rarrow(p, p->win, p->plotheight + p->bnd.top,
			    p->plotwidth + p->bnd.left);
		/* y axis */
		ops->vertical(p, p->win, p->bnd.top, p->bnd.left,
			      p->plotheight);
		ops->uarrow(p, p->win, p->bnd.top, p->bnd.left);
		/* [0,0] corner */
		ops->llcorner(p, p->win, p->plotheight + p->bnd.top,
			      p->bnd.left);

		if (!plot_axis_curve_type_empty(p)) {
			/* x/y axis labels */
			mvaddstr(p->bnd.top - 1, p->bnd.left, p->label_y);
			/**
			 * If an x-axis label is set, display it directly;
			 * otherwise, adjust the x-axis label based on the type.
			 */
			mvaddstr(p->plotheight + p->bnd.top + 1,
				 p->plotwidth + p->bnd.left, labelx);
		}
	}
}

static void __draw_footer(const struct plot *p)
{
	char hostname[64];
	char ts[128] = { 0 };
	time_t sec;
	struct tm *tm;
	int h, w;

	sec = time(NULL);
	tm = localtime(&sec);
	asctime_r(tm, ts);
	ts[strlen(ts) - 1] = '\0';

	gethostname(hostname, sizeof(hostname));

	if (p->vertical_plotting) {
		h = plot_width(p);
		w = plot_height(p);
	} else {
		h = plot_height(p);
		w = plot_width(p);
	}

	mvaddstr(h - 2, w - strlen(ts) - strlen(hostname) - 2, ts);
	mvaddstr(h - 2, w - strlen(hostname) - 1, hostname);

	mvaddstr(h - 1, w - strlen(verstring) - 1, verstring);

	if (p->debug) {
		char footer[512];
		snprintf(footer, 512, PLOT_INF0_FMT, PLOT_INF0_ARG(p));
		if (p->plot_type == PLOT_TYPE_LINE) {
			int skip = strlen(footer);
			snprintf(footer + skip, 512 - skip, " " __LINE_INF0_FMT,
				 __LINE_INF0_ARG(p));
		} else {
			/* TODO: scatter debug info */
		}
		mvprintw(h - 2, 0, "%s", footer);
		mvprintw(h - 1, 0, KEYBOARD_INF0_FMT, KEYBOARD_INF0_ARG(p->kb));
	}
}

static void paint_lgroup(struct plot *p, const struct lgroup *lg)
{
	double max, min, max_stacked, min_stacked;
	int start = -1;
	int draw_len = p->plotwidth * p->__line.ln_x_scale;
	unsigned long shift = plot_ln_shift(p);
	bool first_line = true;
	unsigned long max_nr_values = 0;

	max = max_stacked = -DBL_MAX;
	min = min_stacked = DBL_MAX;

	/**
	 * Since we are not drawing all the data for the entire curve, we need
	 * to first obtain the maximum and minimum values of the data for the
	 * plotting portion.
	 */
	for_each_line(lg, l)
	{
		if (l->count <= 0)
			continue;

		if (max_nr_values < l->count)
			max_nr_values = l->count;

		/**
		 * If the amount of data is insufficient to fill a screen, then
		 * @shift is meaningless, so clear it.
		 */
		const int _nv_scale = (l->count + p->__line.ln_x_scale - 1) /
				      p->__line.ln_x_scale;
		if (p->plotwidth > _nv_scale) {
			p->__line.x_shift_left = shift = 0;
		}

		start = l->count - draw_len - shift;

		double _max, _min;
		if (p->math_trans == MATH_TRANS_DELTA &&
		    !enabled_stacked_line_chart(p)) {
			_max = line_range_delta_max(
				l, start, p->__line.ln_x_scale, draw_len);
			_min = line_range_delta_min(
				l, start, p->__line.ln_x_scale, draw_len);
		} else {
			_max = line_range_max(l, start, p->__line.ln_x_scale,
					      draw_len);
			_min = line_range_min(l, start, p->__line.ln_x_scale,
					      draw_len);
		}

		switch (p->math_trans) {
		case MATH_TRANS_LOGARITHMIC:
			_max = signed_log_trans(_max);
			_min = signed_log_trans(_min);
			break;
		case MATH_TRANS_LOGARITHMIC10:
			_max = signed_log10_trans(_max);
			_min = signed_log10_trans(_min);
			break;
		case MATH_TRANS_EXPONENTIAL:
			_max = exp(_max);
			_min = exp(_min);
			break;
		case MATH_TRANS_DELTA:
		case MATH_TRANS_NONE:
		default:
			break;
		}

		if (enabled_stacked_line_chart(p)) {
			if (first_line) {
				max_stacked = _max;
				min_stacked = _min;
				first_line = false;
			} else {
				max_stacked += _max;
				if (min_stacked > min_stacked + _min) {
					min_stacked += _min;
				}
			}
		}

		max = max < _max ? _max : max;
		min = min > _min ? _min : min;
	}

	/* draw zero y line if needed */
	if (enabled_stacked_line_chart(p)) {
		paint_y0_line(p, min_stacked, max_stacked);
	} else {
		paint_y0_line(p, min, max);
	}

	double *stacked_line = NULL;
	if (enabled_stacked_line_chart(p)) {
		size_t sz = max_nr_values * sizeof(double);
		stacked_line = (double *)malloc(sz);
		memset(stacked_line, 0x0, sz);
	}

	if (enabled_stacked_line_chart(p)) {
		first_line = true;
	}

	for_each_line(lg, l)
	{
		if (l->count <= 0)
			continue;
		__paint_line(p, lg, l, start, draw_len, shift,
			     enabled_stacked_line_chart(p) ? max_stacked : max,
			     enabled_stacked_line_chart(p) ? min_stacked : min,
			     stacked_line, first_line);
		first_line = false;
	}

	if (enabled_stacked_line_chart(p)) {
		free(stacked_line);
	}

	if (p->debug && lg->ops && lg->ops->debug_lines) {
		lg->ops->debug_lines(lg, lg->ops->arg);
	}
}

struct scatter_arg {
	struct {
		double x, y;
	} min, max;
};

static void paint_scatter(struct plot *p, const struct scatter *s,
			  struct scatter_arg *arg)
{
	double min_x = arg->min.x;
	double min_y = arg->min.y;
	double max_x = arg->max.x;
	double max_y = arg->max.y;
	int n = 0;

	if (!plot_axis_curve_type_empty(p)) {
		paint_x0_line(p, min_x, max_x);
		paint_y0_line(p, min_y, max_y);
	}

	for_each_point(s, point)
	{
		double x = point->x.v;
		double y = point->y.v;
		int h, w, win_h, win_w;

		h = get_plot_value_heigh(p, min_y, max_y, y);
		w = get_plot_value_width(p, min_x, max_x, x);

		win_h = p->vertical_plotting ? w : h;
		win_w = p->vertical_plotting ? h : w;

		wattron(p->win, getflavor(s->color) | A_BOLD);
		s->ops->point(p, p->win, win_h, win_w);
		wattroff(p->win, getflavor(s->color) | A_BOLD);

		if (n == 0 || n == s->count / 2 || n == s->count - 1 ||
		    (p->debug && n % 50 == 0)) {
			wattron(p->win, A_DIM);
			mvwprintw(p->win, win_h + 1, win_w + 1, "(%.3f,%.3f)",
				  x, y);
			wattroff(p->win, A_DIM);
		}

		n++;
	}

	/**
	 * There will always be an active `lgroup`, as it points to a static
	 * `lgroup` structure—for example, `lg_stdin`.
	 *
	 * Therefore, we can assemble an `lgroup` structure and an `stdin_arg`
	 * structure to invoke `stdin_debug_lines()`, thereby reusing the code.
	 */
	if (p->debug) {
		struct lgroup *lg = p->__line.lghead;
		struct stdin_arg *ln_arg = lg->ops->arg;

		struct stdin_arg arg = {
			.nline = p->__scatter.sccount,
			.line_buff = ln_arg->line_buff,
		};
		stdin_debug_lines(lg, &arg);
	}
}

/**
 * need call werase() before, and call doupdate() after
 */
static void __paint_plot(struct plot *p)
{
	__draw_title(p);
	__draw_axes(p);

	if (p->plot_type == PLOT_TYPE_LINE) {
		for_each_lgroup(&p->__line, lg)
		{
			paint_lgroup(p, lg);
		}
	} else if (p->plot_type == PLOT_TYPE_SCATTER) {
		struct scatter_arg arg;
		arg.min.x = DBL_MAX;
		arg.min.y = DBL_MAX;
		arg.max.x = -DBL_MAX;
		arg.max.y = -DBL_MAX;

		for_each_scatter(&p->__scatter, s)
		{
			if (s->count <= 0) {
				continue;
			}

			if (arg.min.x > s->min_x->v) {
				arg.min.x = s->min_x->v;
			}
			if (arg.min.y > s->min_y->v) {
				arg.min.y = s->min_y->v;
			}
			if (arg.max.x < s->max_x->v) {
				arg.max.x = s->max_x->v;
			}
			if (arg.max.y < s->max_y->v) {
				arg.max.y = s->max_y->v;
			}
		}

		pc_debug("scatter axis range x(%lf~%lf), y(%lf~%lf)\n",
			 arg.min.x, arg.max.x, arg.min.y, arg.max.y);

		for_each_scatter(&p->__scatter, s)
		{
			paint_scatter(p, s, &arg);
		}
	}

	if (p->show_footer) {
		__draw_footer(p);
	}

	move(0, 0);
}

void plot_update_lines(struct plot *p)
{
	/**
	 * We will handle the scatter operation within the `lgroup` loop, so
	 * there is no need to replace this loop with `for_each_scatter`.
	 */
	for_each_lgroup(&p->__line, lg)
	{
		if (!lg->ops || !lg->ops->update_lines)
			continue;
		lg->ops->update_lines(lg, lg->ops->arg);
	}
}

static void ____plot_draw(struct plot *p)
{
	erase();
	erase_dialog(&p->help);
	erase_dialog(&p->legends);
	erase_dialog(&p->warning);

	/**
	 * Handle the keyboard first, because 'reset' need before paint.
	 */
	if (p->kb->current_key != 0)
		exec_key_handler(p->kb, p->kb->current_key);

	/**
	 * When the debug mode changes, we need to reset some things.
	 */
	if (p->switch_debug) {
		if (p->legends_timerfd != -1) {
			restart_legends_dialog_timer(p);
			__paint_legends_win(p, false, true);
		}
	}

	__paint_plot(p);

	/**
	 * Paint the pop dialog window after curves.
	 */
	__paint_help_win(p, false);
	__paint_legends_win(p, false, false);
	__paint_warning_win(p, false, false);
}

static void __redraw_id_fn(const struct id_handler *id, void *arg)
{
	struct dialog *_d = id->arg;
	refresh_dialog(_d);
}

static void __plot_redraw(struct plot *p)
{
	p->need_redraw = false;
	p->redrawcount++;

	____plot_draw(p);

	wnoutrefresh(p->win);

	for_each_id(p->start_time_to_dialog, __redraw_id_fn, NULL);

	doupdate();

	/* do some reset */
	plot_update_size(p, false);
	p->kb->current_key = 0;
	p->switch_debug = false;
}

void plot_redraw(struct plot *p)
{
	p->need_redraw = true;
	__plot_redraw(p);

	if (p->need_redraw) {
		plot_update_size(p, false);
		__plot_redraw(p);
	}
}

static const char *key_helps[] = {
	KEY_HELP_h,	KEY_HELP_l,    KEY_HELP_q,    KEY_HELP_r,
	KEY_HELP_s,	KEY_HELP_t,    KEY_HELP_v,    KEY_HELP_x,
	KEY_HELP_UP,	KEY_HELP_DOWN, KEY_HELP_LEFT, KEY_HELP_RIGHT,
	KEY_HELP_ENTER,
};

static int max_key_help_len(void)
{
	static int max = 0;
	if (max != 0)
		return max;

	for (int i = 0; i < ARRAY_SIZE(key_helps); i++) {
		int len = strlen(key_helps[i]);
		if (len > max)
			max = len;
	}
	return max;
}

/**
 * @return: return 0, 1, 2 if success, 0: without drawing, 1: create window,
 *          2: not create window.
 */
static int __paint_help_win(struct plot *p, bool init)
{
	int h, w, n, ret = 0;
	WINDOW *win = p->help.win;

	/**
	 * If no initialization flag is specified and the window is null, the
	 * drawing process is skipped.
	 */
	if (!init && !win)
		return 0;

	if (p->vertical_plotting) {
		h = p->plotwidth / 2 + p->bnd.left - ARRAY_SIZE(key_helps) / 2;
		w = p->plotheight / 2 + p->bnd.bottom - max_key_help_len() / 2;
	} else {
		h = p->plotheight / 2 + p->bnd.top - ARRAY_SIZE(key_helps) / 2;
		w = p->plotwidth / 2 + p->bnd.left - max_key_help_len() / 2;
	}

	n = sizeof(key_helps) / sizeof(key_helps[0]);

	if (init && win) {
		ret = 2;
	} else if (init && !win) {
		win = newwin(n + 2, max_key_help_len() + 2, h, w);
		new_dialog(&p->help, win);
		ret = 1;
	}

	wattron(win, getflavor(C_BLUE) | A_BOLD);
	set_win_border(win, p->win_border_type);
	mvwprintw(win, 0, 2, "[ HELP ]");
	for (int i = n - 1; i >= 0; i--)
		mvwprintw(win, i + 1, 1, "%s", key_helps[n - i - 1]);
	wattroff(win, getflavor(C_BLUE) | A_BOLD);

	return ret;
}

/**
 * @return: return 0, 1, 2, 3 if success:
 *          0: without drawing
 *          1: create window
 *          2: not create WINDOW
 *          3: reset the WINDOW
 *
 * @max_legend_len: only shows legend draw_ops in debug mode.
 */
static int __paint_legends_win(struct plot *p, bool init, bool reset)
{
	int ret = 0, i, nline = 0, h, w;
	int max_name_len = 0, max_legend_len = 0;
	WINDOW *win = p->legends.win;
	int ndraw = 6;

	/**
	 * If no initialization flag is specified and the window is null, the
	 * drawing process is skipped.
	 */
	if (!init && !win && !reset)
		return 0;

#define TITLE_LINES "[ LINES ]"
#define TITLE_SCATTER "[ SCATTER ]"
	if (p->plot_type == PLOT_TYPE_LINE) {
		for_each_lgroup(&p->__line, lg)
		{
			nline += lg->count;
			for_each_line(lg, ln)
			{
				int len = strlen(ln->name);
				if (len > max_name_len)
					max_name_len = len;
				if (p->debug) {
					len = strlen(ln->ops->name);
					if (len > max_legend_len)
						max_legend_len = len;
				}
			}
		}
		ndraw = 6;
		if (max_name_len < sizeof(TITLE_LINES) + 2) {
			max_name_len = sizeof(TITLE_LINES) + 2;
		}
	} else if (p->plot_type == PLOT_TYPE_SCATTER) {
		nline = p->__scatter.sccount;
		for_each_scatter(&p->__scatter, s)
		{
			int len = strlen(s->name);
			if (len > max_name_len)
				max_name_len = len;
			len = strlen(s->ops->name);
			if (p->debug) {
				if (len > max_legend_len)
					max_legend_len = len;
			}
		}
		ndraw = 1;
		if (max_name_len < sizeof(TITLE_SCATTER) + 4) {
			max_name_len = sizeof(TITLE_SCATTER) + 4;
		}
	} else {
		pc_error("Unknown plot type %d\n", p->plot_type);
		plot_error(p, "Unknown plot type %d\n", p->plot_type);
	}

	if (p->vertical_plotting) {
		h = p->plotwidth / 2 + p->bnd.left - (nline / 2) - 1;
		w = p->plotheight / 2 + p->bnd.bottom -
		    (max_name_len + max_legend_len + ndraw) / 2;
	} else {
		h = p->plotheight / 2 + p->bnd.top - (nline / 2) - 1;
		w = p->plotwidth / 2 + p->bnd.left -
		    (max_name_len + max_legend_len + ndraw) / 2;
	}

	if (reset && win) {
		erase_dialog(&p->legends);
		del_dialog(&p->legends);
		win = newwin(nline + 2,
			     max_name_len + max_legend_len + ndraw + 3, h, w);
		new_dialog(&p->legends, win);
		ret = 3;
	} else if (init && win) {
		ret = 2;
	} else if (init && !win) {
		/**
		 * 3: 2 window border and 1 space between draw and name.
		 */
		win = newwin(nline + 2,
			     max_name_len + max_legend_len + ndraw + 3, h, w);
		new_dialog(&p->legends, win);
		ret = 1;
	}

	if (p->plot_type == PLOT_TYPE_LINE) {
		i = 0;
		for_each_lgroup(&p->__line, lg)
		{
			for_each_line(lg, ln)
			{
				wattron(win, getflavor(ln->color) | A_BOLD);
				ln->ops->horizon(p, win, i + 1, 1, ndraw);
				mvwprintw(win, i + 1, ndraw + 1, " %s",
					  ln->name);
				wattroff(win, getflavor(ln->color) | A_BOLD);
				if (p->debug) {
					mvwprintw(win, i + 1,
						  ndraw + strlen(ln->name) + 2,
						  " %s", ln->ops->name);
				}
				i++;
			}
		}
	} else if (p->plot_type == PLOT_TYPE_SCATTER) {
		i = 0;
		for_each_scatter(&p->__scatter, s)
		{
			wattron(win, getflavor(s->color) | A_BOLD);
			s->ops->point(p, win, i + 1, 1);
			mvwprintw(win, i + 1, ndraw + 1, " %s", s->name);
			wattroff(win, getflavor(s->color) | A_BOLD);
			if (p->debug) {
				mvwprintw(win, i + 1,
					  ndraw + strlen(s->name) + 2, " %s",
					  s->ops->name);
			}
			i++;
		}
	}

	/**
	 * When the line type is set to 'unicode-area-chart', the legend window
	 * defaults to displaying lines that extend beyond its boundaries, as an
	 * area is being rendered. Consequently, the simplest current solution
	 * is to draw the box border last, thereby masking the excess lines.
	 */
	wattron(win, A_BOLD);
	set_win_border(win, p->win_border_type);
	if (p->plot_type == PLOT_TYPE_LINE) {
		mvwprintw(win, 0, 2, TITLE_LINES);
	} else if (p->plot_type == PLOT_TYPE_SCATTER) {
		mvwprintw(win, 0, 2, TITLE_SCATTER);
	}
	wattroff(win, A_BOLD);

	return ret;
}

static int win_dialog_warning_timer_timeout_handler(long fd, void *arg)
{
	struct plot *p = arg;
	return win_dialog_timer_timeout_handler(fd, &p->warn_timerfd, p,
						&p->warning);
}

static int restart_warning_dialog_timer(struct plot *p)
{
	if (p->warn_timerfd != -1) {
		plotcake_poll_del_fd(p->warn_timerfd);
		if (find_id_handler(NULL, p->warn_timerfd)) {
			unregister_id(NULL, p->warn_timerfd);
			close(p->warn_timerfd);
		}
		p->warn_timerfd = -1;
	}
	p->warn_timerfd = new_timerfd(EXPIRED_USECS_WARNING * 1000);
	plotcake_poll_add_fd(p->warn_timerfd);
	register_id(NULL, p->warn_timerfd,
		    win_dialog_warning_timer_timeout_handler, p);
	dialog_del_from_window(p, &p->warning);
	dialog_add_to_window(p, &p->warning);
	return 0;
}

/**
 * @fmt no need newline ('\n') in the end.
 */
__printf(3, 4) void __plot_warning(int level, struct plot *p, char *fmt, ...)
{
	va_list va;
	struct warn_log_st *log;

	restart_warning_dialog_timer(p);

	p->warn_logs = realloc(p->warn_logs,
			       sizeof(struct warn_log_st) * (p->warn_num + 1));
	log = &p->warn_logs[p->warn_num];

	log->level = level;
	log->buf = malloc(sizeof(char) * LOG_BUF_SIZE);

	va_start(va, fmt);
	vsnprintf(log->buf, LOG_BUF_SIZE, fmt, va);
	va_end(va);

	/**
	 * To prevent logs from exceeding the display area due to the printing
	 * of newline characters, we replace newline characters with '#'.
	 */
	strreplacech(log->buf, '\n', REPLACE_NEWLINE_CHAR_WITH);

	p->warn_num++;

	__paint_warning_win(p, true, true);
}

void plot_free_warn_logs(struct plot *p)
{
	for (int i = 0; i < p->warn_num; i++) {
		free(p->warn_logs[i].buf);
	}
	p->warn_num = 0;
	free(p->warn_logs);
}

/**
 * @return: return 0, 1, 2, 3 if success
 *          0: without drawing
 *          1: create window
 *          2: not create WINDOW
 *          3: reset the WINDOW
 */
static int __paint_warning_win(struct plot *p, bool init, bool reset)
{
	int ret = 0;
	int start_h, start_w;
	int win_height, win_width;
	WINDOW *win = p->warning.win;
	int nlog = 0;
	const int lv_width = 7; /* log level has 5 char, 'ERROR: ' */

	/**
	 * If no initialization flag is specified and the window is null, the
	 * drawing process is skipped.
	 */
	if (!init && !win && !reset)
		return 0;

	if (p->vertical_plotting) {
		win_height = p->plotwidth - 2;
		win_width = p->plotheight - 2;
	} else {
		win_height = p->plotheight - 2;
		win_width = p->plotwidth - 2;
	}

	int left_height_space = win_height - 2;
	for (int i = p->warn_num - 1; i >= 0 && left_height_space > 0; i--) {
		struct warn_log_st *log = &p->warn_logs[i];
		int len = strlen(log->buf) + lv_width;
		int nline = (len + win_width - 3) / (win_width - 2);

		if (left_height_space - nline >= 0) {
			left_height_space -= nline;
			nlog++;
		} else {
			break;
		}

		pc_debug(
			"Warning window: nline %d, nlog %d, len %d, win_width %d\n",
			nline, nlog, len, win_width);
	}

	win_height -= left_height_space;

	if (p->vertical_plotting) {
		start_h = p->plotwidth / 2 + p->bnd.left - win_height / 2;
		start_w = p->plotheight / 2 + p->bnd.bottom - win_width / 2;
	} else {
		start_h = p->plotheight / 2 + p->bnd.top - win_height / 2;
		start_w = p->plotwidth / 2 + p->bnd.left - win_width / 2;
	}

	if (reset && win) {
		erase_dialog(&p->warning);
		del_dialog(&p->warning);
		win = newwin(win_height, win_width, start_h, start_w);
		new_dialog(&p->warning, win);
		ret = 3;
	} else if (init && win) {
		ret = 2;
	} else if (init && !win) {
		win = newwin(win_height, win_width, start_h, start_w);
		new_dialog(&p->warning, win);
		ret = 1;
	}
	set_win_border(win, p->win_border_type);

#ifdef DEBUG
	mvwprintw(win, 0, 2, "[ WARN N%dh%dw%dn%dLHS%d]", p->warn_num,
		  win_height, win_width, nlog, left_height_space);
#else
	mvwprintw(win, 0, 2, "[ WARN ]");
#endif

	for (int i = p->warn_num - nlog, y = 1; i < p->warn_num; i++) {
		struct warn_log_st *log = &p->warn_logs[i];
		const int len = strlen(log->buf) + lv_width;
		const int first_ln_slen = win_width - 2 - lv_width;

		wattron(win, getflavor(lv2color(log->level)));

		if (len > win_width - 2) {
			for (int ln = 0;; ln++) {
				/* First line */
				if (ln == 0) {
					char *s = strdup(log->buf);
					if (first_ln_slen < len) {
						s[first_ln_slen] = '\0';
					}
					mvwprintw(win, y, 1, "%s: %s",
						  lvname(log->level), s);
					pc_debug(
						"Warning window: 1st line '%s'\n",
						s);
					y++;
					free(s);
				} else {
					bool end = false;
					int skip = first_ln_slen +
						   (ln - 1) * (win_width - 2);
					char *s = strdup(log->buf + skip);
					if (skip + win_width - 2 <= len) {
						s[win_width - 2] = '\0';
					} else {
						/* last line */
						end = true;
					}
					mvwprintw(win, y, 1, "%s", s);
					pc_debug(
						"Warning window: %d line '%s'\n",
						ln, s);
					y++;
					free(s);

					if (end) {
						break;
					}
				}
			}
		} else {
			mvwprintw(win, y, 1, "%s: %s", lvname(log->level),
				  log->buf);
			y++;
		}

		wattroff(win, getflavor(lv2color(log->level)));
	}
	return ret;
}

static void dialog_add_to_window(struct plot *p, struct dialog *d)
{
	unsigned long ns = nsecs();
	register_id(p->dialog_to_start_time, (long)d, NULL, (void *)ns);
	register_id(p->start_time_to_dialog, (long)ns, NULL, d);
}

static void dialog_del_from_window(struct plot *p, struct dialog *d)
{
	struct id_handler *id_h;
	unsigned long ns;

	id_h = find_id_handler(p->dialog_to_start_time, (long)d);
	if (!id_h)
		return;

	ns = (unsigned long)id_h->arg;

	unregister_id(p->dialog_to_start_time, (long)d);
	unregister_id(p->start_time_to_dialog, (long)ns);
}

static int win_dialog_timer_timeout_handler(long fd, int *reset_fd,
					    struct plot *p, struct dialog *d)
{
	plotcake_poll_del_fd(fd);
	unregister_id(NULL, fd);
	close(fd); /* new_timerfd() */
	*reset_fd = -1;

	/**
	 * Remove dialog from search-tree before delete dialog.
	 */
	dialog_del_from_window(p, d);

	del_dialog(d);

	/**
	 * delete dialog, thus, need redraw.
	 */
	__plot_redraw(p);
	return 0;
}

static int win_dialog_help_timer_timeout_handler(long fd, void *arg)
{
	struct plot *p = arg;
	return win_dialog_timer_timeout_handler(fd, &p->help_timerfd, p,
						&p->help);
}

static int win_dialog_legends_timer_timeout_handler(long fd, void *arg)
{
	struct plot *p = arg;
	return win_dialog_timer_timeout_handler(fd, &p->legends_timerfd, p,
						&p->legends);
}

/**
 * Press key 'h', display the help info
 */
static int key_h_handler(int key, void *arg)
{
	struct plot *p = arg;
	__paint_help_win(p, true);
	if (p->help_timerfd != -1) {
		plotcake_poll_del_fd(p->help_timerfd);
		if (find_id_handler(NULL, p->help_timerfd)) {
			unregister_id(NULL, p->help_timerfd);
			close(p->help_timerfd);
		}
		p->help_timerfd = -1;
	}
	p->help_timerfd = new_timerfd(EXPIRED_USECS_HELP * 1000);
	plotcake_poll_add_fd(p->help_timerfd);
	register_id(NULL, p->help_timerfd,
		    win_dialog_help_timer_timeout_handler, p);
	dialog_del_from_window(p, &p->help);
	dialog_add_to_window(p, &p->help);
	return 0;
}

static int restart_legends_dialog_timer(struct plot *p)
{
	if (p->legends_timerfd != -1) {
		plotcake_poll_del_fd(p->legends_timerfd);
		if (find_id_handler(NULL, p->legends_timerfd)) {
			unregister_id(NULL, p->legends_timerfd);
			close(p->legends_timerfd);
		}
		p->legends_timerfd = -1;
	}
	p->legends_timerfd = new_timerfd(EXPIRED_USECS_LEGEND * 1000);
	plotcake_poll_add_fd(p->legends_timerfd);
	register_id(NULL, p->legends_timerfd,
		    win_dialog_legends_timer_timeout_handler, p);
	dialog_del_from_window(p, &p->legends);
	dialog_add_to_window(p, &p->legends);
	return 0;
}

/**
 * Press key 'l', display the label for each line.
 */
static int key_l_handler(int key, void *arg)
{
	struct plot *p = arg;
	restart_legends_dialog_timer(p);
	__paint_legends_win(p, true, false);
	return 0;
}

/**
 * Press key 'r', reset plot
 */
static int key_r_handler(int key, void *arg)
{
	struct plot *p = arg;

	if (p->plot_type == PLOT_TYPE_LINE) {
		plot_ln_scale_init(p);
		p->__line.x_shift_left = 0;
	} else {
		plot_warning(p, "Scatter plot not need to reset yet.\n");
	}
	plot_debug(p, "press reset key '%c'", key);
	return 0;
}

/**
 * Press key 's', enable/disable stacked line chart
 */
static int key_s_handler(int key, void *arg)
{
	struct plot *p = arg;
	if (p->plot_type == PLOT_TYPE_SCATTER) {
		plot_error(p, "Scatter plot not support stacked line chart.\n");
	} else {
		set_stacked_line_chart(p, !enabled_stacked_line_chart(p));
	}
	plot_debug(p, "press stacked-line key '%c'", key);
	return 0;
}

/**
 * Press key 't', change curve type
 */
static int key_t_handler(int key, void *arg)
{
	struct plot *p = arg;
	/**
	 * TODO: scatter need support math trans
	 */
	if (p->plot_type == PLOT_TYPE_SCATTER) {
		plot_warning(p, "Scatter plot not support trans math yet.\n");
	} else {
		p->math_trans = (p->math_trans + 1) % MATH_TRANS_MAX;
	}
	plot_debug(p, "press t key '%c'", key);
	return 0;
}

/**
 * Press key 'x', change x axis type
 */
static int key_x_handler(int key, void *arg)
{
	struct plot *p = arg;
	if (p->plot_type == PLOT_TYPE_LINE) {
		p->__line.x_type = (p->__line.x_type + 1) % X_AXIS_TYPE_MAX;
	} else {
		plot_warning(
			p,
			"Scatter plot not support change x axis type yet.\n");
	}
	plot_debug(p, "press x key '%c'", key);
	return 0;
}

static int key_up_handler(int key, void *arg)
{
	struct plot *p = arg;
	if (p->plot_type == PLOT_TYPE_LINE) {
		plot_ln_scale_up(arg);
	}
	plot_debug(p, "press up key '%c'", key);
	return 0;
}

static int key_down_handler(int key, void *arg)
{
	struct plot *p = arg;
	if (p->plot_type == PLOT_TYPE_LINE) {
		plot_ln_scale_down(arg);
	}
	plot_debug(p, "press down key '%c'", key);
	return 0;
}

static int plot_shift_timer_timeout_handler(long fd, void *arg)
{
	struct plot *p = arg;

	if (p->plot_type == PLOT_TYPE_LINE) {
		p->__line.x_shift_left = 0;
	}
	p->shift_timerfd = -1;
	plotcake_poll_del_fd(fd);
	unregister_id(NULL, fd);
	close(fd); /* new_timerfd() */
	return 0;
}

static int create_shift_timerfd(struct plot *p)
{
	if (p->shift_timerfd == -1) {
		p->shift_timerfd = new_timerfd(EXPIRED_USECS_SHIFT * 1000);
		plotcake_poll_add_fd(p->shift_timerfd);
		register_id(NULL, p->shift_timerfd,
			    plot_shift_timer_timeout_handler, p);
	}
	return 0;
}

static int key_left_handler(int key, void *arg)
{
	struct plot *p = arg;
	if (p->plot_type == PLOT_TYPE_LINE) {
		plot_ln_shift_left(p);
	}
	create_shift_timerfd(p);
	return 0;
}

static int key_right_handler(int key, void *arg)
{
	struct plot *p = arg;
	if (p->plot_type == PLOT_TYPE_LINE) {
		plot_ln_shift_right(p);
	}
	create_shift_timerfd(p);
	return 0;
}

int plot_init(struct plot *p, struct keyboard *kb, const char *file, bool debug,
	      bool show_loads, bool show_footer, enum ln_x_type x_type,
	      enum draw_ops_type_enum axis, enum win_border_type win_border)
{
	int err = 0;

	if (!p || !kb)
		return -EINVAL;

	memset(p, 0, sizeof(struct plot));

	plot_ln_scale_init(p);

	p->plot_type = PLOT_TYPE_LINE;
	p->debug = debug;
	p->show_loads = show_loads;
	p->show_footer = show_footer;
	err = set_plot_axis_curve_type(p, axis);
	if (err) {
		return err;
	}
	p->win_border_type = win_border;
	p->kb = kb;
	if (x_type < X_TIMEVAL || x_type > X_INDEX)
		return -EINVAL;
	p->__line.x_type = x_type;
	p->shift_timerfd = -1;
	p->help_timerfd = -1;
	p->legends_timerfd = -1;
	p->warn_timerfd = -1;

	err = err ?: register_key_handler(kb, 'r', p, key_r_handler);
	err = err ?: register_key_handler(kb, 's', p, key_s_handler);
	err = err ?: register_key_handler(kb, 't', p, key_t_handler);
	err = err ?: register_key_handler(kb, 'h', p, key_h_handler);
	err = err ?: register_key_handler(kb, 'l', p, key_l_handler);
	err = err ?: register_key_handler(kb, 'x', p, key_x_handler);
	err = err ?: register_key_handler(kb, KEY_UP, p, key_up_handler);
	err = err ?: register_key_handler(kb, KEY_DOWN, p, key_down_handler);
	err = err ?: register_key_handler(kb, KEY_RIGHT, p, key_right_handler);
	err = err ?: register_key_handler(kb, KEY_LEFT, p, key_left_handler);

	p->dialog_to_start_time = create_id_handler(NULL);
	p->start_time_to_dialog = create_id_handler(ID_CMP_ASCENDING_ORDER);

	if (file && !err)
		err = err ?: load_plot(p, file);

	return err;
}

int plot_destroy(struct plot *p)
{
	release_id_handle(p->dialog_to_start_time);
	release_id_handle(p->start_time_to_dialog);
	free(p->dialog_to_start_time);
	free(p->start_time_to_dialog);
	return 0;
}

/* Get memory bytes that plot already spent */
unsigned long plot_mem_size(const struct plot *p)
{
	unsigned long bytes = sizeof(struct plot);

	if (p->plot_type == PLOT_TYPE_LINE) {
		bytes += sizeof(struct line_plotting);
		for_each_lgroup(&p->__line, lg)
		{
			bytes += sizeof(struct lgroup);
			for_each_line(lg, ln)
			{
				bytes += sizeof(struct line);
				bytes += ln->count * sizeof(struct ln_value);
				bytes += ln->values_arr_cap *
					 sizeof(struct ln_value *);
			}
		}
	} else if (p->plot_type == PLOT_TYPE_SCATTER) {
		bytes += sizeof(struct scatter_plotting);
		for_each_scatter(&p->__scatter, s)
		{
			bytes += sizeof(struct scatter);
			bytes += sizeof(struct __point) * s->count;
		}
	}
	bytes += p->warn_num * (sizeof(struct warn_log_st) + LOG_BUF_SIZE);

	return bytes;
}

const char *plot_type_name(enum plot_type_enum t)
{
	switch (t) {
	case PLOT_TYPE_LINE:
		return "line";
	case PLOT_TYPE_SCATTER:
		return "scatter";
	case PLOT_TYPE_UNKNOWN:
	default:
		return "unknown";
	}
};

enum plot_type_enum plot_type_from_name(const char *name)
{
	if (!strcmp(name, "line")) {
		return PLOT_TYPE_LINE;
	} else if (!strcmp(name, "scatter")) {
		return PLOT_TYPE_SCATTER;
	} else {
		return PLOT_TYPE_UNKNOWN;
	}
};
