#!/usr/bin/env bash
# Art Swap helper - the payload startup code (crt1.o) the helper links, at a pinned upstream revision.
#
#   PS5_PAYLOAD_SDK=... helper/tools/setup-crt.sh     builds it once a revision, prints its path
#
# A payload's startup code holds the kernel offsets of each firmware it knows,
# and ends the payload at once on any other: nothing runs, nothing is logged,
# and Art Swap says the ELF loader took the helper but nothing answers. The SDK
# release this title pins stops at 13.60; upstream has since added 14.00 to
# 14.42. Only crt1.o is taken from there: the rest of the SDK stays as pinned.
#
# Copyright (C) 2026 the Art Swap contributors
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
sdk=${PS5_PAYLOAD_SDK:?the payload SDK to build with}
crt_url=https://github.com/ps5-payload-dev/sdk.git
# dfcd88c: "Added 14.42 Support" (d981b98, before it, added 14.40)
crt_revision=dfcd88c5b30c6afd60a8ee771e46fef23e6a6aa0

out="$root/.deps/native/ps5-payload-crt-$crt_revision"
if [[ ! -f $out/crt1.o ]]; then
    mkdir -p "$out"
    tree=$(mktemp -d)
    trap 'rm -rf -- "$tree"' EXIT
    git -C "$tree" init -q
    git -C "$tree" fetch -q --depth 1 "$crt_url" "$crt_revision"
    git -C "$tree" checkout -q FETCH_HEAD
    make -s -C "$tree/crt" crt1.o CC="$sdk/bin/prospero-clang" LD="$sdk/bin/ld.lld" >&2
    cp "$tree/crt/crt1.o" "$out/crt1.o.new"
    mv -- "$out/crt1.o.new" "$out/crt1.o"
fi
echo "$out/crt1.o"
