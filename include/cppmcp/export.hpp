// SPDX-License-Identifier: MIT
#pragma once

#if defined(_WIN32)
#if defined(CPPMCP_BUILDING_SHARED)
#define CPPMCP_API __declspec(dllexport)
#else
#define CPPMCP_API __declspec(dllimport)
#endif
#else
#define CPPMCP_API __attribute__((visibility("default")))
#endif
