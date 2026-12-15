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
