// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2025-2026 Rong Tao. All rights reserved. */
#include "cuda.hpp"
#include "debug.h"

CUresult cuModuleLoad(CUmodule* module, const char *fname)
{
	DEBUG_WARN("Loading: %s\n", fname);
	return CUDA_SUCCESS;
}

CUresult cuModuleUnload(CUmodule module)
{
	return CUDA_SUCCESS;
}

CUresult cuModuleGetFunction(CUfunction* hfunc, CUmodule hmod, const char *name)
{
	DEBUG_WARN("GetFunc: %s\n", name);
	return CUDA_SUCCESS;
}

CUresult cuModuleLoadData(CUmodule *module, const void *image)
{
	return CUDA_SUCCESS;
}

CUresult cuModuleLoadDataEx(CUmodule *module, const void *image,
			    unsigned int numOptions, CUjit_option *options,
			    void **optionValues)
{
	return CUDA_SUCCESS;
}
