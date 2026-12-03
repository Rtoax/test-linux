#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <unistd.h>

int main(void)
{
	int fd = mkfifoat(AT_FDCWD, "mkfifoat.tmp", 0666);
	if (fd == -1) {
		fprintf(stderr, "mkfifoat: %m\n");
		return -errno;
	}
	unlink("mkfifoat.tmp");
	return 0;
}
