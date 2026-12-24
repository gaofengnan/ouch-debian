#!/bin/bash
# Build everything locally: the binary packages and the source package.
# Usage: ./build.sh <ouch_version> <build_version> [amd64|arm64|armhf|all]
set -euo pipefail
./build_debian.sh "$1" "$2" "${3:-all}"
./build_src.sh "$1" "$2"
