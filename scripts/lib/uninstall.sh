#!/bin/bash
# @FilePath: distribute/scripts/lib/uninstall.sh
# 内部实现。对外请用: bash distribute/scripts/run.sh {uninstall|restore}
# 不影响 GUI 的 com.shouna.rehide。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=common.sh
source "$ROOT/common.sh"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootout "gui/$(id -u)/com.guoke.appstasher.cli" 2>/dev/null || true
launchctl bootout "gui/$(id -u)/com.user.hide-system-apps" 2>/dev/null || true
rm -f "$PLIST"
rm -f "${HOME}/Library/LaunchAgents/com.guoke.appstasher.cli.plist"
rm -f "${HOME}/Library/LaunchAgents/com.user.hide-system-apps.plist"

# 可选清理本脚本安装的 Helper（GUI 后台仍在跑时保留）
HELPER_APP="$HOME/Applications/应用收纳后台.app"
if ! launchctl print "gui/$(id -u)/com.shouna.rehide" >/dev/null 2>&1 \
  && ! launchctl print "gui/$(id -u)/com.guoke.appstasher.rehide" >/dev/null 2>&1 \
  && ! launchctl print "gui/$(id -u)/com.user.appstasher.rehide" >/dev/null 2>&1; then
  rm -rf "$HELPER_APP" 2>/dev/null || true
fi

if [ "${1:-}" = "--restore" ]; then
  echo "正在重新注册应用（恢复显示）…"
  for p in "${STICKY[@]}" "${REST[@]}"; do
    [ -d "$p" ] && "$LSREG" -f "$p" >/dev/null 2>&1 || true
  done
  echo "已恢复显示（请退出并重新打开 Apps 查看）。"
else
  echo "已卸载后台任务。若要恢复图标显示，请执行："
  echo "  bash $(cd "$ROOT/.." && pwd)/run.sh restore"
fi
