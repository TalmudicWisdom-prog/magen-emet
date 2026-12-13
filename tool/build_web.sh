#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
flutter build web --release --no-web-resources-cdn "$@"
python3 tool/cache_web.py build/web

