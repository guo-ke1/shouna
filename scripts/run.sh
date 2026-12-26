#!/bin/bash
# @FilePath: distribute/scripts/run.sh
# CLI 唯一入口。用法见 README.md
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
LIB="$ROOT/lib"

usage() {
  cat <<EOF
用法: $(basename "$0") <命令>

  install     安装并启动后台维持
  uninstall   停止后台
  restore     停止后台并恢复应用显示
  once        只执行一次隐藏
  status      查看隐藏状态
  loop        前台循环维持（一般由 LaunchAgent 调用）

示例:
  bash scripts/run.sh install
  bash scripts/run.sh status
  bash scripts/run.sh restore
EOF
}

cmd="${1:-}"
case "$cmd" in
  install)
    exec bash "$LIB/install.sh"
    ;;
  uninstall)
    exec bash "$LIB/uninstall.sh"
    ;;
  restore)
    exec bash "$LIB/uninstall.sh" --restore
    ;;
  once)
    exec bash "$LIB/hide-apps.sh" --once
    ;;
  status)
    exec bash "$LIB/hide-apps.sh" --status
    ;;
  loop)
    exec bash "$LIB/hide-apps.sh" --loop
    ;;
  -h|--help|help|"")
    usage
    [ -n "$cmd" ] && [ "$cmd" != "help" ] && [ "$cmd" != "-h" ] && [ "$cmd" != "--help" ] && exit 1
    exit 0
    ;;
  *)
    echo "未知命令: $cmd" >&2
    usage >&2
    exit 1
    ;;
esac
