#!/usr/bin/env bash
# Simple wrapper — same as: git pe
set -euo pipefail
cd "$(dirname "$0")/.."
exec git pe "$@"