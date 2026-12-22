#include <stdio.h>

#define __unused __attribute__((unused))

int main(void)
{
	const char __unused *s1 = "hello";
	const char __unused *const s2 = "world";

	s1 = "hello";
	/* Forbidden */
	//s2 = "hello";

	return 0;
}
