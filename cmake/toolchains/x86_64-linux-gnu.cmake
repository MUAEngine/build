# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Linux x86-64, native build.

set(CMAKE_SYSTEM_NAME      Linux)
set(CMAKE_SYSTEM_PROCESSOR x86_64)

set(CMAKE_C_STANDARD          11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS        OFF)

set(CMAKE_CXX_STANDARD          20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS        OFF)

set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS   ON)

# Warnings are errors. A warning that is tolerated is a warning that is ignored.
add_compile_options(
  -Wall -Wextra -Wpedantic -Werror
  -Wshadow -Wconversion -Wsign-conversion
  -Wnon-virtual-dtor -Wold-style-cast -Wcast-align
  -Wunused -Woverloaded-virtual -Wdouble-promotion
)

# CUDA is OPTIONAL. Absent, the CUDA backend is simply not built — never a
# build failure. See docs/analysis/05-language-and-build-strategy.md.
include(CheckLanguage)
check_language(CUDA)
if(CMAKE_CUDA_COMPILER)
  enable_language(CUDA)
  set(CMAKE_CUDA_STANDARD          17)
  set(CMAKE_CUDA_STANDARD_REQUIRED ON)
  set(MUA_HAVE_CUDA ON)
  message(STATUS "MUA: CUDA found — CUDA compute backend enabled")
else()
  set(MUA_HAVE_CUDA OFF)
  message(STATUS "MUA: CUDA not found — CUDA compute backend disabled, portable compute unaffected")
endif()
