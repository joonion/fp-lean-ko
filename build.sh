#!/usr/bin/env bash

set -euo pipefail

cd -- "$(dirname "$0")"

(
    cd examples
    lake build
    lake build subverso-extract-mod
)

(
    cd book
    lake exe fp-lean --depth 2 --without-html-single
    python3 verify_publication.py
)
