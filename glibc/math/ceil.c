#include <stdio.h>
#include <math.h>

int main(void)
{
#define CEIL(v) printf("%lf: ceil(%s) = %lf\n", v, #v, ceil(v))
	CEIL(16.1);
	CEIL(17 * 1.0 / 4);
	CEIL(16 * 1.0 / 4);
	CEIL((16 + 3) * 1.0 / 4);
#undef CEIL

	printf("%d\n", 17 / 4);
	printf("%d\n", 16 / 4);
	printf("%d\n", (16 + 3) / 4);

	return 0;
}
