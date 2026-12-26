#!/bin/bash
# @FilePath: distribute/scripts/lib/hide-apps.sh
# 内部实现。对外请用: bash distribute/scripts/run.sh {once|status|loop}
# 与 app/Sources/Helper/HelperMain.swift 对齐：事件驱动维持（Apps 出现/唤醒/10 分钟兜底），
# 不做高频注销，也不 killall Apps。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=common.sh
source "$ROOT/common.sh"

# 兜底周期（秒）
SAFETY_SECS=600
# 轮询间隔（仅探测 Apps / 唤醒，不注销）
POLL_SECS=2

hide_list() {
  local p
  for p in "$@"; do
    [ -d "$p" ] || continue
    "$LSREG" -u "$p" >/dev/null 2>&1 || true
  done
}

# sticky 深度：包内 .appex 与嵌套 .app（与 GUI unregisterPath(deep:) 对齐）
hide_deep_sticky() {
  local p x
  for p in "${STICKY[@]}"; do
    [ -d "$p" ] || continue
    while IFS= read -r x; do
      "$LSREG" -u "$x" >/dev/null 2>&1 || true
    done < <(find "$p" -mindepth 1 \( -name '*.appex' -o -name '*.app' \) 2>/dev/null)
  done
}

hide_once() {
  hide_list "${STICKY[@]}" "${REST[@]}"
  hide_deep_sticky
}

# Apps 是否在跑（Tahoe 网格进程名多为 Apps）
apps_running() {
  pgrep -xq Apps 2>/dev/null
}

# Apps 是否为前台（粗检；失败则当作未激活）
apps_frontmost() {
  local front
  front=$(osascript -e 'tell application "System Events" to name of first process whose frontmost is true' 2>/dev/null || true)
  [ "$front" = "Apps" ]
}

# Apps 打开后短突发：立刻 + 1s + 3s
hide_apps_burst() {
  hide_once
  sleep 1
  hide_once
  sleep 2
  hide_once
}

case "${1:-}" in
  --loop)
    last=$(date +%s)
    last_pass=$last
    apps_was=0
    front_was=0
    if apps_running; then
      apps_was=1
      if apps_frontmost; then
        front_was=1
      fi
    fi
    hide_once
    while true; do
      now=$(date +%s)
      gap=$((now - last))
      last=$now

      # 休眠唤醒：间隔明显大于轮询周期
      if (( gap > POLL_SECS + 2 )); then
        hide_once
        last_pass=$now
      fi

      apps_now=0
      front_now=0
      if apps_running; then
        apps_now=1
        if apps_frontmost; then
          front_now=1
        fi
      fi

      # 新启动：短突发；仅「切到前台」边沿再注销一轮（避免前台挂着时狂刷）
      if (( apps_now == 1 && apps_was == 0 )); then
        hide_apps_burst
        last_pass=$(date +%s)
        front_was=$front_now
      elif (( apps_now == 1 && front_now == 1 && front_was == 0 )); then
        hide_once
        last_pass=$(date +%s)
      fi
      apps_was=$apps_now
      front_was=$front_now

      # 约 10 分钟兜底
      if (( now - last_pass >= SAFETY_SECS )); then
        hide_once
        last_pass=$now
      fi

      sleep "$POLL_SECS"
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
