#!/usr/bin/env bash
# Run from any directory. Does not install dependencies or delete artifacts.
set -euo pipefail
cd "$(dirname "$0")/.."

doctor() {
  command -v fvm >/dev/null || { echo 'ERROR: FVMが見つかりません。'; return 1; }
  local available_kb
  available_kb=$(df -Pk . | awk 'END {print $4}')
  echo "ディスク空き容量: $((available_kb / 1024)) MiB"
  # Preflight threshold, not a guarantee that every build will fit.
  if (( available_kb < 1572864 )); then
    echo 'ERROR: 空き容量が1.5 GiB未満です。容量を確保してから再実行してください。'
    return 1
  fi
  if [[ ! -f .dart_tool/package_config.json ]]; then
    echo 'ERROR: 依存関係が未準備です。fvm flutter pub get を実行してください。'
    return 1
  fi
  echo '事前確認: OK'
}

case "${1:-doctor}" in
  doctor) doctor ;;
  check)
    doctor
    # Keep both results even when analysis fails.
    result=0
    fvm flutter analyze --no-pub || result=1
    fvm flutter test --no-pub || result=1
    exit "$result"
    ;;
  *) echo 'Usage: bash scripts/harness.sh [doctor|check]' >&2; exit 2 ;;
esac
