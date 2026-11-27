// SPDX-License-Identifier: GPL-2.0
// Copyright (C) 2026 Rong Tao. All rights reserved.
#include <errno.h>
#include <stdlib.h>
#include <unistd.h>
#include "line.h"
#include "plot.h"
#include "loadavg.h"

static int loadavg_create_lines(struct lgroup *lg, void *arg)
{
	int n = 0;

	n = new_line(lg, "load1", nextdata_color(C_RED)) ? n + 1 : -EEXIST;
	if (n < 0)
		goto done;
	n = new_line(lg, "load5", nextdata_color(C_GREEN)) ? n + 1 : -EEXIST;
	if (n < 0)
		goto done;
	n = new_line(lg, "load15", nextdata_color(C_BLUE)) ? n + 1 : -EEXIST;
	if (n < 0)
		goto done;
done:
	return n;
}

int get_loads(double avg[3])
{
	/* or use sysinfo(2) */
	return getloadavg(avg, 3);
}

static void loadavg_update_lines(struct lgroup *lg, void *arg)
{
	double avg[3];
	int i = 0;

	get_loads(avg);

	for_each_line(lg, line)
	{
		line_add_value(line, avg[i], -1, NULL);
		i++;
	}
}

static void loadavg_debug_lines(const struct lgroup *lg, void *arg)
{
	struct plot *p = lg->plot;
	__paint_debug_ln_label(
		lg, (p->vertical_plotting ? p->bnd.left : p->bnd.top) + 1,
		(p->vertical_plotting ? p->bnd.bottom : p->bnd.left) + 1);
}

static struct lgroup_operations loadavg_ops = {
	.create_lines = loadavg_create_lines,
	.update_lines = loadavg_update_lines,
	.debug_lines = loadavg_debug_lines,
};

struct lgroup lg_loadavg = {
	.name = "loadavg",
	.ops = &loadavg_ops,
};
