#!/bin/bash
# @FilePath: distribute/scripts/lib/install.sh
# 内部实现。对外请用: bash distribute/scripts/run.sh install（公开仓则为 scripts/run.sh）
# 优先用带图标的 Helper.app；无 GUI 产物时回退为 bash 循环（登录项可能显示为 sh）。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=common.sh
source "$ROOT/common.sh"

# 仓库根：私有仓在 distribute/scripts 下需上两级；公开仓克隆根下为 scripts/ 上一级即可
if [ -d "$SCRIPTS_ROOT/../../app" ] || [ -f "$SCRIPTS_ROOT/../../build.sh" ]; then
  REPO_ROOT="$(cd "$SCRIPTS_ROOT/../.." && pwd)"
else
  REPO_ROOT="$(cd "$SCRIPTS_ROOT/.." && pwd)"
fi
HELPER_SRC="$REPO_ROOT/dist/Shouna.app/Contents/Helpers/ShounaHelper.app"
HELPER_APP="$HOME/Applications/应用收纳后台.app"
HELPER_EXEC="$HELPER_APP/Contents/MacOS/应用收纳后台"
STASH="$HOME/Library/Application Support/StashedApps"
LIST_FILE="$STASH/hidden-system-apps.txt"
STICKY_FILE="$STASH/sticky-system-apps.txt"
LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
HIDE_SH="$ROOT/hide-apps.sh"

mkdir -p "$AGENT_DIR" "$LOG_DIR" "$HOME/Applications" "$STASH"

# 写出与 GUI 相同格式的名单
{
  printf '%s\n' "${STICKY[@]}"
  printf '%s\n' "${REST[@]}"
} > "$LIST_FILE"
printf '%s\n' "${STICKY[@]}" > "$STICKY_FILE"

use_helper=0
if [ -x "$HELPER_SRC/Contents/MacOS/应用收纳后台" ]; then
  use_helper=1
elif [ -x "$HELPER_EXEC" ]; then
  # 已由 GUI 安装过后台
  use_helper=1
elif [ -f "$REPO_ROOT/app/build.sh" ]; then
  echo "未找到后台助手，正在编译…"
  bash "$REPO_ROOT/app/build.sh" || true
  if [ -x "$HELPER_SRC/Contents/MacOS/应用收纳后台" ]; then
    use_helper=1
  fi
fi

if [ "$use_helper" -eq 1 ]; then
  if [ -d "$HELPER_SRC" ]; then
    rm -rf "$HELPER_APP"
    cp -R "$HELPER_SRC" "$HELPER_APP"
    "$LSREG" -f "$HELPER_APP" >/dev/null 2>&1 || true
  fi
  if [ ! -x "$HELPER_EXEC" ]; then
    echo "错误: Helper 不可执行：$HELPER_EXEC" >&2
    exit 1
  fi
  PROG_ARGS=$(cat <<EOF
    <string>$HELPER_EXEC</string>
    <string>--list</string>
    <string>$LIST_FILE</string>
    <string>--sticky</string>
    <string>$STICKY_FILE</string>
EOF
)
  ASSOCIATED=$(cat <<'EOF'
  <key>AssociatedBundleIdentifiers</key>
  <array>
    <string>com.shouna.helper</string>
    <string>com.shouna.app</string>
  </array>
EOF
)
  MODE_MSG="应用收纳后台（Helper.app）"
else
  echo "未找到 Helper.app，改用脚本循环维持（登录项可能显示为 sh）。"
  echo "提示：安装 GUI 安装包后可获得带图标的「应用收纳后台」。"
  PROG_ARGS=$(cat <<EOF
    <string>/bin/bash</string>
    <string>$HIDE_SH</string>
    <string>--loop</string>
EOF
)
  ASSOCIATED=""
  MODE_MSG="bash scripts（hide-apps --loop）"
fi

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$LABEL</string>
$ASSOCIATED
  <key>ProgramArguments</key>
  <array>
$PROG_ARGS
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>StandardOutPath</key>
  <string>$LOG_DIR/helper.out.log</string>
  <key>StandardErrorPath</key>
  <string>$LOG_DIR/helper.err.log</string>
</dict>
</plist>
EOF

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootout "gui/$(id -u)/com.shouna.rehide" 2>/dev/null || true
launchctl bootout "gui/$(id -u)/com.guoke.appstasher.rehide" 2>/dev/null || true
launchctl bootout "gui/$(id -u)/com.user.appstasher.rehide" 2>/dev/null || true
launchctl bootout "gui/$(id -u)/com.guoke.appstasher.cli" 2>/dev/null || true

launchctl bootstrap "gui/$(id -u)" "$PLIST"
launchctl enable "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl kickstart -k "gui/$(id -u)/$LABEL"

"$HIDE_SH" --once
echo "已安装并启动: $LABEL"
echo "后台方式: $MODE_MSG"
