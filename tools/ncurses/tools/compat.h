// SPDX-License-Identifier: (LGPL-2.1 OR BSD-2-Clause)
/* Copyright (C) 2026 Rong Tao. All rights reserved. */
#pragma once
#ifndef _XOPEN_SOURCE_EXTENDED
#define _XOPEN_SOURCE_EXTENDED
#endif
#include <curses.h>
#include <ncurses.h>
#ifdef __has_include
#if __has_include(<panel.h>)
#include <panel.h>
#elif __has_include(<ncursesw/panel.h>)
#include <ncursesw/panel.h>
#endif
#else /* not defined __has_include() */
#include <ncursesw/panel.h>
#endif
