#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
swiftc -module-cache-path .cache Sources/Core.swift Sources/NetworkLocation.swift Sources/CapturePolicy.swift Tests/Checks.swift -o build/Checks
build/Checks
