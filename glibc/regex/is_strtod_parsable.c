#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <regex.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int is_strtod_parsable(const char *str)
{
	regex_t regex;
	int ret;
	const char *pattern =
		"^[[:space:]]*"
		"[+-]?"
		"("
		"0[xX]([0-9a-fA-F]+(\\.[0-9a-fA-F]*)?|\\.[0-9a-fA-F]+)([pP][+-]?[0-9]+)?"
		"|"
		"([0-9]+(\\.[0-9]*)?|\\.[0-9]+)([eE][+-]?[0-9]+)?"
		"|"
		"(INF|INFINITY)"
		"|"
		"NAN(\\([^)]*\\))?"
		")"
		"[[:space:]]*$";

	/* REG_EXTENDED  is for ?|() */
	ret = regcomp(&regex, pattern, REG_EXTENDED | REG_ICASE);
	if (ret) {
		fprintf(stderr, "regcomp failed: %d\n", ret);
		return 0;
	}

	ret = regexec(&regex, str, 0, NULL, 0);
	regfree(&regex);

	return (ret == 0);
}

int main(void)
{
	const char *test_cases[] = {
		"3.14",	   "-2.5e10", ".5",	   "+.5E-3", "0x1.8p3",
		"0X.8P-2", "INF",     "-infinity", "nan",    "NAN(payload)",
		"  42  ",  "12..3",   "e5",	   "++1",    "0x",
		"NaN()",   "",	      "   ",	   NULL
	};

	for (int i = 0; test_cases[i]; i++) {
		printf("%-15s -> %-4s -> %lf\n", test_cases[i],
		       is_strtod_parsable(test_cases[i]) ? "YES" : "NO",
		       strtod(test_cases[i], NULL));
	}
	return 0;
}
