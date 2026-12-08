/* SPDX-License-Identifier: GPL-3.0 */
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
/**
 * Refs:
 * - https://docs.nvidia.com/cuda/cuda-compiler-driver-nvcc/index.html
 */
#include <stdio.h>

int main(void)
{
#define Pd(v) printf("%-16s = %d\n", #v, v);
#ifdef __NVCC__
	Pd(__NVCC__);
#endif
#ifdef __CUDACC__
	Pd(__CUDACC__);
#endif
#ifdef __CUDACC_RDC__ /* -rdc=false,true */
	Pd(__CUDACC_RDC__);
#endif
#ifdef __CUDACC_EWP__
	Pd(__CUDACC_EWP__);
#endif
#ifdef __CUDACC_TILE__
	Pd(__CUDACC_TILE__);
#endif
#ifdef __CUDACC_DEBUG__
	Pd(__CUDACC_DEBUG__);
#endif
#ifdef __CUDACC_VER_MAJOR__
	Pd(__CUDACC_VER_MAJOR__);
#endif
#ifdef __CUDACC_VER_MINOR__
	Pd(__CUDACC_VER_MINOR__);
#endif
#ifdef __CUDACC_VER_BUILD__
	Pd(__CUDACC_VER_BUILD__);
#endif
#undef Pd
	return 0;
}
