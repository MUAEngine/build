# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# MUA Engine shared build tooling. This repository builds nothing itself —
# it provides the Make includes, toolchain files and scripts that the other
# repositories use.

include mk/common.mk

.DEFAULT_GOAL := help

.PHONY: help
help: mua-help ## Show available targets

.PHONY: ci
ci: check-headers scan-secrets check-layering ## Everything this repository can verify
	@printf '  $(c_ok)ok$(c_off)    build repository checks passed\n'

.PHONY: bump
bump: ## Set the version. VERSION=YYYY.MM.PATCH
	@test -n "$(VERSION)" || { echo "usage: make bump VERSION=YYYY.MM.PATCH" >&2; exit 2; }
	@echo "$(VERSION)" | grep -qE '^[0-9]{4}\.[0-9]{2}\.[0-9]+(-[a-z0-9.]+)?$$' \
	  || { echo "version must look like 2027.01.0 or 2027.01.0-rc.1" >&2; exit 2; }
	@./scripts/bump-version.sh "$(VERSION)"

.PHONY: info
info: ## Print detected platform and version
	@echo "version   $(MUA_VERSION)"
	@echo "abi       $(MUA_ABI_VERSION)"
	@echo "os        $(MUA_OS)"
	@echo "arch      $(MUA_ARCH)"
	@echo "triple    $(MUA_TRIPLE)"
	@echo "profile   $(PROFILE)"
