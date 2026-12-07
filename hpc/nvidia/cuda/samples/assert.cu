// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#include <assert.h>
#include <stdio.h>
#include <stdbool.h>
#include <cuda_runtime.h>
#include "cuda_helpers.h"

extern "C" __global__ void assert_kernel(bool v)
{
	assert(v);
}

int main(void)
{
	assert_kernel<<<1, 1, 0>>>(false);
	/* flush printf */
	CUDA_RUNTIME_CHECK_EXIT(cudaDeviceSynchronize());
	return 0;
}
