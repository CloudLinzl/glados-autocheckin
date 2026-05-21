# GLaDOS macOS 自动打开页面

这个完全由ai写的小工具会在你每天第一次登录 macOS 用户会话时自动打开 GLaDOS 页面一次，然后当天不再重复打开。

## 组成

- `scripts/glados_autocheckin.sh`: 主脚本，支持 `run` / `bootstrap` / `dry-run`
- `scripts/install_launchagent.sh`: 安装用户级 `LaunchAgent`

## 用法

### 1. 手动试跑

```bash
./scripts/glados_autocheckin.sh dry-run
./scripts/glados_autocheckin.sh run
```

### 2. 安装自动启动

```bash
./scripts/install_launchagent.sh
```

这会把脚本复制到 `~/Library/Application Support/glados-autocheckin/`，再把 LaunchAgent 安装到 `~/Library/LaunchAgents/`，并在你登录用户会话时自动运行 `run` 命令。

## 状态与日志

- 状态目录: `~/Library/Application Support/glados-autocheckin`
- 日志目录: `~/Library/Logs/glados-autocheckin`
- 每天的日志会写入 `YYYY-MM-DD.log`

## 可配置项

- `GLADOS_BASE_URL`
- `GLADOS_CHECKIN_URL`
- `GLADOS_STATE_DIR`
- `GLADOS_LOG_DIR`

默认使用 `https://glados.cloud/console/checkin`。
