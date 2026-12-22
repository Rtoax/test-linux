#define _DEFAULT_SOURCE
#include <sys/types.h>
#include <sys/sysmacros.h>
#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>
#include <errno.h>
#include <string.h>
#include <fcntl.h>
#include <linux/major.h>
#include "proc_helpers.h"

int main(void)
{
	struct __proc_stat child_status;

	proc_stat(getpid(), &child_status);

	printf("ChildStatus: pid    = %d\n", child_status.pid);
	printf("ChildStatus: comm   = %s\n", child_status.comm);

	/**
	 * TODO: major(child_status.ctty)=0 in podman container even pass --tty
	 * to podman-run.
	 */
	if (major(child_status.ctty) != UNIX98_PTY_SLAVE_MAJOR) {
		printf("Child is not connected to a pseudo-TTY. Unable to steal TTY, %d.\n",
		       major(child_status.ctty));
		return EINVAL;
	}

	return 0;
}
