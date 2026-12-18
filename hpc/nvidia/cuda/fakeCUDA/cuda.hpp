// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2025-2026 Rong Tao. All rights reserved. */
#pragma once
#include <cuda.h>
#include <cuda_runtime.h>
#include "device.h"

#ifdef __cplusplus
extern "C" {
#endif

CUresult cuInit(unsigned int Flags);

#ifndef cuGetErrorName
CUresult cuGetErrorName(CUresult error, const char **pStr);
#endif

CUresult cuDeviceGet(CUdevice *device, int ordinal);

CUresult cuDeviceComputeCapability(int *major, int *minor, CUdevice dev);

CUresult cuModuleLoad(CUmodule* module, const char *fname);
CUresult cuModuleUnload(CUmodule module);

CUresult cuModuleGetFunction(CUfunction* hfunc, CUmodule hmod, const char *name);

CUresult cuModuleLoadData(CUmodule *module, const void *image);
CUresult cuModuleLoadDataEx(CUmodule *module, const void *image,
			    unsigned int numOptions, CUjit_option *options,
			    void **optionValues);

#ifdef __cplusplus
}
#endif
