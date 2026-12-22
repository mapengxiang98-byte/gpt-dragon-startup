# macOS 安装和运行说明

支持 macOS 13+；构建目标为 arm64 + x86_64 通用程序。需要已安装 bundle ID 为 `com.openai.codex` 的 ChatGPT/Codex 桌面应用。

## 安装

- 源码包：完整解压后运行 `bash macos/install.sh`，或双击 `macos/Install.command`。需要 Xcode Command Line Tools；没有时脚本会停止，不自行下载。
- 预编译包：`macos/` 内已有两个 `.app`，相同安装脚本直接复制并验证本地签名，不编译。
- 安装器无需 sudo，不更改 ChatGPT.app，不关闭 Gatekeeper，不删除 quarantine 标记。程序使用本地 ad-hoc 签名，未取得 Developer ID 公证；系统对下载应用的打开提示仍由 macOS 处理。
- 正常安装结束后无命令进程常驻。Terminal 窗口是否自动关闭取决于 Terminal 偏好，可在任务结束后关闭它。

## 两个应用与绑定入口

`ChatGPTDragonLauncher.app` 是启动入口：打开 GPT，再打开动画程序，随后自己退出。把这个入口固定到 Dock 即可。

`GPTDragonStartup.app` 是动画辅助程序：菜单栏可设置和手动播放，无 Dock 或设置窗口常驻。启动器传入 `--bound-session`；GPT 进程退出时辅助程序退出。最小化、隐藏窗口、关闭窗口但进程仍存活不等于退出。

完全无常驻时，直接点原 GPT 图标或从外部链接启动不能自动带动画，须用新入口。登录自启也调用新入口；如果 GPT 已先启动，辅助程序会检查已运行进程并等待其窗口。默认仅首次绑定播放，重复激活不重复播放。

动画、切换快照和静态背景共用一个等比放大的 16:9 画布，铺满并裁切到窗口边界。横向溢出只裁左侧，右边缘锁定；纵向溢出居中裁掉上下。不留黑边、不拉伸人物；极窄窗口可能裁掉左侧字标。

## 写入路径

| 路径 | 内容 |
|---|---|
| `~/Applications/GPTDragonStartup.app` | 动画程序、视频及第三方许可 |
| `~/Applications/ChatGPTDragonLauncher.app` | 绑定启动入口 |
| `~/Applications/*.app.backup-时间` | 升级旧应用备份 |
| `~/Library/LaunchAgents/io.github.mapengxiang98-byte.gpt-dragon-startup.plist` | 当前用户登录后运行启动入口；没有 KeepAlive 循环 |
| `~/Library/Application Support/GPTDragonStartup/` | 配置、单实例锁 |
| `~/Library/Logs/GPTDragonStartup.log` | 日志 |
| `~/Library/Preferences/io.github.mapengxiang98-byte.gpt-dragon-startup.plist` | 菜单栏位置等用户偏好 |
| 系统临时目录 `gpt-dragon-*` | 编译与安装暂存，正常清理 |

安装器默认注册登录项并立即启动绑定入口。`bash macos/install.sh --no-autostart` 不保留登录项，但仍会启动一次。原 GPT 登录设置不改动。

上游自动更新模块已移除，不会从原仓库下载并覆盖定制版本。

## 卸载

使用动画程序菜单里的卸载项，或安装包的 `macos/Uninstall.command`。卸载脚本仅在应用目录有本项目专用标记时删除它们，并移除登录项、配置、日志和偏好。ChatGPT 本体与旧版本备份保留。

## 验证边界

GitHub Actions 编译检查两个架构、Info.plist 和签名，不运行桌面安装器。真实登录顺序、窗口跟随、缩放效果与关闭后的资源释放仍需 Mac 实机验证。
