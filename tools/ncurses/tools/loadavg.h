// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#pragma once
#include "line.h"

extern struct lgroup lg_loadavg;

int get_loads(double avg[3]);
