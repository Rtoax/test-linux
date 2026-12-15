// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#include <string.h>
#include "value.h"
#include "line.h"

void set___value(struct __value *v, double x)
{
	v->v = x;
	v->log_v = signed_log_trans(x);
	v->log10_v = signed_log10_trans(x);
	v->exp_v = exp(x);
}

double get___value(const struct __value *v, enum math_trans_enum trans)
{
	double val = v->v;

	if (trans == MATH_TRANS_LOGARITHMIC)
		val = v->log_v;
	else if (trans == MATH_TRANS_LOGARITHMIC10)
		val = v->log10_v;
	else if (trans == MATH_TRANS_EXPONENTIAL)
		val = v->exp_v;
	/* MATH_TRANS_DELTA be handled in line.c */

	return val;
}

double get_ln_y_value(const struct ln_value *v, enum math_trans_enum trans)
{
	if (trans == MATH_TRANS_DELTA)
		return ln_delta_y(v);
	return get___value(&v->y_v, trans);
}

/**
 * For unbounded data streams generated in real time (containing negative, zero,
 * and positive numbers), directly taking log(x) of the original value will
 * result in a mathematical error or infinity (because x≤0 is meaningless).
 *
 * Scheme: Signed logarithmic transformation
 *
 *     y = sign(x) * log(1 + |x|)
 */
static inline double __signed_log_trans(double x, double (*fn)(double x))
{
	int sign = signbit(x) ? -1 : 1;
	return sign * fn(1 + fabs(x));
}

double signed_log_trans(double x)
{
	return __signed_log_trans(x, log);
}

double signed_log10_trans(double x)
{
	return __signed_log_trans(x, log10);
}

/**
 * if value don't have next value, NaN returned, use isnan() check.
 */
double ln_delta_y(const struct ln_value *v)
{
	if (v->next)
		return v->next->y_v.v - v->y_v.v;
	else
		/* see __paint_line() check */
		return nan("NAN");
}
