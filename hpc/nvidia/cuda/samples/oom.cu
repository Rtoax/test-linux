// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#include <argp.h>
#include <stdio.h>
#include <unistd.h>
#include <cuda_runtime.h>
#include "cuda_helpers.h"

#define KiB 1024
#define MiB (KiB * 1024)
#define GiB (MiB * 1024)

const char argp_prog_doc[] = "USAGE: cuda oom [-v]\n\n";

static const struct argp_option opts[] = {
	{ "gpu", 'g', "GPU", 0, "Specify gpu, otherwise use default" },
	{ "size", 's', "SIZE", 0, "Specify alloc size of memory." },
	{ "nopf", 'n', NULL, 1, "Disable page fault" },
	{ "managed", 'm', NULL, 1,
	  "Use cudaMallocManaged() instead of cudaMalloc()" },
	{},
};

struct {
	int gpu;
	/**
	 * Actually, if not page-fault, the GPU Memory Usage still rise up, see
	 * nvidia-smi.
	 */
	bool nopagefault;
	bool managed;
	unsigned long bytes;
} env = {
	.gpu = -1,
	.nopagefault = false,
	.managed = false,
	.bytes = 0,
};

/**
 * ref: libs/str.c
 */
static unsigned long str2size(const char *str)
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

static error_t parse_arg(int key, char *arg, struct argp_state *state)
{
	switch (key) {
	case 'g':
		env.gpu = atoi(arg);
		break;
	case 'n':
		env.nopagefault = true;
		break;
	case 'm':
		env.managed = true;
		break;
	case 's':
		env.bytes = str2size(arg);
		if (env.bytes % MiB) {
			fprintf(stderr, "ERROR: size must 0x%x aliged.\n", MiB);
			exit(EXIT_FAILURE);
		}
		break;
	case ARGP_KEY_ARG:
		break;
	case ARGP_KEY_END:
		break;
	default:
		return ARGP_ERR_UNKNOWN;
	}
	return 0;
}

static const struct argp argp = {
#if __cplusplus > 201703L /* FIXME: maybe lower */
	.options = opts,
	.parser = parse_arg,
	.doc = argp_prog_doc,
#else
	opts,
	parse_arg,
	argp_prog_doc,
#endif
};

__global__ void kern_pagefault(void *mem, size_t sz)
{
	/**
	 * TODO: could use cuMemGetAllocationGranularity() get pagesize of HBM.
	 */
	for (size_t i = 0; i < sz; i += 4096) {
		*(char *)((char *)mem + i) = i % 26 + 'a';
	}
}

int main(int argc, char *argv[])
{
	int err;
	void *mem;
	size_t total = 0;

	err = argp_parse(&argp, argc, argv, 0, NULL, NULL);
	if (err) {
		fprintf(stderr, "argp_parse return %d\n", err);
		return -err;
	}

	if (env.gpu != -1) {
		CUDA_RUNTIME_CHECK_EXIT(cudaSetDevice(env.gpu));
	}

	for (;;) {
		size_t blksz = MiB;
		if (env.managed) {
			CUDA_RUNTIME_CHECK(
				cudaMallocManaged(&mem, blksz,
						  cudaMemAttachGlobal),
				break);
		} else {
			CUDA_RUNTIME_CHECK(cudaMalloc(&mem, blksz), break);
		}
		if (!env.nopagefault) {
			kern_pagefault<<<1, 1, 0>>>(mem, blksz);
		}
		total += blksz;
		printf("Alloc %ld B, %ld MiB, %ld GiB\n", total, total / MiB,
		       total / GiB);

		if (env.bytes != 0 && total >= env.bytes) {
			printf("Alloc %ld MiB done.\n", env.bytes / MiB);
			while (1) {
				sleep(1);
			}
		}
	}

	/* flush printf */
	cudaDeviceSynchronize();
	return 0;
}
