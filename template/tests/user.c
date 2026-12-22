#include <stdio.h>

#ifndef __stringify
#define __stringify_1(x...) #x
#define __stringify(x...) __stringify_1(x)
#endif

#define CONCAT(a, b) a##b
#define XCONCAT(a, b) CONCAT(a, b)

#ifndef CONFIG_UID
#error Not defined CONFIG_UID
#endif

#ifndef CONFIG_USER
#error Not defined CONFIG_USER
#endif

int main(void)
{
	printf("%d\n", CONFIG_UID);
	printf("%s\n", CONFIG_USER);
	return 0;
}
