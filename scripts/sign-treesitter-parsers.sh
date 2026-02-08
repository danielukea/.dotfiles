#!/usr/bin/env bash

# Signs all nvim-treesitter parser .so files for macOS code signature validation.
# On Apple Silicon Macs, unsigned dynamic libraries cause nvim to crash with
# "SIGKILL (Code Signature Invalid)" when treesitter tries to load them.
#
# Run this after installing new treesitter parsers via :TSInstall

set -e

PARSER_DIR="$HOME/.local/share/nvim/site/parser"

if [[ "$(uname)" != "Darwin" ]]; then
    echo "Skipping: not on macOS"
    exit 0
fi

if [[ ! -d "$PARSER_DIR" ]]; then
    echo "No parser directory found at $PARSER_DIR"
    exit 0
fi

count=0
for parser in "$PARSER_DIR"/*.so; do
    [[ -f "$parser" ]] || continue
    codesign -f -s - "$parser" 2>/dev/null
    ((count++))
done

echo "Signed $count treesitter parser(s)"
