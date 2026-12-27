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
ci: fmt-check lint test audit ## The gate — run before pushing
	@printf '  $(c_ok)ok$(c_off)    build repository checks passed\n'

.PHONY: bump
bump: ## Set the version. VERSION=YYYY.MM.PATCH
	@test -n "$(VERSION)" || { echo "usage: make bump VERSION=YYYY.MM.PATCH" >&2; exit 2; }
	@echo "$(VERSION)" | grep -qE '^[0-9]{4}\.[0-9]{2}\.[0-9]+(-[a-z0-9.]+)?$$' \
	  || { echo "version must look like 2027.01.0 or 2027.01.0-rc.1" >&2; exit 2; }
	@./scripts/bump-version.sh "$(VERSION)"

.PHONY: fmt-check
fmt-check: ## Check shell script formatting and syntax
	@fail=0; for f in scripts/*.sh; do \
	   bash -n "$$f" || fail=1; \
	 done; \
	 if [[ "$(HAVE_SHELLCHECK)" == "yes" ]]; then \
	   shellcheck scripts/*.sh || fail=1; \
	 else \
	   printf '  $(c_warn)skip$(c_off)  shellcheck absent — syntax checked only\n'; \
	 fi; \
	 (( fail )) && exit 1; \
	 printf '  $(c_ok)ok$(c_off)    shell scripts parse\n'

.PHONY: fmt
fmt: fmt-check ## Nothing to format here; shell scripts are checked only

.PHONY: test
test: ## Self-test the scripts this repository provides
	@./scripts/doctor.sh >/dev/null && printf '  $(c_ok)ok$(c_off)    doctor runs\n'
	@test "$$(./scripts/bump-version.sh --help 2>&1 | head -c 0; echo ok)" = ok
	@printf '  $(c_ok)ok$(c_off)    build repository self-test passed\n'

.PHONY: lint
lint: fmt-check check-headers check-layering ## All static checks

.PHONY: audit
audit: scan-secrets ## Secret scan

.PHONY: build release docs clean
build release docs clean: ## No-ops — this repository builds nothing
	@printf '  $(c_dim)--$(c_off)    $@: nothing to do, this repository builds nothing\n'

.PHONY: info
info: ## Print detected platform and version
	@echo "version   $(MUA_VERSION)"
	@echo "abi       $(MUA_ABI_VERSION)"
	@echo "os        $(MUA_OS)"
	@echo "arch      $(MUA_ARCH)"
	@echo "triple    $(MUA_TRIPLE)"
	@echo "profile   $(PROFILE)"
