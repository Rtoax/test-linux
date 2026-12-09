// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <malloc.h>
#include <time.h>
#include <unistd.h>
#define __USE_HIP_V2__
#include <cuda_runtime.h>
#include <cublas_v2.h>

int main(int argc, char *argv[])
{
	int8_t *dev, *host;
	int x = 10, y = 10;

	cudaMalloc(&dev, x * y * sizeof(int8_t));
	host = (int8_t *)malloc(x * y * sizeof(int8_t));

	memset(host, 0xff, x * y * sizeof(int8_t));
	cublasSetMatrix(x, y, sizeof(int8_t), host, x, dev, x);

	cudaFree(dev);
	free(host);

	return 0;
}
