# Windows 安装包操作说明

本说明对应仓库中的 Install.cmd、install.ps1、build.ps1、uninstall.ps1 及 src/GPTDragonStartup.cs。
上传与校验不会在用户电脑执行这些文件。当前没有完成目标 Windows 电脑上的编译和运行验收。

## Install.cmd 具体做什么

Install.cmd 调用：

```bat
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
```

`%~dp0` 是解压后的脚本目录。`-NoProfile` 不加载个人 PowerShell 配置；`-ExecutionPolicy Bypass` 只影响此次 PowerShell 进程，不永久更改系统执行策略。最后显示成功/失败并暂停，便于阅读输出。

install.ps1 的步骤：

1. 检查 GPTBootAnimation / AIBootAnimations 是否仍在运行；如有则停止安装并要求先退出旧辅助程序，不会自行卸载它们。
2. 检查目标目录的专用标记。目标已存在但没有标记时拒绝覆盖。
3. 在 `%TEMP%\gpt-dragon-随机ID` 内调用 build.ps1，用系统自带的 .NET Framework C# 编译器生成图标和 GPTDragonStartup.exe；复制 assets、卸载脚本、第三方许可证和署名。不下载第三方运行库。
4. 停止同名 GPTDragonStartup 进程；已存在的受管理安装目录移动为相邻 `.backup-yyyyMMdd-HHmmss` 目录，再放入新程序。
5. 默认添加当前用户登录自启和开始菜单快捷方式。
6. **立即启动** GPTDragonStartup.exe `--settings`，显示设置窗口，并在后台监测 ChatGPT / Codex 窗口。安装时已打开的窗口不会自动补播，需在托盘选择播放一次。

一般无需管理员权限；脚本没有请求提权。升级备份保留程序文件，不等于完整事务回滚或配置备份。脚本只在新目录不存在时尝试恢复旧目录。

## 写入位置

| 位置 | 内容 / 时机 |
|---|---|
| `%LOCALAPPDATA%\Programs\GPTDragonStartup\` | EXE、assets、uninstall.ps1、third-party、NOTICE.md、安装标记 |
| `%LOCALAPPDATA%\Programs\GPTDragonStartup.backup-时间\` | 升级时保留旧安装，存在时才产生 |
| `%APPDATA%\GPTDragonStartup\` | config.json（保存设置时）、GPU 选择/迁移标记 |
| `%LOCALAPPDATA%\GPTDragonStartup\log.txt` | 运行日志 |
| `%APPDATA%\Microsoft\Windows\Start Menu\Programs\GPT Dragon Startup.lnk` | 开始菜单设置入口 |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 中的 `GPTDragonStartup` | 默认登录自启，值指向安装目录 EXE |
| `HKCU\Software\Microsoft\DirectX\UserGpuPreferences` | 程序初始化访问此键；用户手动选显卡时写本 EXE 的偏好；旧自动独显偏好可能被迁移清除 |
| `HKCU\Control Panel\NotifyIconSettings\匹配本EXE的子项` | 运行后尝试设置 `IsPromoted=1`，让托盘图标常显；已有值不改 |
| `%TEMP%\gpt-dragon-随机ID` | 安装暂存目录，安装结束移动或清理 |
| `%TEMP%\随机GUID\` | build.ps1 的图标生成临时文件；当前版本未主动清除此目录 |

不会写入 ChatGPT/Codex 的程序安装目录，不修改其可执行文件，不收集或上传聊天内容。动画浮层只依靠窗口检测和本地媒体播放。

## 启动入口

- 开始菜单 **GPT Dragon Startup** → 打开设置。
- 直接运行 `%LOCALAPPDATA%\Programs\GPTDragonStartup\GPTDragonStartup.exe --settings`。
- 当前用户登录时自动启动辅助程序；ChatGPT/Codex 新窗口进程被检测到后播放。
- 托盘月亮图标 →「播放一次开屏动画」可手动播放。
- 新安装时用 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -NoAutoStart` 可不添加自启。此参数不会移除已有自启，也不会阻止安装结束时立即启动设置。

## 卸载

推荐托盘菜单 **卸载 GPT 龙娘启动动画…** 并确认。也可在 PowerShell 中执行已安装目录下的脚本：

```powershell
& "$env:LOCALAPPDATA\Programs\GPTDragonStartup\uninstall.ps1"
```

卸载脚本先校验目录名和安装标记，然后停止本程序、删除其 Run 自启项、显卡偏好、开始菜单快捷方式、配置、日志和安装目录。它不会卸载 ChatGPT 或其他启动动画。

旧安装备份、图标编译临时目录、Windows 维护的托盘历史项不会被此脚本删除。不要从源码目录直接运行 uninstall.ps1；那里没有安装标记，会拒绝执行。

## 媒体与验证范围

- assets/intro.mp4：1920×1080，120 FPS，900 帧，7.5 秒。6.15 秒开始由应用淡出，0.9 秒完成；末尾保留静止画面衔接真实界面。
- assets/loop.mp4：静止兼容循环；默认使用静态背景以减少解码。
- previews/：完整 10.5 秒评审视频，含模拟界面，仅供观看，不作为安装开屏。
- downloads/：同步更新的 Windows 源码安装包；代码、assets、安装说明及第三方许可范围与本次项目一致，完整评审视频单独保存在 previews。
- 文件与媒体参数已在云端校验；120 FPS 视频不保证目标电脑实际显示到 120 FPS。Windows 编译、窗口跟随、点击穿透和卸载仍待实机验证。
