// SPDX-License-Identifier: GPL-2.0
// Copyright (C) 2026 Rong Tao. All rights reserved.
/**
 * Plotting data curves in the terminal.
 *
 * The default plot is loadavg, loadavg graph of 1, 5, 15 minutes.
 *
 * see also
 * test-linux [1] scripts/loadavg.sh, plotcake [2]
 *
 * ttyplot [3] is not good enough, I don't like his drawing style.
 *
 * Some APIs upstream is test-linux [1].
 *
 * Refs:
 * [1] test-linux: https://github.com/rtoax/test-linux
 * [2] plotcake: https://github.com/rtoax/plotcake
 * [3] ttyplot: https://github.com/tenox7/ttyplot.git
 */
#include <argp.h>
#include <errno.h>
#include <fcntl.h>
#include <locale.h>
#include <stdbool.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <signal.h>
#include <sys/time.h>
#include <time.h>
#include <unistd.h>
#include <sys/epoll.h>
#include <sys/stat.h>
#include "compat.h"
#include "color.h"
#include "file.h"
#include "loadavg.h"
#include "keyboard.h"
#include "line.h"
#include "plot.h"
#include "ram.h"
#include "stdin.h"
#include "axis.h"
#include "utils.h"
#include "id-handler.h"
#include "plotcake.h"
#include "log.h"
#include "draw.h"
#include "legend.h"
#include "help.h"
#include "ansi.h"

enum {
	ARG_LOGARITHMIC = 200,
	ARG_LOGARITHMIC10,
	ARG_EXPONENTIAL,
	ARG_DELTA,
	ARG_DRAW_OPS_PRINT,
	ARG_COLORS,
	ARG_X_AXIS_INDEX,
	ARG_AXIS_CURVE_TYPE,
	ARG_WIN_BORDER_TYPE,
	ARG_DATA_BUFFER_BYTES,
	ARG_ENABLE_STACKED_LINE_CHART,
	ARG_VERTICAL_PLOTTING,
	ARG_BLACK_BACKGROUND,
	ARG_DISABLE_SHOW_LOADS,
	ARG_DISABLE_SHOW_FOOTER,
	ARG_FIFO_PATH,
};

const char argp_prog_doc[] = ANSI_BOLD
	"USAGE: " ANSI_RST "[-T|--title=<TITLE>] [-v|--verbose]\n"
	"\n" ANSI_BOLD "EXAMPLES:\n" ANSI_RST "\n" ANSI_GREEN
	"   $ plotcake        " ANSI_RST ANSI_GRAY
	"# Draw loadavg graph\n" ANSI_RST ANSI_GREEN
	"   $ plotcake -M     " ANSI_RST ANSI_GRAY
	"# Draw memory usage graph\n" ANSI_RST "\n"
	"   If data is retrieved from stdin, then \\n will be used as the delimiter\n"
	"   by default, for example:\n"
	"\n"
	"   " ANSI_GRAY "# Draw opened file number\n" ANSI_RST ANSI_GREEN
	"   $ while awk '{print $1}' /proc/sys/fs/file-nr; do\n"
	"        sleep 0.5\n"
	"     done | plotcake --title 'Opened File Number' -l 'opened'\n" ANSI_RST
	"\n"
	"   " ANSI_GRAY "# Draw one line\n" ANSI_RST ANSI_GREEN
	"   $ seq 1 1 10 | plotcake\n" ANSI_RST "   " ANSI_GRAY
	"# Draw ten line\n" ANSI_RST ANSI_GREEN
	"   $ seq -s ' ' 1 1 10 | plotcake\n" ANSI_RST "\n"
	"   " ANSI_GRAY "# Draw ten line with FIFO\n" ANSI_RST ANSI_GREEN
	"   $ plotcake --fifo a.fifo\n"
	"   $ seq -s ' ' 1 1 10 | tee a.fifo\n" ANSI_RST "\n"
	"   " ANSI_GRAY "# Work with tmux\n" ANSI_RST ANSI_GREEN
	"   $ tmux new-session -d -s plotcake plotcake [options]\n"
	"   $ tmux attach-session -t plotcake\n"
	"   $ tmux detach-client -s plotcake " ANSI_RST ANSI_GRAY
	"# Anther terminal\n" ANSI_RST "\n"
	"   " ANSI_GRAY "# Show logs:\n" ANSI_RST ANSI_GREEN
	"   $ journalctl -t plotcake -f\n" ANSI_RST "\n" ANSI_BOLD
	"SHORTCUT KEY:\n" ANSI_RST "\n"
	"   " KEY_HELP_h "\n"
	"   " KEY_HELP_l "\n"
	"   " KEY_HELP_q "\n"
	"   " KEY_HELP_r "\n"
	"   " KEY_HELP_s "\n"
	"   " KEY_HELP_t "\n"
	"   " KEY_HELP_v "\n"
	"   " KEY_HELP_x "\n"
	"   " KEY_HELP_ENTER "\n"
	"   " KEY_HELP_UP "\n"
	"   " KEY_HELP_DOWN "\n"
	"   " KEY_HELP_LEFT "\n"
	"   " KEY_HELP_RIGHT "\n"
	"\nMore to see plotcake(8)\n"
#ifdef DEBUG
	"\n"
	"\n" ANSI_RED "IN DEBUG MODE" ANSI_RST "\n"
#endif
	"\n" ANSI_BOLD "OPTIONS:" ANSI_RST;

static const struct argp_option opts[] = {
	{ "title", 'T', "TITLE", 0, "Specify title" },
	{ "xlabel", 'x', "LABEL", 0, "Specify x axis label" },
	{ "ylabel", 'y', "LABEL", 0, "Specify y axis label" },
	{ "legend", 'l', "NAME", 0,
	  "Specify line label (may be listed multiple times)" },
	{ "draw", 'D', "TYPE", 0,
	  "Specify draw types, if an invalid value is entered, the supported "
	  "draw types will be listed or use --draws show all types supported "
	  "(may be listed multiple times)" },
	{ "draws", ARG_DRAW_OPS_PRINT, NULL, 1, "Show draw types for --draw" },
	{ "color", 'C', "COLOR", 0,
	  "Specify line colors, if an invalid value is entered, the supported "
	  "line colors will be listed, can match color prefixes, such as 'r' "
	  "matching 'red' (may be listed multiple times)" },
	{ "colors", ARG_COLORS, NULL, 1, "Show line colors for --color" },
	{ "ram", 'M', NULL, 1, "Display memory curves instead of loadavg" },
	{ "interval", 'I', "TIME", 0,
	  "Specify interval time, the default unit is nanoseconds, but units "
	  "such as 'min', 's', 'ms', 'us', and 'ns' can also be used. If data "
	  "comes from stdin, this interval will limit the ploting rate." },
	{ "logarithmic", ARG_LOGARITHMIC, NULL, 1,
	  "Use natural logarithmic (shortcut " KEY_HELP_t ")" },
	{ "logarithmic10", ARG_LOGARITHMIC10, NULL, 1,
	  "Use base-10 logarithmic, the curve shape is exactly the same as "
	  "--logarithmic, only the values of the tick labels on the axes are "
	  "different (shortcut " KEY_HELP_t ")" },
	{ "exponential", ARG_EXPONENTIAL, NULL, 1,
	  "Use base-e exponential (shortcut " KEY_HELP_t ")" },
	{ "delta", ARG_DELTA, NULL, 1,
	  "Use delta value (shortcut " KEY_HELP_t "), if a stacked line chart "
	  "is plotted, the 'delta' plot type will revert to the raw data." },
	{ "tmout", 't', "TIME", 0,
	  "Specify timeout time, the default unit is nanoseconds, but units "
	  "such as 'min', 's', 'ms', 'us', and 'ns' can also be used." },
	{ "ofile", 'o', "OFILE", 0,
	  "Specify the output file name, excluding the extension." },
	{ "file", 'f', "FILE", 0,
	  "Specify input file, the format must conform to the plotcake file "
	  "format. You can run plotcake once to view the generated files (txt"
#ifdef HAVE_JSON_C
	  " and json"
#endif
	  ")." },
	{ "x-index", ARG_X_AXIS_INDEX, NULL, 1,
	  "Use index as x axis value instead of timeval (shortcut: " KEY_HELP_x
	  ")." },
	{ "axis-curve-type", ARG_AXIS_CURVE_TYPE, "TYPE", 0,
	  "Plotting draw types for coordinate axes, the supported types will "
	  "be listed or use --draws show all types supported " },
	{ "enable-stacked-line-chart", ARG_ENABLE_STACKED_LINE_CHART, NULL, 1,
	  "Create a stacked line chart; this type of chart layers multiple "
	  "data series on top of one another, illustrating both the \"overall "
	  "trend\" and the \"contribution of each individual series\" "
	  "(shortcut " KEY_HELP_s ")." },
	{ "vertical-plotting", ARG_VERTICAL_PLOTTING, NULL, 1,
	  "Generally, the x-axis is horizontal and the y-axis is vertical; "
	  "when plotting in a vertical orientation, the axes are swapped." },
	{ "black-background", ARG_BLACK_BACKGROUND, NULL, 1,
	  "The drawing uses a black background instead of a transparent one." },
	{ "win-border", ARG_WIN_BORDER_TYPE, "[utf8]", 0,
	  "Sets the border type for the pop-up window; currently, only 'utf8'"
	  " and 'auto' are supported." },
	{ "data-buffer-size", ARG_DATA_BUFFER_BYTES, "BYTES", 0,
	  "Specify data buffer size to allocate" },
	{ "fifo", ARG_FIFO_PATH, "PATH", 0, "Read data from fifo file." },
	{ "disable-show-loads", ARG_DISABLE_SHOW_LOADS, NULL, 1,
	  "Diable shows CPU loads in plot pane" },
	{ "disable-show-footer", ARG_DISABLE_SHOW_FOOTER, NULL, 1,
	  "Diable shows plot footer contains (hostname, version, debuginfo)" },
	{ "verbose", 'v', NULL, 1,
	  "Display detail (shortcut: " KEY_HELP_v ")" },
	{ "version", 'V', NULL, 1, "Display version" },
	{},
};

static int epollfd = -1;
static int stdinfd = -1;
static int fifofd = -1;
static int sig_rd_fd, sig_wr_fd;
static int ram = false;
static int verbose = false;
static int show_loads = true; /* default true */
static int show_footer = true; /* default true */
static unsigned long tmout_nsecs = 0;
static unsigned long interval_nsecs = 0;
static char *output_file_prefix = NULL;
static char *file = NULL;
static char *title = NULL;
static char *xlabel = NULL;
static char *ylabel = NULL;
static enum math_trans_enum math_trans = MATH_TRANS_NONE;
static bool enable_stacked_line_chart = false;
static bool vertical_plotting = false;
static bool black_background = false;
static enum ln_x_type x_type = X_TIMEVAL;
static enum draw_ops_type_enum axis_curve_type = DRAW_OPS_UNICODE_THIN_LINE;
static enum win_border_type win_border_type = WIN_BORDER_TYPE_DEFAULT;
static char *fifo_path = NULL;

static struct plot plot = { 0 };
static struct keyboard keyboard = { 0 };

static char *data_buffer = NULL;
static unsigned long data_buffer_size = 512;

void sig_handler(int signo)
{
	int ret, saved_errno = errno;
	do {
		ret = write(sig_wr_fd, &signo, 1);
	} while ((ret == -1) && (errno == EINTR));
	errno = saved_errno;
}

static error_t parse_arg(int opt, char *arg, struct argp_state *state)
{
	int err = 0;

	switch (opt) {
	case 'T':
		title = arg;
		break;
	case 'l':
		err = err ?: enqueue_legend(arg);
		break;
	case 'D':
		if (!draw_ops_has_name(arg))
			err = -EINVAL;
		err = err ?: enqueue_draw_ops(draw_ops_name2type(arg));
		break;
	case ARG_AXIS_CURVE_TYPE:
		if (!draw_ops_has_name(arg))
			err = -EINVAL;
		axis_curve_type = draw_ops_name2type(arg);
		break;
	case ARG_WIN_BORDER_TYPE:
		if (!strcmp(arg, "utf8")) {
			win_border_type = WIN_BORDER_TYPE_UTF8;
		} else {
			fprintf(stderr,
				"--win-border not support '%s', see --help\n",
				arg);
			exit(EXIT_FAILURE);
		}
		break;
	case 'C':
		if (!data_color_hasname(arg))
			err = -EINVAL;
		err = err ?: enqueue_data_color(data_color_name2num(arg));
		break;
	case 'x':
		xlabel = arg;
		break;
	case 'y':
		ylabel = arg;
		break;
	case 't':
		tmout_nsecs = str2nsecs(arg);
		if (tmout_nsecs == 0) {
			fprintf(stderr, "ERROR: bad -t value\n");
			err = -EINVAL;
		}
		break;
	case ARG_LOGARITHMIC:
		math_trans = MATH_TRANS_LOGARITHMIC;
		break;
	case ARG_LOGARITHMIC10:
		math_trans = MATH_TRANS_LOGARITHMIC10;
		break;
	case ARG_EXPONENTIAL:
		math_trans = MATH_TRANS_EXPONENTIAL;
		break;
	case ARG_DELTA:
		math_trans = MATH_TRANS_DELTA;
		break;
	case ARG_ENABLE_STACKED_LINE_CHART:
		enable_stacked_line_chart = true;
		break;
	case ARG_VERTICAL_PLOTTING:
		vertical_plotting = true;
		break;
	case ARG_BLACK_BACKGROUND:
		black_background = true;
		break;
	case ARG_DRAW_OPS_PRINT:
		draw_ops_print_names(stdout);
		exit(EXIT_SUCCESS);
		break;
	case ARG_COLORS:
		data_color_print_names(stdout);
		exit(EXIT_SUCCESS);
		break;
	case ARG_X_AXIS_INDEX:
		x_type = X_INDEX;
		break;
	case ARG_DATA_BUFFER_BYTES:
		data_buffer_size = str2size(arg);
		if (data_buffer_size == 0 || data_buffer_size < 16) {
			fprintf(stderr,
				"ERROR: bad data buffer size, better >= 16\n");
			err = -EINVAL;
		}
		break;
	case ARG_FIFO_PATH:
		fifo_path = strdup(arg);
		break;
	case ARG_DISABLE_SHOW_LOADS:
		show_loads = false;
		break;
	case ARG_DISABLE_SHOW_FOOTER:
		show_footer = false;
		break;
	case 'I':
		interval_nsecs = str2nsecs(arg);
		if (interval_nsecs == 0) {
			fprintf(stderr, "ERROR: bad -I interval value\n");
			err = -EINVAL;
		}
		break;
	case 'M':
		ram = true;
		break;
	case 'f':
		file = strdup(arg);
		break;
	case 'o':
		output_file_prefix = strdup(arg);
		break;
	case 'v':
		verbose = true;
		break;
	case 'V':
		printf("%s %s\n", GIT_REPO, MY_VERSION);
		exit(EXIT_SUCCESS);
		break;
	case ARGP_KEY_ARG:
		break;
	case ARGP_KEY_END:
		break;
	default:
		return ARGP_ERR_UNKNOWN;
	}
	return err;
}

static const struct argp argp = {
	.options = opts,
	.parser = parse_arg,
	.doc = argp_prog_doc,
};

static int update_data_and_check_interval(struct plot *p)
{
	static unsigned long last_plot_usecs = 0;

	if (last_plot_usecs == 0) {
		/**
		 * '- interval_nsecs' means the first data update is required,
		 * and we don't want the first data update to wait for the
		 * interval.
		 */
		last_plot_usecs = usecs() - interval_nsecs;
	}

	if ((usecs() - last_plot_usecs) * 1000UL >= interval_nsecs) {
		plot_update_lines(&plot);
		last_plot_usecs = usecs();
		return 0;
	}
	return 1;
}

int plotcake_poll_add_fd(int fd)
{
	struct epoll_event event;
	event.data.fd = fd;
	event.events = EPOLLIN;
	return epoll_ctl(epollfd, EPOLL_CTL_ADD, fd, &event);
}

int plotcake_poll_del_fd(int fd)
{
	return epoll_ctl(epollfd, EPOLL_CTL_DEL, fd, NULL);
}

struct loop_arg {
	bool redraw;
	bool should_end;
	struct plot *plot;
};

static int tmout_handler(long fd, void *arg)
{
	uint64_t exp;
	read(fd, &exp, sizeof(exp));
	broadcast_signal(SIGINT);
	/**
	 * Note that we should not set should_end=true, because SIGINT will
	 * trigger sig_handler(), sig_handler() write SIGINT to pipe, then,
	 * sig_rd_handler() will handle SIGINT and set should_end=true.
	 */
	return 0;
}

static int fresher_handler(long fd, void *arg)
{
	struct loop_arg *a = arg;
	uint64_t exp;
	read(fd, &exp, sizeof(exp));
	a->redraw = true;
	update_data_and_check_interval(a->plot);
	return 0;
}

static int key_handler(long fd, void *arg)
{
	int count = 0;
	struct loop_arg *a = arg;
	a->redraw = false;
	struct plot *plot = a->plot;

	/**
	 * open("/dev/tty")
	 */
	if (fd != STDIN_FILENO) {
		int key = 0;
		count = read(fd, &key, sizeof(key));
		if (count > 0) {
			/* convert to ncurses KEY */
			switch (key) {
			case 0x444f1b:
			case 0x445b1b:
				key = KEY_LEFT;
				break;
			case 0x434f1b:
			case 0x435b1b:
				key = KEY_RIGHT;
				break;
			case 0x424f1b:
			case 0x425b1b:
				key = KEY_DOWN;
				break;
			case 0x414f1b:
			case 0x415b1b:
				key = KEY_UP;
				break;
			default:
				/* Handle more here */
				break;
			}
			plot->kb->current_key = key;
		} else {
			plot->kb->current_key = ERR;
		}
	} else {
		/**
		 * STDIN_FILENO
		 */
		/* need keypad() and nodelay() */
		plot->kb->current_key = wgetch(plot->win);
		count = 1;
	}

	if (plot->kb->current_key != ERR) {
		plot->kb->cnt.total += count;
		switch (plot->kb->current_key) {
		case KEY_LEFT:
			plot->kb->cnt.left++;
			a->redraw = true;
			break;
		case KEY_RIGHT:
			plot->kb->cnt.right++;
			a->redraw = true;
			break;
		case KEY_UP:
			plot->kb->cnt.up++;
			a->redraw = true;
			break;
		case KEY_DOWN:
			plot->kb->cnt.down++;
			a->redraw = true;
			break;
		case 'q': /* quit */
			broadcast_signal(SIGINT);
			a->should_end = true;
			break;
		case 'v': /* verbose mode switch */
			plot->kb->cnt.v++;
			verbose = !verbose;
			plot->debug = verbose;
			plot->switch_debug = true;
			a->redraw = true;
			break;
		case 'r': /* reset plot */
			plot->kb->cnt.r++;
			a->redraw = true;
			break;
		/* enable/disable stacked line chart */
		case 's':
			plot->kb->cnt.s++;
			a->redraw = true;
			break;
		/* select numerical scaling type */
		case 't':
			plot->kb->cnt.t++;
			a->redraw = true;
			break;
		case 'h': /* help */
			plot->kb->cnt.h++;
			a->redraw = true;
			break;
		case 'l': /* list line labels */
			plot->kb->cnt.l++;
			a->redraw = true;
			break;
		/* x axis type */
		case 'x':
			plot->kb->cnt.x++;
			a->redraw = true;
			break;
		/**
		 * Sometimes, the arrow keys can accidentally trigger Esc,
		 * which causes the program to exit, so plotcake should ignore
		 * the Esc key like the 'top' command.
		 */
		case 27: /* Esc, 0x1B, 033, ^[ */
		case 13: /* enter */
		case KEY_ENTER:
			plot->kb->cnt.enter++;
			a->redraw = true;
			break;
		}
	}
	return 0;
}

static void close_stdinfd(void)
{
	if (stdinfd != -1) {
		close(stdinfd);
		stdinfd = -1;
	}
}

static void close_fifofd(void)
{
	if (fifofd != -1) {
		close(fifofd);
		fifofd = -1;
	}
}

static int sig_rd_handler(long fd, void *arg)
{
	unsigned char signo;
	struct loop_arg *a = arg;
	struct plot *plot = a->plot;

	a->redraw = false;

	const ssize_t cnt = read(fd, &signo, 1);
	if (cnt <= 0) {
		return -errno;
	}

	if (signo == SIGINT) {
		/* close stdinfd (the pipe read peer) as early as possible. */
		close_stdinfd();
		close_fifofd();
		a->should_end = true;
	} else if (signo == SIGWINCH) {
		endwin();
		plot->win = initscr();
		werase(plot->win);
		wrefresh(plot->win);
		plot_update_size(plot, false);
		a->redraw = true;
	}
	return 0;
}

static int __data_handler(const char *name, long fd, void *arg)
{
	struct loop_arg *a = arg;
	struct plot *plot = a->plot;

	a->redraw = false;

	memset(data_buffer, 0, data_buffer_size);
	ssize_t cnt = read(fd, data_buffer, data_buffer_size);
	if (cnt > 0) {
		if (data_buffer[0] == '\0') {
			pc_warning("Stdin read empty string.\n");
			return 0;
		}
		pc_debug("data read: '%s'\n", data_buffer);
		if (!strncmp("EOFQUIT", data_buffer, 7)) {
			pc_warning(
				"data read: 'EOFQUIT' cause plotcake quit!\n");
			broadcast_signal(SIGINT);
			a->should_end = true;
		}
		update_data_and_check_interval(plot);
		a->redraw = true;
	} else if (cnt == 0 && fd == stdinfd) { /* EOF of stdin */
		/**
		 * When running `echo 1 | ./plotcake`, the write end of the pipe
		 * is closed, causing `stdin` (file descriptor 0) to reach an
		 * EOF state. In Linux, `epoll` will continuously report
		 * `EPOLLHUP` (often accompanied by `EPOLLIN`) for the pipe.
		 * Since `EPOLLHUP` is level-triggered and does not require
		 * explicit registration, `epoll_wait` will return immediately
		 * as long as the file descriptor remains in the `epoll` set.
		 * Consequently, `read` returns 0, the loop continues, and the
		 * CPU usage spikes to 100%.
		 *
		 * Fix: The key is that whenever `read` returns 0 (EOF) or an
		 * unrecoverable error, we must remove the file descriptor from
		 * the `epoll` set using `EPOLL_CTL_DEL` and stop monitoring it.
		 */
		plotcake_poll_del_fd(fd);
	} else if (cnt == 0 && fd == fifofd) { /* EOF of fifo */
		/**
		 * When a FIFO is opened with O_RDWR, the statements here will
		 * never be executed.
		 */
		pc_error("fifo: no writer now (EOF), waiting...\n");
		return 0;
	} else {
		pc_warning("read=%ld from %s %d failed, '%s'\n", cnt, name,
			   (int)fd, strerror(errno));
	}
	return 0;
}

static int stdinfd_handler(long fd, void *arg)
{
	return __data_handler("stdin", fd, arg);
}

static int fifofd_handler(long fd, void *arg)
{
	return __data_handler("fifo", fd, arg);
}

int main(int argc, char *argv[])
{
	int err = 0;
	int freshtimerfd, keyfd, tmout_exit_fd;
	int sigpipe[2];
	struct loop_arg loop_arg;

	err = argp_parse(&argp, argc, argv, 0, NULL, NULL);
	if (err) {
		fprintf(stderr, "args parse failed %d, %s\n", err,
			strerror(-err));
		return err;
	}

	epollfd = epoll_create(1);

	init_syslog();
	keyboard_init(&keyboard);
	err = plot_init(&plot, &keyboard, file, verbose, show_loads,
			show_footer, x_type, axis_curve_type, win_border_type);
	if (err) {
		fprintf(stderr, "plot init failed, %s\n", strerror(-err));
		return err;
	}

	setlocale(LC_ALL, "");

	signal(SIGINT, sig_handler);
	signal(SIGWINCH, sig_handler);

	if (pipe(sigpipe) != 0) {
		perror("pipe");
		exit(EXIT_FAILURE);
	}

	sig_rd_fd = sigpipe[0];
	sig_wr_fd = sigpipe[1];

	tmout_exit_fd = freshtimerfd = keyfd = stdinfd = fifofd = -1;

	loop_arg.redraw = false;
	loop_arg.should_end = false;
	loop_arg.plot = &plot;

	/**
	 * If stdin is redirected, open the terminal for key press.
	 *
	 * When we use stdin to pass data, we need to directly open the tty
	 * device to read the keyboard. for example:
	 *
	 *   $ while sleep 1; echo 1; done | plotcake
	 */
	if (!isatty(STDIN_FILENO)) {
		keyfd = open("/dev/tty", O_RDONLY);
		if (keyfd == -1) {
			fprintf(stderr, "ERROR: open /dev/tty failed, %m\n");
			exit(EXIT_FAILURE);
		}
		stdinfd = STDIN_FILENO;

		/**
		 * The data in stdin may be completely different from the data
		 * in the file, so this is prohibited.
		 *
		 * TODO: Perhaps we could add a parameter, such as
		 * `--allow-stdin-and-file`, to allow users to do so.
		 */
		if (file) {
			fprintf(stderr,
				"ERROR: not support stdin-input and file-input at the same time.\n");
			exit(EXIT_FAILURE);
		}
	} else {
		keyfd = STDIN_FILENO;
	}

	plotcake_poll_add_fd(keyfd);
	register_id(NULL, keyfd, key_handler, &loop_arg);

	if (stdinfd != -1) {
		plotcake_poll_add_fd(stdinfd);
		register_id(NULL, stdinfd, stdinfd_handler, &loop_arg);
	}

	if (fifo_path) {
		err = mkfifo(fifo_path, 0666);
		if (err == -1) {
			fprintf(stderr, "ERROR: mkfifo %s failed, %m\n",
				fifo_path);
			goto end;
		}
		/**
		 * @O_RDWR: When there is no writer, `poll` considers the FIFO
		 * "readable" (because a `read` operation will immediately
		 * return 0). Consequently, a level-triggered `poll` will cause
		 * your handler to be invoked hundreds of thousands of times per
		 * second, resulting in a "busy loop".
		 *
		 * `O_RDWR` means your process acts as both a reader and a
		 * writer. As long as your process keeps this file descriptor
		 * open, the FIFO will always have at least one writer—namely,
		 * your own process.
		 *
		 * An EOF condition for a FIFO (signaled when `read()` returns
		 * 0) occurs only when no process holds a file descriptor for
		 * the write end of the FIFO. Since your process itself holds
		 * the write end, this condition can never be met; therefore,
		 * `read()` will never return 0 to indicate EOF.
		 */
		fifofd = open(fifo_path, O_RDWR | O_NONBLOCK);
		if (fifofd == -1) {
			fprintf(stderr, "ERROR: open fifo %s failed, %m\n",
				fifo_path);
			goto end;
		}
		pc_debug("mkfifo = %d\n", fifofd);
		plotcake_poll_add_fd(fifofd);
		register_id(NULL, fifofd, fifofd_handler, &loop_arg);
	}

	if (stdinfd == -1 && fifofd == -1) {
		/**
		 * Note: When we read data from stdin, we no longer need this
		 * timer to trigger the update.
		 *
		 * TODO: Perhaps we should support allowing the drawing to
		 * continue for stdin if plot/line information matched.
		 */
		freshtimerfd = new_timerfd(interval_nsecs);
		plotcake_poll_add_fd(freshtimerfd);
		register_id(NULL, freshtimerfd, fresher_handler, &loop_arg);
	}

	if (tmout_nsecs != 0) {
		tmout_exit_fd = new_timerfd(tmout_nsecs);
		plotcake_poll_add_fd(tmout_exit_fd);
		register_id(NULL, tmout_exit_fd, tmout_handler, NULL);
	}

	plotcake_poll_add_fd(sig_rd_fd);
	register_id(NULL, sig_rd_fd, sig_rd_handler, &loop_arg);

	/* curses start from here */

	plot.win = initscr();
	cbreak();
	noecho();
	nonl();

	curs_set(0);

	/* make wgetch() return KEY_xxx, and non-blocking */
	keypad(plot.win, TRUE);
	nodelay(plot.win, TRUE);

	init_flavor(!black_background);

	plot.math_trans = math_trans;
	set_stacked_line_chart(&plot, enable_stacked_line_chart);
	plot.vertical_plotting = vertical_plotting;

	if (stdinfd == -1 && fifofd == -1) {
		if (!file && ram) {
			set_plot_title(&plot, title ?: "Memory Usage");
			set_plot_ylabel(&plot, ylabel ?: "Size(GiB)");
			plot_add_lgroup(&plot, &lg_ram, NULL);
		} else if (!file) {
			set_plot_title(&plot, title ?: "Loadavg");
			set_plot_ylabel(&plot, ylabel ?: "Load");
			plot_add_lgroup(&plot, &lg_loadavg, NULL);
		}
	} else {
		data_buffer = malloc(data_buffer_size);

		struct stdin_arg stdarg = {
			.nline = 1, /* at least one line */
			.line_buff = data_buffer,
		};
		set_plot_title(&plot, title ?: "Data");
		set_plot_ylabel(&plot, ylabel ?: "Value");
		plot_add_lgroup(&plot, &lg_stdin, &stdarg);
	}
	if (xlabel) {
		set_plot_xlabel(&plot, xlabel);
	}

	/* Read from 'file' instead of line group */
	if (!file) {
		bool use_data = stdinfd != -1 || fifofd != -1;
		plot_create_lines(&plot.__line);
		if (!use_data) {
			plot_update_lines(&plot);
		}
	}
	plot_update_size(&plot, true);
	plot_redraw(&plot);

	/* main loop */
	struct epoll_event epollevents[16];
	while (1) {
		loop_arg.redraw = false;
		int nfds = epoll_wait(epollfd, epollevents, 16, -1);
		for (int i = 0; i < nfds; i++) {
			int cur_fd = epollevents[i].data.fd;
			if (handle_id(NULL, cur_fd) == -ENOENT) {
				continue;
			}

			if (loop_arg.should_end) {
				goto end;
			}

			if (loop_arg.redraw) {
				plot_redraw(&plot);
			}
		}
	}

end:
	close_stdinfd();
	if (data_buffer) {
		free(data_buffer);
		data_buffer = NULL;
	}
	if (fifo_path) {
		if (fifofd != -1) {
			unlink(fifo_path);
		}
		free(fifo_path);
	}
	close_fifofd();
	if (freshtimerfd != -1)
		close(freshtimerfd);
	if (tmout_exit_fd != -1)
		close(tmout_exit_fd);
	if (keyfd != STDIN_FILENO && keyfd != -1)
		close(keyfd);
	close(sig_rd_fd);
	close(sig_wr_fd);
	close(epollfd);

	close_syslog();

	endwin();

	if (file)
		free(file);

	if (verbose) {
		struct plot *_p = &plot;
		fprintf(stderr, PLOT_INF0_FMT "\n", PLOT_INF0_ARG(_p));
		if (_p->plot_type == PLOT_TYPE_LINE) {
			fprintf(stderr, __LINE_INF0_FMT "\n",
				__LINE_INF0_ARG(_p));
		} else {
			/* TODO: add scatter */
		}
		fprintf(stderr, KEYBOARD_INF0_FMT "\n",
			KEYBOARD_INF0_ARG(_p->kb));
	}
	save_plot(&plot, output_file_prefix);
	if (output_file_prefix)
		free(output_file_prefix);
	plot_free_warn_logs(&plot);
	plot_destroy(&plot);
	release_id_handle(NULL);
	return 0;
}
