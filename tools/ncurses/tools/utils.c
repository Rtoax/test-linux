// SPDX-License-Identifier: GPL-2.0
// Copyright (C) 2026 Rong Tao. All rights reserved.
#include <errno.h>
#include <signal.h>
#include <stddef.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <sys/timerfd.h>
#include "utils.h"

unsigned long usecs(void)
{
	struct timeval tv;
	gettimeofday(&tv, NULL);
	return tv.tv_sec * 1000000UL + tv.tv_usec;
}

unsigned long nsecs(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_REALTIME, &ts);
	return ts.tv_sec * 1000000000UL + ts.tv_nsec;
}

const char *timeval_str(struct timeval *tv, char buf[32])
{
	strftime(buf, 32, "%T", localtime(&tv->tv_sec));
	return buf;
}

struct timeval max_timeval(struct timeval *tv1, struct timeval *tv2)
{
	if (tv1->tv_sec * 1000000UL + tv1->tv_usec >
	    tv2->tv_sec * 1000000UL + tv2->tv_usec)
		return *tv1;
	else
		return *tv2;
}

struct timeval diff_timeval(struct timeval *tv1, struct timeval *tv2)
{
	struct timeval diff;

	long us_diff = labs(tv1->tv_sec * 1000000LL + tv1->tv_usec -
			    tv2->tv_sec * 1000000LL + tv2->tv_usec);

	diff.tv_usec = us_diff % 1000000LL;
	diff.tv_sec = us_diff / 1000000LL;

	return diff;
}

/**
 * ref: libs/str.c
 */
unsigned long str2nsecs(const char *str)
{
	unsigned long ns = 0;
	char *endptr = NULL;

	if (!str) {
		errno = -EINVAL;
		return 0;
	}

	if (str[0] == '0' && str[1] == 'x')
		ns = strtoull(str, &endptr, 16);
	else
		ns = strtoull(str, &endptr, 10);

	if (!endptr || *endptr == '\0') {
		/* do nothing */
	} else if (!strcasecmp(endptr, "min"))
		ns *= 1000000000UL * 60;
	else if (!strcasecmp(endptr, "s"))
		ns *= 1000000000UL;
	else if (!strcasecmp(endptr, "ms"))
		ns *= 1000000UL;
	else if (!strcasecmp(endptr, "us"))
		ns *= 1000UL;
	else if (!strcasecmp(endptr, "ns"))
		ns *= 1UL;
	else {
		fprintf(stderr, "str2nsecs() is not support string format\n");
		errno = -EINVAL;
		return 0;
	}

	return ns;
}

/**
 * ref: libs/str.c
 */
unsigned long str2size(const char *str)
{
	unsigned long size = 0;

	if (!str) {
		errno = -EINVAL;
		return 0;
	}

	if (str[0] == '0' && str[1] == 'x')
		size = strtoull(str, NULL, 16);
	else
		size = strtoull(str, NULL, 10);

	if (strstr(str, "G") || strstr(str, "GB") || strstr(str, "GiB"))
		size *= GiB;
	else if (strstr(str, "M") || strstr(str, "MB") || strstr(str, "MiB"))
		size *= MiB;
	else if (strstr(str, "K") || strstr(str, "KB") || strstr(str, "KiB"))
		size *= KiB;

	return size;
}

/**
 * see test-linux libs/file.c
 */
/**
 * @buf: need free()
 * @return: -errno if failed, file size if success
 */
long alloc_buf_read_file(const char *filename, char **buf)
{
	FILE *fp = fopen(filename, "rb");
	if (!fp) {
		fprintf(stderr, "open %s failed, %m\n", filename);
		return -errno;
	}

	fseek(fp, 0, SEEK_END);
	long size = ftell(fp);
	fseek(fp, 0, SEEK_SET);

	*buf = (char *)malloc(size + 1);
	if (!buf) {
		fprintf(stderr, "alloc memory failed, %m.\n");
		fclose(fp);
		return -errno;
	}

	fread(*buf, 1, size, fp);
	(*buf)[size] = '\0';
	fclose(fp);

	return size;
}

/**
 * @nsecs: timeout nanoseconds
 * @return: timerfd, close with close(2).
 */
int new_timerfd(unsigned long nsecs)
{
	int fd;
	unsigned long secs;

	/* default 1s */
	if (nsecs == 0)
		nsecs = 1000000000UL;

	fd = timerfd_create(CLOCK_REALTIME, TFD_CLOEXEC);

	secs = nsecs / 1000000000UL;
	nsecs -= secs * 1000000000UL;

	struct itimerspec to = { { secs, nsecs }, { secs, nsecs } };
	timerfd_settime(fd, 0, &to, NULL);
	return fd;
}

/**
 * Send a signal to every process in the process group of the calling process,
 * to make sure the process preceding the pipeline exits.
 */
void broadcast_signal(int signo)
{
	kill(0, signo);
}

/**
 * Copy from test-linux/libs/str.c
 */
int strreplacech(char *str, char old_char, char new_char)
{
	if (str == NULL)
		return -EINVAL;
	if (old_char == new_char)
		return -EINVAL;

	int n = 0;
	char *p = str;
	while (p && (p = strchr(p, old_char)) != NULL) {
		*p = new_char;
		n++;
		p++;
	}
	return n;
}
