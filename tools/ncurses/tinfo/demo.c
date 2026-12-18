#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <curses.h>
#include <term.h> /* libtinfo header */
#include <termios.h> /* for raw-ish stdin mode */

int main(void)
{
	int err, cols, rows, colors;

	/**
	 * Initialize terminfo. Pass NULL as the terminal name to use the
	 * $TERM environment variable.
	 */
	if (setupterm(NULL, STDOUT_FILENO, &err) != OK) {
		fprintf(stderr, "setupterm() failed: err=%d (check $TERM)\n",
			err);
		return EXIT_FAILURE;
	}

	/**
	 * Query numeric capabilities. Returns -1 if the capability does not
	 * exist, -2 on error.
	 */
	cols = tigetnum("cols");
	rows = tigetnum("lines");
	colors = tigetnum("colors");

	printf("terminal type : %s\n", cur_term->type.term_names);
	printf("columns       : %d\n", cols);
	printf("lines         : %d\n", rows);
	printf("colors        : %d\n", colors);

	/**
	 * Query a string capability. Returns NULL if the capability is not
	 * available.
	 */
	char *clear = tigetstr("clear");
	printf("clear sequence: %s\n", clear ? clear : "(not available)");

	/**
	 * Query a parameterized string capability. "cup" means cursor position:
	 * cup(row, column).
	 */
	char *cup = tigetstr("cup");
	if (cup) {
		/**
		 * tparm() expands the capability string with the given
		 * arguments. The returned pointer points to a static buffer.
		 */
		char *seq = tparm(cup, 10, 20); /* Move to row 10, column 20 */
		printf("cup(10,20)    : %s\n", seq ? seq : "(tparm failed)");
	} else {
		printf("cup           : (not available)\n");
	}

	/* --- counter loop: print count on screen, quit on 'q' --- */
	struct termios oldt, newt;
	tcgetattr(STDIN_FILENO, &oldt);
	newt = oldt;
	newt.c_lflag &= ~(ICANON | ECHO); /* no line buffering, no echo */
	newt.c_cc[VMIN] = 0; /* non-blocking read */
	newt.c_cc[VTIME] = 0;
	tcsetattr(STDIN_FILENO, TCSANOW, &newt);

	long count = 0;
	int running = 1;
	while (running) {
		if (clear)
			tputs(clear, 1, putchar);
		if (cup) {
			char *pos = tparm(cup, 0, 0);
			if (pos)
				tputs(pos, 1, putchar);
		}
		printf("count: %ld  (press 'q' to quit)", count++);
		fflush(stdout);

		char c;
		if (read(STDIN_FILENO, &c, 1) == 1 && c == 'q')
			running = 0;

		usleep(200000); /* 0.2s between updates */
	}

	tcsetattr(STDIN_FILENO, TCSANOW, &oldt); /* restore terminal */
	/* --- end counter loop --- */

	/* Release terminfo resources. */
	del_curterm(cur_term);
	return EXIT_SUCCESS;
}
