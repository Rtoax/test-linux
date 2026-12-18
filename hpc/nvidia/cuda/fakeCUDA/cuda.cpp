// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2025-2026 Rong Tao. All rights reserved. */
#include "device.h"
#include "cuda.hpp"
#include "debug.h"

CUresult cuInit(unsigned int Flags)
{
	return CUDA_SUCCESS;
}

CUresult cuDeviceGet(CUdevice *device, int ordinal)
{
	if (ordinal < 0 || ordinal >= devCount())
		return CUDA_ERROR_INVALID_VALUE;
	/**
	 * Note: CUdevice/CUdevice_v1 is type of 'int'
	 * https://docs.nvidia.com/cuda/cuda-driver-api/group__CUDA__TYPES.html
	 */
	*device = ordinal;

	return CUDA_SUCCESS;
}

CUresult cuDeviceComputeCapability(int *major, int *minor, CUdevice dev)
{
	if (dev < 0 || dev >= devCount())
		return CUDA_ERROR_INVALID_VALUE;

	*major = devMajor(dev);
	*minor = devMinor(dev);

	return CUDA_SUCCESS;
}

#ifndef cuGetErrorName
CUresult cuGetErrorName(CUresult error, const char **pStr)
{
	DEBUG_WARN("GetErrorName: %d\n", error);
	/* TODO: add more */
	*pStr = "Success";
	return CUDA_SUCCESS;
}
#endif
