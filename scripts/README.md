# 应用收纳 · 命令行脚本（开源）

无界面整理方案：按名单从「Apps」概览收起少用应用图标。  
**不卸载、不删除**系统文件。

> GUI「应用收纳.app」为**闭源**；本目录脚本为**开源**（见仓库根目录 [`LICENSE`](../LICENSE)）。  
> 勿与 GUI 后台（`com.shouna.rehide`）同时启用。

## 用法

```bash
bash scripts/run.sh install      # 安装并启动后台维持
bash scripts/run.sh status       # 查看状态
bash scripts/run.sh once         # 只执行一次
bash scripts/run.sh uninstall    # 停止后台
bash scripts/run.sh restore      # 停止并恢复显示
bash scripts/run.sh help
```

## 后台说明

- Label：`com.shouna.cli`
- 若本机已有 GUI 安装的「应用收纳后台」或能编译出 Helper，将优先使用带图标的 Helper
- 否则回退为 `bash hide-apps.sh --loop`（登录项可能显示为 `sh`）

## 名单

路径在 `lib/common.sh` 的 `STICKY` / `REST`。改完后重新 `install`。

## 注意

- 需要 macOS；依赖 `lsregister`
- 不要整理「系统设置」「Apps」
- 大版本升级后若失效，再执行一次 `install` 或 `once`
