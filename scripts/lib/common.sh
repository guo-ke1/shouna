#!/bin/bash
# @FilePath: distribute/scripts/lib/common.sh
# 共用常量与隐藏名单；由 lib 内脚本 source，勿单独执行。对外请用 ../run.sh。
# CLI 唯一维护处：distribute/scripts/（公开仓根下亦为 scripts/）

LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
LABEL="com.shouna.cli"
AGENT_DIR="${HOME}/Library/LaunchAgents"
PLIST="${AGENT_DIR}/${LABEL}.plist"

# 与 app/Sources/Config/AppConfig.swift 中 defaultHidePaths / stickyHidePaths 对齐
STICKY=(
  "/System/Applications/Chess.app"
  "/System/Applications/Stocks.app"
  "/System/Applications/Journal.app"
  "/System/Applications/Books.app"
  "/System/Applications/Weather.app"
  "/System/Applications/Tips.app"
  "/System/Applications/Podcasts.app"
  "/System/Applications/News.app"
  "/System/Applications/TV.app"
  "/System/Applications/Games.app"
  "/System/Applications/Phone.app"
  "/System/Applications/Reminders.app"
  "/System/Applications/iPhone Mirroring.app"
  "/System/Applications/Contacts.app"
)

REST=(
  "/System/Applications/Home.app"
  "/System/Applications/Photo Booth.app"
  "/System/Applications/Stickies.app"
  "/System/Applications/Dictionary.app"
  "/System/Applications/Freeform.app"
  "/System/Applications/Image Playground.app"
  "/System/Applications/FindMy.app"
  "/System/Applications/Font Book.app"
  "/System/Applications/VoiceMemos.app"
  "/System/Applications/Utilities/Grapher.app"
  "/System/Applications/Utilities/Digital Color Meter.app"
  "/System/Applications/Utilities/AirPort Utility.app"
  "/System/Applications/Utilities/Bluetooth File Exchange.app"
  "/System/Applications/Utilities/VoiceOver Utility.app"
  "/System/Applications/Utilities/Migration Assistant.app"
  "/System/Applications/Utilities/Print Center.app"
  "/System/Applications/Utilities/ColorSync Utility.app"
  "/System/Applications/Utilities/Magnifier.app"
  "/System/Applications/Utilities/Audio MIDI Setup.app"
)

LIB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_ROOT="$(cd "$LIB_ROOT/.." && pwd)"
LOG_DIR="${SCRIPTS_ROOT}/logs"
