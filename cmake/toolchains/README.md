<!--
  SPDX-License-Identifier: MIT
  Copyright (c) 2026 Maifee Ul Asad
-->

# CMake toolchain files

One file per `(os, arch, compiler)` triple, so that a cross build is:

```bash
make TARGET=aarch64-linux-gnu
```

Rust handles its own targets natively; these exist for the C/C++/CUDA side in
[`native`](https://github.com/MUAEngine/native).

| File | Target |
|------|--------|
| `x86_64-linux-gnu.cmake` | Linux x86-64, GCC or Clang |
| `aarch64-linux-gnu.cmake` | Linux ARM64, cross |
| `x86_64-windows-msvc.cmake` | Windows x86-64, MSVC |
| `aarch64-macos.cmake` | macOS Apple Silicon |

Status: `x86_64-linux-gnu` only. The rest arrive with the `2027.09`
cross-platform milestone.

## Conventions

- Set the standard explicitly — C11 and C++20 — never inherit a default.
- Never hardcode an absolute path to an SDK; locate it or take it from the
  environment.
- Keep optional dependencies optional. A toolchain file that fails because CUDA
  is absent breaks the rule that matters most here.
