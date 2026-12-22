# GPT Dragon Startup · 银白龙娘开屏

Windows 10 / 11 的 ChatGPT 桌面端启动动画：高亮线稿、材质显现、睁眼，随后淡出到真正的 ChatGPT 窗口。银白发、暗紫背景、收束逆光，1080p / 120 FPS / 无声。

安装前请阅读 [Windows 安装操作、改动路径与卸载说明](docs/WINDOWS_INSTALL.md)。

- [Windows 源码安装包](downloads/GPT_Dragon_Startup_Windows.zip)
- [最新完整预览：1080p / 120 FPS](previews/GPT_Dragon_Atmosphere_120FPS.mp4)
- [最新轻量预览：720p / 120 FPS](previews/GPT_Dragon_Atmosphere_720p_120FPS.mp4)

## 安装

1. 下载仓库 ZIP 或提供的安装包，完整解压。
2. 如正在使用其他 GPT 启动动画，请先从托盘退出旧辅助程序，避免叠加。
3. 双击 `Install.cmd`。程序使用 Windows 自带的 .NET Framework C# 编译器，正常无需管理员权限，也不下载第三方运行库。
4. 安装完成后打开 ChatGPT，托盘月亮图标 →「播放一次开屏动画」。安装时已经打开 ChatGPT 的情况不会自动补播。

安装位置：`%LOCALAPPDATA%\Programs\GPTDragonStartup`。默认注册当前用户登录自启，在开始菜单添加设置入口。要关闭自启，可在「任务管理器 → 启动应用」禁用 GPTDragonStartup。也可以用 PowerShell 执行 `./install.ps1 -NoAutoStart`（新安装时不注册自启）。

这是一层独立浮窗，不修改 ChatGPT 程序文件。实际播放帧率取决于显示器刷新率、系统解码器与显卡；120 FPS 是视频规格，不是运行帧率保证。Windows N 版本可能需要系统 Media Feature Pack。

## 设置与卸载

- 开屏淡出从 6.15 秒开始，持续 0.9 秒，媒体末尾预留静止画面衔接。
- 默认保留 16% 不透明度的静态背景，节省持续解码。可在托盘关闭背景或调节浓度。
- 配置：`%APPDATA%\GPTDragonStartup\config.json`。
- 日志：`%LOCALAPPDATA%\GPTDragonStartup\log.txt`。
- 卸载：托盘菜单「卸载 GPT 龙娘启动动画…」。会删除本程序、设置、自启项与开始菜单入口；不会删除其他动画程序或 ChatGPT。
- 升级时，旧安装会保存在相邻 `.backup-日期时间` 目录，确认新版正常后可手动删除备份。

## 素材

- `assets/intro.mp4`：7.5 秒，1920×1080，120 FPS。已去掉评审视频中模拟的聊天界面。
- `assets/intro-last.png`：开屏静止末帧。
- `assets/loop.mp4`：2 秒静止兼容循环；默认启用静态背景，不会持续播放它。

## 验证范围

媒体已在制作环境检查；Windows 编译和本机窗口跟随尚需在目标 Windows 电脑完成。不能把云端媒体检查视为已在本机安装成功。

## 来源

窗口跟随、托盘及播放框架基于 [wynneceles/ai-boot-animations](https://github.com/wynneceles/ai-boot-animations)。仅上游代码及其改编部分遵循上游 GPL-3.0；不为整个仓库、动画素材或其他独立文件统一授予 GPL。具体范围及署名见 [NOTICE.md](NOTICE.md)。
