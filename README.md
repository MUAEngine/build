<!--
  SPDX-License-Identifier: MIT
  Copyright (c) 2026 Maifee Ul Asad
-->

# MUA Engine — build tooling

> Author: **Maifee Ul Asad** · License: **MIT**

Shared build infrastructure for every MUA Engine repository: Make includes,
CMake toolchain files, verification scripts, and the single definition of the
engine version.

**This repository builds nothing.** It is what the others include.

Layer: none — it is tooling, not runtime. See the
[architecture overview](https://github.com/MUAEngine/docs/blob/main/analysis/04-architecture-overview.md).

---

## Contents

| Path | What |
|------|------|
| [`version.mk`](version.mk) | The single source of truth for the version. Change only via `make bump`. |
| [`mk/common.mk`](mk/common.mk) | Shared Make definitions, platform detection, toolchain probing, common targets |
| [`mk/layers.txt`](mk/layers.txt) | Crate → layer map, enforced by the layering check |
| [`cmake/toolchains/`](cmake/toolchains/) | One toolchain file per `(os, arch, compiler)` triple |
| [`scripts/doctor.sh`](scripts/doctor.sh) | Reports which toolchains exist and what each unlocks |
| [`scripts/scan-secrets.sh`](scripts/scan-secrets.sh) | Staged-content credential scan |
| [`scripts/check-headers.sh`](scripts/check-headers.sh) | SPDX and author header enforcement |
| [`scripts/check-layering.sh`](scripts/check-layering.sh) | Fails on an upward dependency |
| [`scripts/install-hooks.sh`](scripts/install-hooks.sh) | Installs the pre-commit and pre-push hooks |
| [`scripts/bump-version.sh`](scripts/bump-version.sh) | Sets the version in one place |

---

## Using it from another repository

```make
include ../build/mk/common.mk

.PHONY: build
build: ## Debug build
	$(CARGO) build $(CARGO_PROFILE_FLAG)
```

That gives you `version`, `abi-version`, `doctor`, `hooks`, `scan-secrets`,
`check-layering` and `check-headers` for free, plus platform detection
(`MUA_OS`, `MUA_ARCH`, `MUA_TRIPLE`) and toolchain probes (`HAVE_NVCC`,
`HAVE_CMAKE`, …).

## The standard targets

Every repository that builds anything exposes the same names, so a contributor
learns them once:

| Target | Does |
|--------|------|
| `make` / `make build` | Debug build of everything available on this machine |
| `make release` | Optimized build |
| `make test` | Unit and integration tests |
| `make bench` | Benchmarks, results to `target/bench/` |
| `make fmt` / `fmt-check` | Format, or check formatting |
| `make lint` | Clippy, clang-tidy, layering, headers |
| `make docs` | API documentation |
| `make audit` | Dependency and licence audit, secret scan |
| `make ci` | `fmt-check` + `lint` + `build` + `test` + `audit`. **The gate.** |
| `make clean` | Remove build outputs |
| `make doctor` | Report toolchains found, and what each unlocks |
| `make hooks` | Install git hooks |

## Try it

```bash
make doctor     # what this machine can build
make info       # version and detected platform
make ci         # what this repository can verify
```

---

## Two rules that shape everything here

### Make orchestrates; it does not compile
Make sequences Cargo and CMake. It never compiles a translation unit itself.
A Makefile that tries to be a C++ build system is how projects end up with
4,000 lines nobody can change.
([ADR-0002](https://github.com/MUAEngine/docs/blob/main/adr/0002-rust-first-core-with-c-abi.md))

### A missing *optional* toolchain removes a feature, never the build
CUDA, the Vulkan SDK, Metal, `clang-tidy` — all optional. Absent, the
corresponding feature compiles out and `make doctor` says so in one line. This
is what makes "clone to running sample in ten minutes" achievable on a machine
that was not prepared in advance (NFR-01).

---

## Status

Working: `version.mk`, `mk/common.mk`, all five scripts, the Linux x86-64
toolchain file, and `make ci` for this repository.

Not yet written: toolchain files for Windows, macOS and ARM cross builds
(due with the `2027.09` milestone), and `make link` for cross-repository
development.

## Notes

- There are no GitHub Actions workflows here and there must not be. See
  [ADR-0005](https://github.com/MUAEngine/docs/blob/main/adr/0005-no-github-actions-local-ci.md).
- The version here is **date-based**; the C ABI version is separate and
  increments only on a real ABI break. See
  [versioning](https://github.com/MUAEngine/docs/blob/main/process/versioning.md).
