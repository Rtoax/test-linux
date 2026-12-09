/**
 * Note: attribute constructor and destructor is works in both dynamic and
 * static libraries.
 *
 * Execute procedure: _start() -> ctors -> main() -> dtors
 */

#include <stdio.h>
#include <stdlib.h>
#include <signal.h>

#define debug() do { \
		printf("[%s:%s %d]\n", __FILE__, __func__, __LINE__); \
	} while(0)

void sig_handler(int signo)
{
	printf("Catch signal.\n");
	exit(0);
}

/**
 * error: constructor priorities from 0 to 100 are reserved for the
 * implementation [-Werror=prio-ctor-dtor]
 */
#ifdef ERROR
void __attribute__((constructor(100))) before0(void)
{
	debug();
}
#endif
void __attribute__((constructor(101))) before1(void) /* call first */
{
	debug();
}
void __attribute__((constructor(102))) before2(void)
{
	debug();
}
void __attribute__((constructor(103))) before3(void)
{
	debug();
}
void __attribute__((constructor)) before(void) /* call last */
{
	debug();
}

void __attribute__((destructor)) after(void) /* call first */
{
	debug();
}
void __attribute__((destructor(102))) after2(void)
{
	debug();
}
void __attribute__((destructor(101))) after1(void) /* call last */
{
	debug();
}

int main(void)
{
	signal(SIGINT, sig_handler);

	debug();
	raise(SIGINT);

	/**
	 * The dtor still running after main
	 */
	exit(0);
	return 0;
}
