#include <stdio.h>
#include <termios.h>

int main(void)
{
	struct termios t;
	speed_t speedo, speedi;

	tcgetattr(fileno(stdout), &t);

	speedo = cfgetospeed(&t);
	printf("%d\n", speedo);

	speedi = cfgetispeed(&t);
	printf("%d\n", speedi);

	return 0;
}
