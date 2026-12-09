// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2024-2026 Rong Tao. All rights reserved. */
/**
 * elf sections of metax: commit 047883bd3538 ("metax: hello.hpcc: ELF section info")
 * elf sections of cuda:  commit bd1c08a6a95f ("cuda: hello.c: see elf sections")
 * elf dump PTX and SASS: commit 306555e1b4e6 ("nvidia: PTX and SASS")
 *
 * cuda: commit a247864c7623 ("cuda/samples: cuobjdump --dump-elf-symbols")
 */
#include <stdio.h>
#include <cuda_runtime.h>
#include "cuda_helpers.h"
#include "cuda_kernel_misc.h"
#ifdef USE_PROC_HELPERS
#include "proc_helpers.h"
#define proc_mapping() proc_pid_maps_display()
#else
#define proc_mapping() \
	do {           \
	} while (0)
#endif

#define CALL_KERNEL(func, ...) func<<<1, 1, 0>>>(__VA_ARGS__)

#define Pptr(pfx, p) printf("%s: %s -> %p\n", pfx, #p, (void *)p)
#define PTRS(pfx)                      \
	do {                           \
		Pptr(pfx, &dev_i1);    \
		Pptr(pfx, &dev_i2);    \
		Pptr(pfx, &dev_i3);    \
		Pptr(pfx, dev_func1);  \
		Pptr(pfx, dev_func2);  \
		Pptr(pfx, dev_func3);  \
		Pptr(pfx, dev_func4);  \
		Pptr(pfx, dev_func5);  \
		Pptr(pfx, dev_func6);  \
		Pptr(pfx, kern_func1); \
		Pptr(pfx, kern_func2); \
		Pptr(pfx, kern_func3); \
		Pptr(pfx, kern_func4); \
	} while (0)

typedef void (*dev_fn)(const char *);

__device__ int dev_i1 = 0;
__device__ int dev_i2 = 0;
__device__ int dev_i3 = 0;
__constant__ __device__ int dev_const_i1 = 0;
char *g_p = NULL;

__device__ void dev_func1(const char *name);
__device__ void dev_func2(const char *name);
__device__ void dev_func3(const char *name);
__device__ dev_fn dev_func4;
__device__ void dev_func5(const char *name);
__device__ dev_fn dev_func6;
__global__ void kern_func1(void *p);
__global__ void kern_func2(int a1);
__global__ void kern_func3(int a1);
__global__ void kern_func4(int a1);

/* call by kernel/device, run by device */
__device__ void dev_func1(const char *name)
{
	/* warpSize is a constant in kernel */
	printf("Hello from GPU %s, laneid=%d, warpSize = %d.\n", name,
	       __laneid(), warpSize);
}

__device__ void dev_func2(const char *name)
{
	dev_func1(name);
}

__device__ void dev_func3(const char *name)
{
	dev_func1(name);
}

__device__ void dev_func5(const char *name)
{
	dev_func1(name);
	PTRS("in device");
}

/* call by host, run by device */
__global__ void kern_func1(void *p)
{
	dev_func4 = dev_func1;
	dev_func6 = (dev_fn)0x8; /* dev_func1=0x8 on NVIDIA CUDA V13.0.88 */

	dev_func1("func1");
	dev_func1("func1");
	dev_func4("func1");
	dev_func6("func1");

	printf("%s: p = %p\n", __func__, p);

	__syncthreads();
}

__global__ void kern_func2(int a1)
{
	dev_func2("func2");
	dev_func2("func2");

	__syncthreads();
}

__global__ void kern_func3(int a1)
{
	dev_func3("func3");
	dev_func3("func3");

	__syncthreads();
}

__global__ void kern_func4(int a1)
{
	dev_func4("func4");
	dev_func5("func4");
	dev_func6("func4");

	PTRS("in kernel");

	__syncthreads();
}

/* call,run by host */
__host__ void host_func(void)
{
}

void __attribute__((constructor(101))) before(void)
{
	/* same as the printing after main() */
	PTRS("ctor host");
}

int main(void)
{
	gpu_init(0);

	proc_mapping();

	cudaMalloc(&g_p, 64);

	printf("g_p = %p\n", g_p);

	void (*kern_func1_cb)(void *) = kern_func1;

	CALL_KERNEL(kern_func1, g_p);
	CALL_KERNEL(kern_func1_cb, g_p);
	CALL_KERNEL(kern_func2, 2);
	CALL_KERNEL(kern_func3, 3);
	CALL_KERNEL(kern_func4, 4);

	PTRS("on host");

	host_func();

	cudaFree(g_p);

	/* flush printf */
	cudaDeviceSynchronize();
	return 0;
}
