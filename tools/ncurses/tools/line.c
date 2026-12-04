// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#include <assert.h>
#include <errno.h>
#include <float.h>
#include <malloc.h>
#include <math.h>
#include <string.h>
#include "line.h"
#include "compat.h"
#include "plot.h"
#include "legend.h"
#include "log.h"

struct lgroup *plot_lgroup(const struct line_plotting *p, int idx)
{
	for_each_lgroup(p, lg)
	{
		if (lg->id == idx)
			return lg;
	}
	return NULL;
}

static int enqueue_value_to_tail(struct line *l, double v, struct ln_x_value *x)
{
	struct ln_value *new = malloc(sizeof(struct ln_value));

	set___value(&new->y_v, v);

	/* set newest time value */
	if (x) {
		memcpy(&new->x_v.tv, &x->tv, sizeof(struct timeval));
	} else {
		gettimeofday(&new->x_v.tv, NULL);
	}

	l->x_range.end.tv = new->x_v.tv;
	if (l->count == 0) {
		l->x_range.start.tv = new->x_v.tv;
	}

	/* set newest index */
	if (x) {
		new->x_v.idx = x->idx;
	} else {
		new->x_v.idx = l->count;
	}

	l->x_range.end.idx = new->x_v.idx;
	if (l->count == 0) {
		l->x_range.start.idx = new->x_v.idx;
	}

	new->next = NULL;

	if (!l->head) {
		l->head = new;
		l->count = 1;
		l->values_arr_cap = 1;
		l->values_arr = malloc(sizeof(struct ln_value *));
	} else {
		l->tail->next = new;
		l->count++;
		if (l->count > l->values_arr_cap) {
			long new_cap = l->values_arr_cap * 4 / 3;
			if (new_cap < 1024) {
				new_cap = 1024;
			}
			l->values_arr =
				realloc(l->values_arr,
					sizeof(struct ln_value *) * new_cap);
			l->values_arr_cap = new_cap;
		}
	}

	if (!l->max) {
		l->max = new;
	} else {
		if (l->max->y_v.v < v)
			l->max = new;
	}
	if (!l->min) {
		l->min = new;
	} else {
		if (l->min->y_v.v > v)
			l->min = new;
	}

	l->values_arr[l->count - 1] = new;
	l->tail = new;
	return 0;
}

double line_range_avg(struct line *l, int start, int len)
{
	int i = 0, n = 0;
	double sum = 0;
	struct ln_value *v = l->head;
	if (start < 0)
		start = 0;
	while (v) {
		if (i >= start && i < start + len) {
			n++;
			sum += v->y_v.v;
		}
		i++;
		v = v->next;
	}
	assert(n != 0 && "line_range_avg: not found values in range");
	return sum / n;
}

enum range_op {
	RANGE_OP_MAX,
	RANGE_OP_MIN,
	RANGE_OP_DELTA_MAX, /* see ln_delta_y() */
	RANGE_OP_DELTA_MIN, /* see ln_delta_y() */
};

static double __line_range_rslt(struct line *l, int start, int interval,
				int len, enum range_op op)
{
	double rslt;

	switch (op) {
	case RANGE_OP_MAX:
	case RANGE_OP_DELTA_MAX:
		rslt = -DBL_MAX;
		break;
	case RANGE_OP_MIN:
	case RANGE_OP_DELTA_MIN:
		rslt = DBL_MAX;
		break;
	}

	if (start < 0)
		start = 0;

	fast_for_each_value(l, v, start, start + len, interval)
	{
		double delta = ln_delta_y(v);
		switch (op) {
		case RANGE_OP_MAX:
			if (rslt < v->y_v.v)
				rslt = v->y_v.v;
			break;
		case RANGE_OP_MIN:
			if (rslt > v->y_v.v)
				rslt = v->y_v.v;
			break;
		case RANGE_OP_DELTA_MAX:
			if (isnan(delta)) {
				break;
			}
			if (rslt < delta)
				rslt = delta;
			break;
		case RANGE_OP_DELTA_MIN:
			if (isnan(delta)) {
				break;
			}
			if (rslt > delta)
				rslt = delta;
			break;
		}
	}
	return rslt;
}

double line_range_max(struct line *l, int start, int interval, int len)
{
	return __line_range_rslt(l, start, interval, len, RANGE_OP_MAX);
}

double line_range_delta_max(struct line *l, int start, int interval, int len)
{
	return __line_range_rslt(l, start, interval, len, RANGE_OP_DELTA_MAX);
}

double line_range_min(struct line *l, int start, int interval, int len)
{
	return __line_range_rslt(l, start, interval, len, RANGE_OP_MIN);
}

double line_range_delta_min(struct line *l, int start, int interval, int len)
{
	return __line_range_rslt(l, start, interval, len, RANGE_OP_DELTA_MIN);
}

void line_add_value(struct line *l, double v, struct ln_x_value *x)
{
	enqueue_value_to_tail(l, v, x);
}

static struct line *__create_line(const char *name, int color)
{
	struct line *new;
	const char *arg_name;

	if (color >= C_MAX || color < C_GREEN) {
		pc_error("__create_line() got invalid color %d.\n", color);
		assert(0);
	}

	new = malloc(sizeof(struct line));
	arg_name = dequeue_legend();

	memset(new, 0, sizeof(struct line));

	set_line_name(new, arg_name ?: name);
	new->color = color;

	return new;
}

void free_line(struct line *ln)
{
	free(ln);
}

/**
 * If the line is already exist in line group, return NULL.
 */
struct line *new_line_ops(struct lgroup *lg, const char *name, int color,
			  const struct draw_operations *ops)
{
	struct line *old, *new;

	old = lgroup_get_line_from_name(lg, name);
	if (old)
		return NULL;

	new = __create_line(name, color);
	new->ops = ops;

	lgroup_add_line(lg, new);

	return new;
}

struct line *new_line(struct lgroup *lg, const char *name, int color)
{
	return new_line_ops(lg, name, color,
			    draw_ops_type2ops(dequeue_draw_ops()));
}

int paint_y0_line(const struct plot *p, double min, double max)
{
	if (min > 0 || max < 0) {
		return 0;
	}
	double h = get_plot_value_heigh(p, min, max, 0);

	attron(A_DIM);
	for (int i = 0; i < p->plotwidth - 1; i++) {
		if (p->vertical_plotting) {
			mvwprintw(p->win, p->bnd.left + 1 + i, h, "|");
		} else {
			mvwprintw(p->win, h, p->bnd.left + 1 + i, "-");
		}
	}
	/* axis value of 0 */
	if (p->vertical_plotting) {
		mvwprintw(p->win, p->bnd.left - 1, h, "0");
	} else {
		mvwprintw(p->win, h, p->bnd.left - 1, "0");
	}
	attroff(A_DIM);
	return 0;
}

int paint_x0_line(const struct plot *p, double min, double max)
{
	/**
	 * line type no need to print x0 line.
	 */
	if (p->plot_type == PLOT_TYPE_LINE) {
		return 0;
	}

	if (min > 0 || max < 0) {
		return 0;
	}

	double w = get_plot_value_width(p, min, max, 0);

	attron(A_DIM);
	for (int i = 0; i < p->plotheight - 1; i++) {
		if (p->vertical_plotting) {
			mvwprintw(p->win, w, p->bnd.top + i, "-");
		} else {
			mvwprintw(p->win, p->bnd.top + 1 + i, w, "|");
		}
	}
	/* axis value of 0 */
	if (p->vertical_plotting) {
		mvwprintw(p->win, w, p->bnd.bottom - 1, "0");
	} else {
		mvwprintw(p->win, p->plotheight + p->bnd.top + 1, w, "0");
	}
	attroff(A_DIM);
	return 0;
}

/**
 * Painting a line
 *
 *       old                      new
 * line: |------------------------|
 *                                |
 *                      |<-shift->| x_shift_left * ln_x_scale
 *                      |
 *       |--------------|           @ln_shift_count
 *       |      |
 * plot: |      |=======|           plotwidth * ln_x_scale
 *       |      |
 *       |      ^ start
 *       |              ^ start + len
 *       |
 *       |^^^^^^ skip
 *
 * skip: The number of data points may be greater than the width of the plotting
 *       area, so it is necessary to first skip the data points that exceed the
 *       plotting area.
 *
 * see also paint_lgroup().
 *
 * @start: start point of line.
 * @len: number of value to plot.
 * @max and @min is algorithm value, in the case of a logarithmic plot, 'max'
 * is already a logarithmic value.
 */
void __paint_line(struct plot *p, const struct lgroup *lg,
		  const struct line *ln, int start, int len, int shift,
		  double max, double min, double *stacked_line, bool first_line)
{
	int prev_h = -1;
	bool is_last_v = false;
	chtype color = getflavor(ln->color);

	const long ln_shift_count = ln->count - shift;
	const int nv_scale = (ln_shift_count + p->__line.ln_x_scale - 1) /
			     p->__line.ln_x_scale;

	int _start = start < 0 ? 0 : start;
	int _end = start + len;

	fast_for_each_value(ln, v, _start, _end, p->__line.ln_x_scale)
	{
		/**
		 * If plot MATH_TRANS_DELTA, the last value will be skipped,
		 * then we need '>=' instead of '>'.
		 */
		if (iv >= _start + len - p->__line.ln_x_scale - 1) {
			is_last_v = true;
		}

		double real_v =
			get_ln_y_value(v, p->__line.enable_stacked_line_chart ?
						  MATH_TRANS_NONE :
						  p->math_trans);

		/**
		 * 1. the last value of line may be NaN, see ln_delta_y()
		 */
		if (isnan(real_v)) {
			iv = ln_shift_count;
			goto print_llabel;
		}

		if (stacked_line) {
			if (first_line) {
				stacked_line[iv] = real_v;
			} else {
				stacked_line[iv] += real_v;
			}
		}

		double plot_v;
		if (stacked_line) {
			plot_v = stacked_line[iv];
		} else {
			plot_v = real_v;
		}
		int iv_scale =
			(iv + p->__line.ln_x_scale - 1) / p->__line.ln_x_scale;

		int h = get_plot_value_heigh(p, min, max, plot_v);
		int w = p->plotwidth + p->bnd.left - (nv_scale - iv_scale);
		if (w <= p->bnd.left) {
			continue;
		}

		attron(color);
		if (p->vertical_plotting) {
			ln->ops->vertical(p, p->win, w, h, 1);
		} else {
			ln->ops->horizon(p, p->win, h, w, 1);
		}
		attroff(color);

		/**
		 * Print the corner, like: ---+
		 *                            |
		 *                            +----
		 */
		if (prev_h != -1) {
			attron(color);
			if (prev_h > h) {
				if (p->vertical_plotting) {
					/**
					 * +---------->
					 * |
					 * |     |
					 * |   +-+
					 * |   |
					 * |
					 * `
					 */
					ln->ops->lrcorner(p, p->win, w, prev_h);
					ln->ops->ulcorner(p, p->win, w, h);
					ln->ops->horizon(p, p->win, w, h + 1,
							 prev_h - h - 1);
				} else {
					/**
					 * ^
					 * |  -+
					 * |   |
					 * |   +-
					 * |
					 * +--------->
					 *
					 * FIXME: why lrcorner and ulcorner?
					 */
					ln->ops->lrcorner(p, p->win, prev_h, w);
					ln->ops->ulcorner(p, p->win, h, w);
					ln->ops->vertical(p, p->win, h + 1, w,
							  prev_h - h - 1);
				}
			} else if (h > prev_h) {
				if (p->vertical_plotting) {
					/**
					 * +---------->
					 * |
					 * |   |
					 * |   +-+
					 * |     |
					 * |
					 * `
					 */
					ln->ops->llcorner(p, p->win, w, prev_h);
					ln->ops->urcorner(p, p->win, w, h);
					ln->ops->horizon(p, p->win, w,
							 prev_h + 1,
							 h - prev_h - 1);
				} else {
					/**
					 * ^
					 * |    +-
					 * |    |
					 * |   -+
					 * |
					 * +--------->
					 *
					 * FIXME: why urcorner and llcorner?
					 */
					ln->ops->urcorner(p, p->win, prev_h, w);
					ln->ops->llcorner(p, p->win, h, w);
					ln->ops->vertical(p, p->win, prev_h + 1,
							  w, h - prev_h - 1);
				}
			}
			attroff(color);
		}

		prev_h = h;

		if (plot_axis_curve_type_empty(p)) {
			goto print_llabel;
		}

		/* set x axis */
		if ((iv_scale - 1) % (p->vertical_plotting ? 1 : 10) == 0) {
			int y, x, n = 0;
			char buf[32];

			if (p->vertical_plotting) {
				y = w;
				x = 0;
			} else {
				y = plot_height(p) - p->bnd.bottom + 1;
				x = w;
			}
			switch (p->__line.x_type) {
			case X_TIMEVAL:
				timeval_str(&v->x_v.tv, buf);
				n = strlen(buf);
				break;
			case X_INDEX:
				n = snprintf(buf, sizeof(buf), "%ld",
					     v->x_v.idx);
				break;
			default:
				break;
			}
			mvprintw(y, x, "%s", buf);

			/* vertical plotting need update bottom boundary size */
			if (p->vertical_plotting) {
				if (p->bnd_prev_max.bottom < n) {
					p->bnd_prev_max.bottom = n;
				}
			}
		}

		/* set y axis */
		char sv[128];
		int nc;
		int sz = sizeof(sv);

		if (p->math_trans == MATH_TRANS_LOGARITHMIC) {
			nc = snprintf(sv, sz, __LOG_V(v->y_v.v, real_v));
		} else if (p->math_trans == MATH_TRANS_LOGARITHMIC10) {
			nc = snprintf(sv, sz, __LOG10_V(v->y_v.v, real_v));
		} else if (p->math_trans == MATH_TRANS_EXPONENTIAL) {
			nc = snprintf(sv, sz, __EXP_V(v->y_v.v, real_v));
		} else if (p->math_trans == MATH_TRANS_DELTA &&
			   !p->__line.enable_stacked_line_chart) {
			nc = snprintf(sv, sz,
				      __PR_LN_DELTA_V(v->next->y_v.v, v->y_v.v,
						      real_v));
		} else {
			nc = snprintf(sv, sz, "%.3f", real_v);
		}

		if (p->__line.enable_stacked_line_chart && plot_v != real_v) {
			nc += snprintf(sv + strlen(sv), sz - strlen(sv),
				       "[%.3f]", plot_v);
		}

		/* horizontal plotting need update bottom boundary size */
		if (!p->vertical_plotting) {
			if (p->bnd_prev_max.left < nc) {
				p->bnd_prev_max.left = nc;
			}
		}

		attron(color);
		if (p->vertical_plotting) {
			if (is_last_v || iv % (nc + 2) == 0) {
				/**
				 * TODO: Printing should be better here, right
				 * now, we just print last value, however.
				 */
				mvprintw(p->bnd.left - 1, h, "%s", sv);
			}
		} else {
			mvprintw(h, 0, "%s", sv);
		}
		attroff(color);

print_llabel:
		attron(color);
		if (iv + 1 + p->__line.ln_x_scale > ln_shift_count) {
			if (p->vertical_plotting) {
				int y = p->plotwidth + p->bnd.left;
				mvprintw(y, h, "%s", ln->name);
				if (p->debug) {
					mvprintw(y + 1, h, "%ld", ln->count);
					mvprintw(y + 2, h, "%.1f",
						 ln->min->y_v.v);
					mvprintw(y + 3, h, "%.1f",
						 ln->max->y_v.v);
				}
			} else {
				mvprintw(h, w + 1, "%s", ln->name);
				nc = strlen(ln->name);
				if (p->bnd_prev_max.right < nc)
					p->bnd_prev_max.right = nc;

				if (p->debug) {
					mvprintw(h + 1, w + 1, "%ld",
						 ln->count);
					mvprintw(h + 2, w + 1, "%.1f",
						 ln->min->y_v.v);
					mvprintw(h + 3, w + 1, "%.1f",
						 ln->max->y_v.v);
				}
			}
		}
		attroff(color);
	}
}

void __paint_debug_ln_label(const struct lgroup *lg, int y, int x)
{
	int i = 0;

	for_each_line(lg, ln)
	{
		chtype color = getflavor(ln->color);
		attron(color);
		if (ln->count <= 0) {
			mvprintw(i + y, x, "%d: %s: %ld", ln->id, ln->name,
				 ln->count);
		} else {
			char buf[64];

			mvprintw(i + y, x, "%d: %s: %ld %f x(%s) y(%lf~%lf)",
				 ln->id, ln->name, ln->count, ln->tail->y_v.v,
				 ln_x_range_str(lg->plot->__line.x_type,
						&ln->x_range, buf),
				 ln->min->y_v.v, ln->max->y_v.v);
		}
		attroff(color);
		i++;
	}
}

/**
 * return the number of lines be created.
 */
int plot_create_lines(struct line_plotting *p)
{
	int err = 0, n = 0;
	for_each_lgroup(p, lg)
	{
		if (!lg->ops || !lg->ops->create_lines)
			continue;
		err = lg->ops->create_lines(lg, lg->ops->arg);
		if (n < 0) {
			err = n;
			break;
		} else if (n > 0)
			n += err;
	}
	return err;
}
