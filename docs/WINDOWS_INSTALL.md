# Windows 安装和运行说明（绑定启动版）

## 安装入口

`Install.cmd` 调用 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File install.ps1`。Bypass 仅影响这次 PowerShell 进程，不永久修改系统执行策略。成功后结束命令窗口，失败时暂停显示错误。

安装器先从开始菜单识别 ChatGPT/Codex；不能唯一确定时停止，可用 `-GPTPath` 指定 EXE。随后使用系统自带 .NET Framework C# 编译器，生成 `ChatGPTDragonLauncher.exe` 和 `GPTDragonStartup.exe`。正常不需管理员权限，不下载运行库。

安装器会备份同名受管理旧目录，写入以下内容，最后**立即运行绑定启动器**。启动器打开 GPT 和动画，但默认不显示设置窗口。不会修改 GPT 本体或其原有快捷方式。

| 位置 | 用途 |
|---|---|
| `%LOCALAPPDATA%\Programs\GPTDragonStartup\` | 两个 EXE、target.json、assets、卸载脚本、第三方许可、安装标记 |
| 相邻 `GPTDragonStartup.backup-时间` | 升级旧程序备份，不等同完整配置/事务回滚 |
| `%APPDATA%\GPTDragonStartup\` | config.json、显卡偏好标记 |
| `%LOCALAPPDATA%\GPTDragonStartup\log.txt` | 运行日志 |
| 桌面及开始菜单 `ChatGPT (Dragon).lnk` | 打开 GPT 和动画 |
| 开始菜单 `GPT Dragon Startup.lnk` | 通过启动器打开设置 |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 的 `GPTDragonStartup` | 默认登录自启到 ChatGPTDragonLauncher.exe |
| `HKCU\Software\Microsoft\DirectX\UserGpuPreferences` | 本程序对应显卡选择或旧偏好迁移 |
| `HKCU\Control Panel\NotifyIconSettings` 中匹配本程序的项 | 尝试让自己的托盘图标常显 |
| `%TEMP%` | 编译暂存；正常结束清理，异常中止可能留下临时文件 |

## 生命周期与缩放

- 使用 `ChatGPT (Dragon)`，启动器启动目标应用和带 `--bound-session` 的动画辅助程序后退出。
- 动画辅助程序检测并绑定目标窗口所属进程，目标进程退出后约一个检测周期（0.4 秒）内退出；没有找到目标窗口时最多等待 120 秒。
- GPT 已先启动也会接上动画；当前辅助程序存活期间，不因重复点击新入口弹出设置或反复播放。
- 完全退出辅助程序后，直接使用原 GPT 图标不会再自动带动画。应继续用新入口。
- 关闭窗口但 GPT 仍驻留托盘不算进程退出。最小化不会退出辅助程序。
- 安装器默认注册登录自启，不修改 GPT 自己已有的自启动设置。两者都打开时，启动器会调用现有 GPT 应用，再接上动画。
- `-NoAutoStart` 用于新安装时不添加登录项；旧有登录项可在任务管理器关闭。
- 视频与静态背景共用 `RightAnchoredCoverPanel`：16:9 画布等比放大并铺满窗口；横向只裁左侧、右边缘锁定，纵向上下居中裁切，不留黑边。极窄窗口可能裁掉左侧字标。

## 设置与卸载

点击托盘图标，或开始菜单 `GPT Dragon Startup` 打开设置。设置仅在主动打开时显示。

托盘菜单「卸载 GPT 龙娘启动动画…」会调用安装目录的 uninstall.ps1。也可运行：

```powershell
& "$env:LOCALAPPDATA\Programs\GPTDragonStartup\uninstall.ps1"
```

脚本校验专用目录和标记，停止动画程序，删除自己的程序目录、配置、日志、Run 登录项、显卡偏好及三个快捷方式。GPT 本体、旧备份、Windows 托盘历史不删除。源码目录无安装标记，直接从那里卸载会拒绝执行。

当前上传不会在本机安装。CI 编译与真实桌面运行验收是两回事。
