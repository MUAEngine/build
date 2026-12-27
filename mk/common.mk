# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Shared Make definitions. Included by every MUA Engine repository that builds
# something, so that target names and behaviour are identical everywhere.
#
#   include ../build/mk/common.mk
#
# Make ORCHESTRATES. It does not compile translation units. See ADR-0002.

SHELL       := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c
MAKEFLAGS   += --no-builtin-rules

MUA_BUILD_DIR := $(dir $(lastword $(MAKEFILE_LIST)))..
include $(MUA_BUILD_DIR)/version.mk

# ------------------------------------------------------------------ platform
UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

ifeq ($(UNAME_S),Linux)
  MUA_OS := linux
else ifeq ($(UNAME_S),Darwin)
  MUA_OS := macos
else ifneq (,$(findstring MINGW,$(UNAME_S)))
  MUA_OS := windows
else ifneq (,$(findstring MSYS,$(UNAME_S)))
  MUA_OS := windows
else
  MUA_OS := unknown
endif

ifeq ($(UNAME_M),x86_64)
  MUA_ARCH := x86_64
else ifeq ($(UNAME_M),aarch64)
  MUA_ARCH := aarch64
else ifeq ($(UNAME_M),arm64)
  MUA_ARCH := aarch64
else
  MUA_ARCH := $(UNAME_M)
endif

MUA_TRIPLE := $(MUA_ARCH)-$(MUA_OS)

# macOS ships GNU Make 3.81; the project needs 4.2+.
ifeq ($(MUA_OS),macos)
  ifeq ($(firstword $(sort 4.2 $(MAKE_VERSION))),$(MAKE_VERSION))
    ifneq ($(MAKE_VERSION),4.2)
      $(warning GNU Make $(MAKE_VERSION) is older than 4.2. On macOS: brew install make, then use gmake.)
    endif
  endif
endif

# --------------------------------------------------------- toolchain probing
# A tool that is OPTIONAL and absent removes a feature. It never fails a build.
# That rule is what makes the ten-minute clone-to-running target achievable.
have = $(shell command -v $(1) >/dev/null 2>&1 && echo yes)

HAVE_CARGO       := $(call have,cargo)
HAVE_RUSTC       := $(call have,rustc)
HAVE_CMAKE       := $(call have,cmake)
HAVE_NINJA       := $(call have,ninja)
HAVE_CLANG_FMT   := $(call have,clang-format)
HAVE_CLANG_TIDY  := $(call have,clang-tidy)
HAVE_NVCC        := $(call have,nvcc)
HAVE_GLSLC       := $(call have,glslc)
HAVE_SHELLCHECK  := $(call have,shellcheck)
HAVE_AGE         := $(call have,age)

CARGO ?= cargo
CMAKE ?= cmake

PROFILE ?= debug
ifeq ($(PROFILE),release)
  CARGO_PROFILE_FLAG := --release
  CMAKE_BUILD_TYPE   := Release
else
  CARGO_PROFILE_FLAG :=
  CMAKE_BUILD_TYPE   := Debug
endif

# ------------------------------------------------------------------ pretty
c_ok   := $(shell printf '\033[32m')
c_warn := $(shell printf '\033[33m')
c_err  := $(shell printf '\033[31m')
c_dim  := $(shell printf '\033[2m')
c_off  := $(shell printf '\033[0m')

define say
	@printf '$(c_dim)==$(c_off) %s\n' "$(1)"
endef

# ------------------------------------------------------------- shared targets
.PHONY: mua-help
mua-help:
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | sort \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

.PHONY: version
version: ## Print the engine version
	@echo "$(MUA_VERSION)"

.PHONY: abi-version
abi-version: ## Print the C ABI version
	@echo "$(MUA_ABI_VERSION)"

.PHONY: doctor
doctor: ## Report which toolchains were found and what each unlocks
	@$(MUA_BUILD_DIR)/scripts/doctor.sh

.PHONY: hooks
hooks: ## Install git hooks in this repository
	@$(MUA_BUILD_DIR)/scripts/install-hooks.sh

.PHONY: scan-secrets
scan-secrets: ## Scan staged content for credential-shaped material
	@$(MUA_BUILD_DIR)/scripts/scan-secrets.sh

.PHONY: check-layering
check-layering: ## Fail on a dependency that points upward through the layers
	@$(MUA_BUILD_DIR)/scripts/check-layering.sh

.PHONY: check-headers
check-headers: ## Fail on a source file missing its SPDX and author header
	@$(MUA_BUILD_DIR)/scripts/check-headers.sh
