# GPT Dragon Startup · 银白龙娘开屏

Windows 10/11 和 macOS 13+ 的 ChatGPT / Codex 启动动画，复用同一套 1080p / 120 FPS 银白龙娘素材。

## 绑定启动与资源占用

使用新的 **ChatGPT (Dragon)**（Windows）或 **ChatGPTDragonLauncher**（Mac）入口，一次打开 GPT 和动画。启动器随后退出；动画辅助程序在 GPT **进程退出**后退出，不保留常驻监听进程。最小化、隐藏到托盘、关闭窗口但进程仍运行不等于退出。它不是 Windows 系统服务。

完全无常驻的代价：直接打开原来的 GPT 图标、外部链接或其他启动入口不会自动带动画。原图标和应用本体不修改。安装器默认注册当前用户登录自启到新启动入口，兼容 GPT 先启动的情况。辅助程序首次等待目标窗口最长约 120 秒，避免启动失败后无限留在后台；Mac 已检测到进程时继续由进程退出事件管理生命周期。

视频、过渡帧和静态背景共用**等比放大、铺满窗口**的 16:9 画布，不留黑边、不拉伸人物。横向溢出时锁定右边缘，只裁左侧；纵向溢出时上下居中裁切。调整窗口大小时各画面层保持相同裁切位置。极窄窗口会裁去左侧 GPT 字标，这是保留右侧人物的预期取舍。

## Windows

下载 [Windows 源码安装包](downloads/GPT_Dragon_Startup_Windows.zip)，完整解压，双击 `Install.cmd`。安装器使用 Windows 自带编译器生成程序；成功后命令窗口结束，仅失败时暂停显示错误。默认不弹设置窗口。

新入口在桌面和开始菜单：**ChatGPT (Dragon)**。**GPT Dragon Startup** 开始菜单入口可打开设置。自动识别不到目标程序时，使用 `install.ps1 -GPTPath "C:\路径\ChatGPT.exe"` 指定。

[Windows 安装路径、自启动和卸载说明](docs/WINDOWS_INSTALL.md)

## macOS

下载 [Mac 源码安装包](downloads/GPT_Dragon_Startup_macOS_Source.zip)，完整解压，双击 `macos/Install.command`，或运行 `bash macos/install.sh`。源码包需要 Xcode Command Line Tools；脚本不会自行安装工具。

如果已取得 **GPT_Dragon_Startup_macOS.zip 预编译包**，用相同入口安装即可，不需要本地编译。GitHub Actions 构建产物提供 Apple Silicon + Intel 通用 `.app`；编译验证结果以 Actions 为准。

安装后使用 `~/Applications/ChatGPTDragonLauncher.app`，可自行固定到 Dock。辅助程序仅显示菜单栏图标，无设置窗口或 Dock 常驻窗口。Terminal 任务完成后可关闭；Terminal 是否自动关窗口由系统偏好控制。

[Mac 安装路径、自启动和卸载说明](docs/MACOS_INSTALL.md)

## 视频节奏参考

- [1080p / 120 FPS 完整预览](previews/GPT_Dragon_Atmosphere_120FPS.mp4)
- [720p / 120 FPS 轻量预览](previews/GPT_Dragon_Atmosphere_720p_120FPS.mp4)

安装素材采用银紫色、带古典卷饰的三行英文短句：**LIGHT OF REASON / BOUNDLESS CREATION / BEYOND HORIZONS**（理性之光 / 无界创造 / 远越视界）。这是本主题的原创装饰文案，不是 OpenAI 官方口号。文字收在 GPT 字标下方的窄幅区域，1080p 画布位置约为 x=350、y=710，宽 320、高 90 像素；为 Codex 输入区域留白。字体借鉴古希腊神话书卷氛围，使用可读的拉丁字母，不是古希腊文字。极端窗口比例仍按统一画布规则裁切。上面两个历史预览保留原先的小字，仅用于参考动画节奏。

当前安装素材为 `assets/intro.mp4`：7.5 秒、900 帧，去掉预览中模拟的聊天界面；6.15 秒开始淡出到真实窗口。默认 16% 静态背景、无声播放。120 FPS 是媒体规格，不保证设备实际输出帧率。

## 验证与许可

构建工作流只编译程序和打包，不在你的电脑执行安装。真实窗口跟随、动画视觉、登录顺序和退出释放仍需实机验收。

本仓库没有统一项目许可证。上游及其改编代码保留必须的 GPL 条款，其他独立新增文件和动画素材不因此被统一授权为 GPL。具体范围见 [NOTICE.md](NOTICE.md)。
