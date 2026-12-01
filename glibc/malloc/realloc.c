#include <stdio.h>
#include <stdlib.h>
#include <malloc.h>

void test1(void)
{
	int *a;

	a = malloc(12);
	a = realloc(a, 20);
	free(a);
	a = NULL;

	a = realloc(NULL, 20);
	a[1] = 9;
	free(a);
}

void test2(void)
{
	void *p = NULL;
	p = realloc(p, 8);
	p = realloc(p, 16);
	p = realloc(p, 24);
	p = realloc(p, 32);
	free(p);
}

int main(void)
{
	test1();
	test2();
	return 0;
}
