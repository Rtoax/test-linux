// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2025-2026 Rong Tao. All rights reserved. */
#include <stdio.h>
#include <cuda.h>
#include "cuda_helpers.h"

#if defined(HAVE_HPCC)
#define MODULE_CUBIN	".output/hello.hpcc.devbin"
#elif defined(HAVE_HIP)
#define MODULE_CUBIN	".output/parallel.hip_fatbin"
#else
#define MODULE_CUBIN	".output/hello.cu.cubin"
#endif
#define MODULE_FUNC	"_Z10kern_func1Pv"

int main(void)
{
	CUmodule mod;
	CUdevice dev;
	CUfunction func;
	CUcontext ctx;

	CHECK_CUDA_ERROR_EXIT(cuInit(0));
	CHECK_CUDA_ERROR_EXIT(cuDeviceGet(&dev, 0));
	CHECK_CUDA_ERROR_EXIT(
#if CUDA_VERSION <= 12040
		cuCtxCreate(&ctx, 0, dev)
#else
		cuCtxCreate(&ctx, 0, 0, dev)
#endif
	);

	CHECK_CUDA_ERROR_EXIT(cuModuleLoad(&mod, MODULE_CUBIN));
	CHECK_CUDA_ERROR_EXIT(cuModuleGetFunction(&func, mod, MODULE_FUNC));

#if 0 // TODO
	CHECK_CUDA_ERROR_EXIT(
		cuLaunchKernel(func, 1, 1, 1, 1, 1, 1, 0, NULL, NULL, NULL));
#endif

	cuCtxDestroy(ctx);
	return 0;
}
