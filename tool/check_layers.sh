#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
exec dart tool/check_layers.dart
