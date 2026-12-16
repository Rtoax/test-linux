/**
 * restrict: 限制；约束；阻碍；束缚
 *
 * __restrict: since C99
 */
#include <stdio.h>

int foo(int *restrict p)
{
	int *ip = p;
	*ip = 18;
	return 0;
}

int bar(int *__restrict p)
{
	return 0;
}

int main(void)
{
	int a = 0;
	foo(&a);
	bar(&a);
	return 0;
}
