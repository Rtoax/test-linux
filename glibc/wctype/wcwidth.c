/**
 * int wcwidth(wchar_t wc);
 *
 * determine columns needed for a wide character.
 */
#define _XOPEN_SOURCE
#include <stdio.h>
#include <stddef.h> /* wchar_t */
#include <wchar.h>

int main(void)
{
	wchar_t wc = L'2';

	printf("wcwidth %d\n", wcwidth(wc));

	return 0;
}
