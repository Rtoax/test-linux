// SPDX-License-Identifier: GPL-2.0-or-later
/* Copyright (C) 2022-2026 Rong Tao. All rights reserved. */
#include <stdarg.h>
#include <libgen.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "log.h"

enum color_enum lv2color(int lv)
{
	switch (lv) {
	case LOG_EMERG:
	case LOG_ALERT:
	case LOG_CRIT:
	case LOG_ERR:
		return C_RED;
	case LOG_WARNING:
		return C_MAGENTA;
	case LOG_NOTICE:
		return C_WHITE;
	case LOG_INFO:
	case LOG_DEBUG:
	default:
		return C_UNKNOWN;
	}
}

const char *lvname(int lv)
{
	switch (lv) {
	case LOG_EMERG:
		return "EMERG";
	case LOG_ALERT:
		return "ALERT";
	case LOG_CRIT:
		return "CRIT ";
	case LOG_ERR:
		return "ERROR";
	case LOG_WARNING:
		return "WARN ";
	case LOG_NOTICE:
		return "NOTIC";
	case LOG_INFO:
		return "INFO ";
	case LOG_DEBUG:
		return "DEBUG";
	default:
		return "?????";
	}
}

void init_syslog(void)
{
	setlogmask(LOG_UPTO(LOG_DEBUG));
	/**
	 * Show with:
	 * 1. systemd: $ journalctl -t plotcake -f
	 */
	openlog("plotcake", LOG_CONS | LOG_PID | LOG_NDELAY, LOG_LOCAL1);
}

void close_syslog(void)
{
	closelog();
}

__printf(5, 6) void pc_log(int level, const char *file, const char *func,
			   unsigned long int line, char *fmt, ...)
{
	va_list va;
	va_start(va, fmt);
	vsyslog(level, fmt, va);
	va_end(va);
}
