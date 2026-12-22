# 第三方来源与许可范围 / Third-party notices

**本仓库没有统一的项目许可证。公开上传不表示把整个项目或动画素材授权为 GPL。**

## 上游代码及改编部分

下列文件来自或改编自 [wynneceles/ai-boot-animations](https://github.com/wynneceles/ai-boot-animations) 的 `codex/windows` 与 `codex/Sources`，获取日期为 2026-12-22，上游参考提交为 `2048c0a64401e4745a6989e48fdd634dc5874c32`：

| 本仓库文件 | 上游文件 | 许可 |
|---|---|---|
| `src/GPTDragonStartup.cs` | `src/GPTBootAnimation.cs` | GNU GPL v3，保留原作者署名及对应源码 |
| `src/MakeIcon.cs` | `src/MakeIcon.cs` | 上游 GNU GPL v3 |
| `build.ps1` | `codex/windows/build.ps1` | 上游 GNU GPL v3 |
| `macos/Sources/main.swift` | `codex/Sources/main.swift` | 上游 GNU GPL v3，保留原作者署名 |

Original copyright (C) 2026 wynneceles. 上述上游及其衍生代码须保留适用的 GPL 条款；将源码在此提供不改变这些义务。许可全文见 [third-party/licenses/GPL-3.0.txt](third-party/licenses/GPL-3.0.txt)。由这些文件构建的衍生程序也受适用的 GPL 条款约束。

本次修改：独立程序名、配置目录和进程互斥标识；单一银白龙娘主题；6.15 秒淡出时间；默认静态背景、16% 浓度、无声播放；自定义 120 FPS 动画素材；底部三行古典花体短句及原位置局部背景修复；双平台右侧锚定铺满裁切、绑定会话生命周期；Mac 上游自动更新模块移除。新增安装及卸载流程用于本项目，不在此为整个文件集合授予统一许可证。

## 自定义素材及其他文件

`assets/`、`previews/` 中的图片和视频由 ChatGPT 根据用户提供的角色参考生成并多轮调整。未在仓库中重新分发原参考视频、人物设定原图、上游视频或音轨。

本说明不对这些素材或其他独立新增文件授予 GPL、MIT 或其他额外的复制、商用、修改、再分发许可；其权利归属和使用范围不由此次公开上传扩大。用户提供参考角色的第三方权利不因此消失，也不声称对该参考设定享有排他权利。

ChatGPT、GPT、OpenAI 及相关标识属于其权利人。本项目为非官方个人外观定制，与 OpenAI 无关联或背书。
