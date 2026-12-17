// SPDX-License-Identifier: GPL-3.0
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#pragma once
#include <stdio.h>
#include <stdbool.h>

#ifndef DEBUG
#define DEBUG 1
#endif

#ifdef DEBUG
#define DEBUG_DBG(fmt...)                                             \
	do {                                                          \
		fprintf(stderr, "\033[2m");                           \
		fprintf(stderr, "fakeSDK: DEBUG: [%s:%d] ", __func__, \
			__LINE__);                                    \
		fprintf(stderr, fmt);                                 \
		fprintf(stderr, "\033[m");                            \
	} while (0)

#define DEBUG_WARN(fmt...)                                              \
	do {                                                            \
		fprintf(stderr, "\033[33m");                            \
		fprintf(stderr, "fakeSDK: WARNING: [%s:%d] ", __func__, \
			__LINE__);                                      \
		fprintf(stderr, fmt);                                   \
		fprintf(stderr, "\033[m");                              \
	} while (0)
#else
#define DEBUG_DBG(fmt...) \
	do {              \
	} while (0)
#define DEBUG_WARN(fmt...) \
	do {               \
	} while (0)
#endif
