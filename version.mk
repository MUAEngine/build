# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# The single source of truth for the MUA Engine version.
# Date-based: YYYY.MM.PATCH. See ADR-0004.
#
# Between releases this carries a -dev suffix naming the NEXT planned release.
# Change it only via `make bump`, never by hand in a manifest.

MUA_VERSION_YEAR  := 2027
MUA_VERSION_MONTH := 01
MUA_VERSION_PATCH := 0
MUA_VERSION_PRE   := dev

MUA_VERSION := $(MUA_VERSION_YEAR).$(MUA_VERSION_MONTH).$(MUA_VERSION_PATCH)$(if $(MUA_VERSION_PRE),-$(MUA_VERSION_PRE))

# The ABI version is INDEPENDENT of the release version. It increments only on
# a genuine break of the C ABI, and is the only compatibility signal a consumer
# can check mechanically. See ADR-0004 rule 5.
MUA_ABI_VERSION := 0
