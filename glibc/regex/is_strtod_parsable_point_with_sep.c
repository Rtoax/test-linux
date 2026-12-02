/**
 * Use to:
 * 1. plotcake: stdin-scatter format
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
 *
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
 * TUPLE: (F,F)
 *
 * Horizontal whitespace around the comma is optional.
 * If the tuple must be exactly "(F,F)" with no internal whitespace,
 * remove the four "[[:blank:]]*" fragments below.
 */
#define TUPLE                              \
	"\\("                              \
	"[[:blank:]]*" CORE "[[:blank:]]*" \
	","                                \
	"[[:blank:]]*" CORE "[[:blank:]]*" \
	"\\)"

/*
 * TUPLE_LIST: one or more TUPLEs separated by horizontal whitespace.
 * The first TUPLE has no leading separator here; the enclosing RECORD
 * handles leading whitespace.
 */
#define TUPLE_LIST TUPLE "([[:blank:]]*" TUPLE ")*"

/*
 * RECORD:
 *   [horizontal whitespace]*
 *   ( TUPLE_LIST )?
 *   [horizontal whitespace]*
 *   (; or newline)
 *
 * The "( TUPLE_LIST )?" part makes the number of (F,F) tuples
 * per record zero or more.
 */
#define RECORD              \
	"[[:blank:]]*"      \
	"(" TUPLE_LIST ")?" \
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
		{ "(1,2)(3,4)\n", 1 },
		{ "(1,2);(3,4)\n", 1 },
		{ "(1,2) (3,4) (5,6);\n", 1 },
		{ ";\n", 1 },
		{ "(1,2); (3,4) (5,6)\n;\n", 1 },
		{ "  (1.5, -2e3) (0x1.8p2, INF) (nan(foo), .5) ;\n", 1 },
		{ "( 1 , 2 ) (3,4);\n", 1 },
		{ "( 1 , 2 ) (3,4);\n;;;\n ", 1 },
		{ "( 1 , 2 ) (3,4);\n           ;;  ;\n ", 1 },
		{ "(1,2) (3,4)\n", 1 },
		{ "(1,2) (3,4)", 0 },
		{ "(1 2);", 0 },
		{ "(1,2;", 0 },
		{ "1,2;", 0 },
		{ "(,2);", 0 },
		{ "   \t ", 0 },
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
