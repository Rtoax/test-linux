/**
 * Use to:
 * 1. plotcake: stdin-line format
 */
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <regex.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/*
 * CORE: the core numeric format that strtod() can parse, without
 * leading or trailing whitespace.
 * Supports:
 *   decimal floating point, hexadecimal floating point,
 *   INF/INFINITY, NAN/NAN(payload)
 */
#define CORE                                                                      \
	"([+-]?("                                                                 \
	"0[xX]([0-9a-fA-F]+(\\.[0-9a-fA-F]*)?|\\.[0-9a-fA-F]+)([pP][+-]?[0-9]+)?" \
	"|"                                                                       \
	"([0-9]+(\\.[0-9]*)?|\\.[0-9]+)([eE][+-]?[0-9]+)?"                        \
	"|"                                                                       \
	"(INFINITY|INF)"                                                          \
	"|"                                                                       \
	"NAN(\\([^)]*\\))?"                                                       \
	"))"

/*
 * A single record:
 *   [horizontal whitespace]* F ([horizontal whitespace]+ F)*
 *   [horizontal whitespace]* (; or newline)
 *
 * Notes:
 *   [[:blank:]] matches only spaces and tabs, not newlines.
 *   A newline is used only as the record separator Sep.
 */
#define RECORD                                        \
	"[[:blank:]]*" CORE "([[:blank:]]+" CORE ")*" \
	"[[:blank:]]*[;\n]"

/*
 * Overall:
 *   (RECORD)+ [horizontal whitespace]*
 *
 * Returns 1 if the entire string matches, 0 otherwise.
 */
int match_records(const char *input)
{
	regex_t regex;
	int ret;
	const char *pattern = "^(" RECORD ")+"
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
		fprintf(stderr, "regcomp failed: %s\n", errbuf);
		return 0;
	}

	ret = regexec(&regex, input, 0, NULL, 0);
	regfree(&regex);

	return (ret == 0);
}

int main(void)
{
	const struct {
		char *s;
		int match;
	} tests[] = {
		{ "1 2 3;4 5 6\n", 1 },
		{ "1;2\n3\n", 1 },
		{ "1;2 3\n4 5 6;7\n", 1 },
		{ "  1.5  -2e3 0x1.8p2 ; \tINF nan(foo) .5\n", 1 },
		{ "1 2;   3 4\n", 1 },
		{ "1 2 -3; 1        \n   3 4\n", 1 },
		{ "                  1 2 -3; 1        \n   3 4\n     ", 1 },
		{ "1 2 3\n4 5 6", 0 },
		{ "1;;2\n", 0 },
		{ "   \t \n", 0 },
		{ "1 2 3;\n4 5 6\n", 0 },
		{ "", 0 },
		{ NULL, 0 },
	};

	for (int i = 0; tests[i].s != NULL; i++) {
		int match = match_records(tests[i].s);
		if (match != tests[i].match) {
			fprintf(stderr, "'%s' is match failed.\n", tests[i].s);
			exit(EXIT_FAILURE);
		}
	}

	return 0;
}
