#!/bin/bash
# @FilePath: distribute/scripts/lib/hide-apps.sh
# 内部实现。对外请用: bash distribute/scripts/run.sh {once|status|loop}
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=common.sh
source "$ROOT/common.sh"

hide_list() {
  local p
  for p in "$@"; do
    [ -d "$p" ] || continue
    "$LSREG" -u "$p" >/dev/null 2>&1 || true
  done
}

hide_once() {
  hide_list "${STICKY[@]}" "${REST[@]}"
  local p x
  for p in "${STICKY[@]}"; do
    [ -d "$p" ] || continue
    while IFS= read -r x; do
      "$LSREG" -u "$x" >/dev/null 2>&1 || true
    done < <(find "$p" -name '*.appex' 2>/dev/null)
  done
}

case "${1:-}" in
  --loop)
    n=0
    while true; do
      hide_list "${STICKY[@]}"
      if (( n % 5 == 0 )); then
        hide_once
      fi
      n=$((n + 1))
      sleep 1
    done
    ;;
  --status)
    echo "检查隐藏状态（Launch Services）："
    for p in "${STICKY[@]}" "${REST[@]}"; do
      name=$(basename "$p" .app)
      if "$LSREG" -dump 2>/dev/null | grep -E "path:\s+${p//\//\\/} \(" >/dev/null; then
        printf "  %-28s 仍可见\n" "$name"
      else
        printf "  %-28s 已隐藏\n" "$name"
      fi
    done
    ;;
  ""|--once)
    hide_once
    echo "已执行一次隐藏。"
    ;;
  *)
    echo "用法: $0 [--once|--loop|--status]"
    exit 1
    ;;
esac
