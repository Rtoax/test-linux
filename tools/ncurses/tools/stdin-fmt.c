// SPDX-License-Identifier: GPL-2.0
// Copyright (C) 2026 Rong Tao. All rights reserved.
#include <ctype.h>
#include <errno.h>
#include <unistd.h>
#include <malloc.h>
#include <regex.h>
#include <stdlib.h>
#include <string.h>
#include "stdin.h"
#include "log.h"

#define DOUBLE_PATTERN                                                            \
	"([+-]?("                                                                 \
	"0[xX]([0-9a-fA-F]+(\\.[0-9a-fA-F]*)?|\\.[0-9a-fA-F]+)([pP][+-]?[0-9]+)?" \
	"|"                                                                       \
	"([0-9]+(\\.[0-9]*)?|\\.[0-9]+)([eE][+-]?[0-9]+)?"                        \
	"|"                                                                       \
	"(INFINITY|INF)"                                                          \
	"|"                                                                       \
	"NAN(\\([^)]*\\))?"                                                       \
	"))"

#define STDIN_LINE_PATTERN                                                \
	"[[:blank:]]*" DOUBLE_PATTERN "([[:blank:]]+" DOUBLE_PATTERN ")*" \
	"[[:blank:]]*[;\n]"

/**
 * TUPLE_PATTERN: (F,F)
 *
 * Horizontal whitespace around the comma is optional.
 * If the tuple must be exactly "(F,F)" with no internal whitespace,
 * remove the four "[[:blank:]]*" fragments below.
 */
#define TUPLE_PATTERN                                \
	"\\("                                        \
	"[[:blank:]]*" DOUBLE_PATTERN "[[:blank:]]*" \
	","                                          \
	"[[:blank:]]*" DOUBLE_PATTERN "[[:blank:]]*" \
	"\\)"

/**
 * TUPLE_LIST_PATTERN: one or more TUPLEs separated by horizontal whitespace.
 * The first TUPLE has no leading separator here; the enclosing RECORD
 * handles leading whitespace.
 */
#define TUPLE_LIST_PATTERN TUPLE_PATTERN "([[:blank:]]*" TUPLE_PATTERN ")*"

#define STDIN_SCATTER_PATTERN       \
	"[[:blank:]]*"              \
	"(" TUPLE_LIST_PATTERN ")?" \
	"[[:blank:]]*[;\n]"

/**
 * Returns 1 if the entire string matches, 0 otherwise.
 */
int stdin_line_buff_match_line(const char *input)
{
	regex_t regex;
	int ret;
	const char *pattern = "^(" STDIN_LINE_PATTERN ")+"
			      "[[:blank:]]*$";

	/*
	 * REG_EXTENDED is required; otherwise characters such as ? | ( ) +
	 * are not treated as extended regular expression metacharacters.
	 * REG_ICASE makes INF/NAN/0x etc. case-insensitive.
	 */
	ret = regcomp(&regex, pattern, REG_EXTENDED | REG_ICASE);
	if (ret != 0) {
		char errbuf[256];
		regerror(ret, &regex, errbuf, sizeof(errbuf));
		pc_error("regcomp failed: %s\n", errbuf);
		return 0;
	}

	ret = regexec(&regex, input, 0, NULL, 0);
	regfree(&regex);

	return (ret == 0);
}

/**
 * Returns 1 if the entire string matches, 0 otherwise.
 */
int stdin_line_buff_match_scatter(const char *input)
{
	regex_t regex;
	int ret;
	const char *pattern = "^(" STDIN_SCATTER_PATTERN ")+"
			      "[[:blank:]]*$";

	/*
	 * REG_EXTENDED is required; otherwise characters such as ? | ( ) +
	 * are not treated as extended regular expression metacharacters.
	 * REG_ICASE makes INF/NAN/0x etc. case-insensitive.
	 */
	ret = regcomp(&regex, pattern, REG_EXTENDED | REG_ICASE);
	if (ret != 0) {
		char errbuf[256];
		regerror(ret, &regex, errbuf, sizeof(errbuf));
		pc_error("regcomp failed: %s\n", errbuf);
		return 0;
	}

	ret = regexec(&regex, input, 0, NULL, 0);
	regfree(&regex);

	return (ret == 0);
}
