// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
/**
 * Context is the resource container and execution boundary of the CUDA Driver
 * API.
 */
#include <stdio.h>
#include <cuda.h>
#include <cuda_runtime.h>

int main(void)
{
	CUcontext ctx;
	CUdevice device;

	cuDeviceGet(&device, 0);

#if CUDA_VERSION <= 12040
	cuCtxCreate(&ctx, 0, device);
#else
	cuCtxCreate(&ctx, NULL, 0, device);
#endif

	cuCtxSynchronize();

	cuCtxDestroy(ctx);

	return 0;
}
