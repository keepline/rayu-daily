# Rayu-Working 开发环境清单

（由 `tools/audit-rayu-working-env.ps1` 自动生成；网页版：[dev-env.html](https://keepline.github.io/rayu-daily/dev-env.html)。所有密钥均已脱敏。）

- 更新时间：2026-12-31 20:04 Asia/Shanghai
- 主机：RAYU-WORKING

## 硬件与系统

| 项目 | 值 | 路径 | 备注 |
| --- | --- | --- | --- |
| 主机名 | RAYU-WORKING |  |  |
| 操作系统 | Microsoft Windows 11 专业版 26H2 (build 26300.10248, 64-bit) |  |  |
| 整机 | ASUS System Product Name |  |  |
| CPU | Intel(R) Core(TM) Ultra 7 270K Plus · 24 核 / 24 线程 |  |  |
| 内存 | 63.3 GB |  |  |
| GPU（NVIDIA） | NVIDIA GeForce RTX 4090 · 驱动 616.92 · 显存 24564 MiB · CUDA 13.4 | `nvidia-smi` |  |
| 显示适配器 · OrayIddDriver Device | 驱动 17.50.19.949 |  |  |
| 显示适配器 · Intel(R) Graphics | 驱动 32.0.101.9033 |  |  |
| 磁盘 C: | 1862 GB · 可用 978 GB |  |  |
| 磁盘 D: | 3815 GB · 可用 587 GB |  |  |
| 磁盘 E: | 3726 GB · 可用 1424 GB |  |  |
| 磁盘 F: | 3726 GB · 可用 2945 GB · 新加卷 |  |  |
| 磁盘 G: | 1862 GB · 可用 929 GB · Google Drive |  |  |
| IPv4 · 以太网 5 | 10.8.4.11 |  |  |
| IPv4 · 以太网 2 | 172.19.83.237 |  |  |
| IPv4 · Tailscale | 100.71.144.30 |  |  |
| IPv4 · Xingliu | 198.18.0.1 |  |  |
| 电源计划 | 高性能 |  |  |
| 锁屏保活（交流电） | 睡眠：从不 · 休眠：从不 · 显示器关闭：15 分钟 |  | 2026-12-17 起为锁屏保活关闭交流电睡眠/休眠，显示器 15 分钟熄屏 |

## 订阅与 AI / 模型配置（已脱敏）

| 项目 | 值 | 路径 | 备注 |
| --- | --- | --- | --- |
| 长期规则 · 本地 Codex 模型 | Rayu-Working 本地 Codex CLI 开发一律显式使用 gpt-6.3-astra（Astra 6.3） |  | Rayu 2026-12-18 长期规则 |
| 长期规则 · LLM 代理 | OpenAI 兼容接口 https://llm.ziy.cc/v1；默认优先高性价比模型（DeepSeek-V4-Flash 用于冒烟 / 轻量任务），复杂工程任务再升级 Pro / Claude / GPT | `https://llm.ziy.cc/v1` |  |
| 长期规则 · Tripo 3D 生成 | 优先使用 Tripo Studio 网页端（https://studio.tripo3d.ai/）消耗订阅积分；账号 ryuuuuu（Google 登录 rayu.shen@gmail.com），方案 Max；tripo-cli OpenAPI 积分仅在需要自动化批跑或网页不便时使用 | `https://studio.tripo3d.ai/` | Rayu 2026-12-18 长期规则 |
| 长期规则 · Blender 版本 | Blender 默认使用 5.3 及以上版本；Blender 只在 Rayu-Working 本机运行（RTX 4090） |  | Rayu 2026-12-18 长期规则 |
| 长期规则 · 编码方式 | 仓库编码优先 Rayu-Working 本地 ChatGPT Codex CLI；Unity / 团结引擎编程一律用本地 Codex CLI（codex exec --sandbox workspace-write） |  |  |
| 订阅 · Cursor | Cursor Team（团队周额度） | `https://cursor.com/dashboard?tab=usage` |  |
| 订阅 · Google AI Pro | Google AI Pro (5 TB) 年付，经港区 Google Play 购买（官方确认港区付款无法获得 Antigravity Pro 权益；已申请退款并取消，处理中） |  | 截至 2026-11-30 的记录 |
| 订阅 · Tripo Studio | Max 方案 · 账号 ryuuuuu | `https://studio.tripo3d.ai/` |  |
| Codex 配置（config.toml） | model = gpt-6.3-astra · reasoning = ultra · provider = 默认（OpenAI / ChatGPT 登录） · windows sandbox = elevated | `C:\Users\shenyu\.codex\config.toml` | Codex 内 MCP：node_repl、tuanjie |
| Hermes Agent 模型配置 | default = anthropic/claude-sonnet-4.6 · provider = custom · base_url = https://llm.ziy.cc/v1 | `C:\Users\shenyu\.hermes\config.yaml` | 仅记录模型 / 提供方 / Base URL，密钥不读取 |
| GitHub | gh：gh CLI 未登录（git 推送走 Git Credential Manager） · git user.name = keepline | `https://github.com/keepline` |  |
| Cursor Origin | 命名空间 kunpo（活跃仓库如 kunpo/ai-brief） | `https://cursor.com/codebase/kunpo` | 来自长期记录，未在本机校验 |
| Tailscale | 节点 rayu-working · 100.71.144.30 | `C:\Program Files\Tailscale\tailscale.exe` |  |

## CLI 工具与运行时

| 项目 | 值 | 路径 | 备注 |
| --- | --- | --- | --- |
| codex | codex-cli 0.180.0 | `C:\Users\shenyu\AppData\Roaming\npm\codex.ps1` |  |
| agy | 1.5.32 | `C:\Users\shenyu\AppData\Local\agy\bin\agy.exe` | Google Antigravity CLI（不在 PATH，位于 %LOCALAPPDATA%\agy\bin） |
| gh | gh version 2.106.0 (2026-11-25) | `C:\Program Files\GitHub CLI\gh.exe` |  |
| git | git version 2.51.0.windows.2 | `C:\Program Files\Git\cmd\git.exe` |  |
| git-lfs | git-lfs/3.4.1 | `C:\Program Files\Git LFS\git-lfs.exe` |  |
| node | v24.12.0 | `C:\Program Files\nodejs\node.exe` |  |
| npm | 11.6.2 | `C:\Program Files\nodejs\npm.ps1` |  |
| pnpm | 11.1.0 | `C:\Users\shenyu\AppData\Roaming\npm\pnpm.ps1` |  |
| python | Python 3.14.2 | `C:\Python314\python.exe` | C:\Python314\python.exe → Python 3.14.2；C:\Users\shenyu\AppData\Local\Programs\Python\Python310\python.exe → Python 3.10.8；C:\Users\shenyu\AppData\Local\hermes\hermes-agent\venv\Scripts\python.exe → Python 3.12.11 |
| py | Python 3.14.2 | `C:\Windows\py.exe` |  |
| uv | uv 0.13.0 (4ecd0eff2 2026-10-09 x86_64-pc-windows-msvc) | `C:\Users\shenyu\AppData\Local\hermes\data\bin\uv.exe` |  |
| uvx | uvx 0.13.0 (4ecd0eff2 2026-10-09 x86_64-pc-windows-msvc) | `C:\Users\shenyu\AppData\Local\hermes\data\bin\uvx.exe` |  |
| hermes | Hermes Agent v1.0.8 (2026.9.24) · stable · local a6a705983d77 | `C:\Users\shenyu\AppData\Local\hermes\bin\hermes.exe` | C:\Users\shenyu\AppData\Local\hermes\bin\hermes.exe → Hermes Agent v1.0.8 (2026.9.24) · stable · local a6a705983d77；C:\Users\shenyu\AppData\Local\hermes\bin\hermes.bat → Hermes Agent v0.13.0 (2026.5.7)；C:\Users\shenyu\AppData\Local\hermes\bin\hermes.cmd → Hermes Agent v1.0.8 (2026.9.24) · stable · local a6a705983d77；C:\Users\shenyu\AppData\Local\hermes\data\bin\hermes.exe → Hermes Agent v1.0.8 (2026.9.24) · stable · local a6a705983d77；C:\Users\shenyu\AppData\Local\hermes\hermes-agent\venv\Scripts\hermes.exe → Hermes Agent v0.13.0 (2026.5.7) |
| tailscale | 1.104.7 | `C:\Program Files\Tailscale\tailscale.exe` |  |
| ffmpeg | ffmpeg version 8.1.1-full_build-www.gyan.dev Copyright (c) 2000-2026 the FFmpeg developers | `C:\Users\shenyu\AppData\Local\Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-8.1.1-full_build\bin\ffmpeg.exe` |  |
| docker | Docker version 29.2.1, build a5c7197 | `C:\Program Files\Docker\Docker\resources\bin\docker.exe` | Docker Desktop 4.63.0（守护进程未运行时仅显示客户端版本） |
| wsl | WSL 版本: 3.0.5.0 内核版本: 6.18.58.1-1 WSLg 版本: 1.0.79 MSRDC 版本: 1.2.7391 Direct3D 版本: 1.611.1-81528511 DXCore 版本: 10.0.26100.1-240331-1435.ge-release Windows 版本: 10.0.26300.10248 | `C:\Windows\system32\wsl.exe` | 发行版：NAME STATE VERSION * Ubuntu Stopped 2 docker-desktop Stopped 2 |
| claude | 2.1.332 (Claude Code) | `C:\Users\shenyu\AppData\Roaming\npm\claude.ps1` |  |
| ollama | 已安装 0.32.14 | `C:\Users\shenyu\AppData\Local\Programs\Ollama\ollama.exe` |  |
| tripo-cli | 未安装 / 不在 PATH |  | ⚠ |
| tripo-cli（Grok Bot 云端 box） | tripo-cli 0.11.6（npm 全局，box 侧） | `/home/box/.local/lib/node_modules/tripo-cli` | 不在 Rayu-Working 本机；按 2026-12-18 规则，3D 生成优先用 Tripo Studio 网页端订阅积分 |

## 创作与开发软件

| 项目 | 值 | 路径 | 备注 |
| --- | --- | --- | --- |
| Blender · Blender 4.5 | Blender 4.5.1 LTS | `C:\Program Files\Blender Foundation\Blender 4.5\blender.exe` | MCP 插件：社区版 blender_mcp.py v2.9 |
| Blender · Blender 5.0 | Blender 5.0.1 | `C:\Program Files\Blender Foundation\Blender 5.0\blender.exe` | MCP 插件：社区版 blender_mcp.py v2.9 |
| Blender · Blender 5.1 | Blender 5.1.0 | `C:\Program Files\Blender Foundation\Blender 5.1\blender.exe` | MCP 插件：社区版 blender_mcp.py v2.9；官方 Lab MCP bl_ext.lab_blender_org.mcp 1.0.0 |
| Blender · Blender 5.2 | Blender 5.2.2 LTS | `C:\Program Files\Blender Foundation\Blender 5.2\blender.exe` | MCP 插件：社区版 blender_mcp.py v2.9；官方 Lab MCP bl_ext.lab_blender_org.mcp 1.0.0 |
| Blender 5.3+ | 尚未安装（当前最高 Blender 5.2.2 LTS） |  | ⚠ 2026-12-18 起长期规则：Blender 默认使用 5.3 及以上版本 |
| Unity Hub | 3.4.2 | `C:\Program Files\Unity Hub` |  |
| Unity Editor · Unity 2022.2.16f1 | 2022.2.16f1_d535843d11e1 | `C:\Program Files\Unity 2022.2.16f1\Editor\Unity.exe` |  |
| Unity Editor · Unity 2022.3.0f1 | 2022.3.0f1_fb119bb0b476 | `C:\Program Files\Unity 2022.3.0f1\Editor\Unity.exe` |  |
| Unity Editor · 2021.3.10f1 | 2021.3.10f1_1c7d0df0160b | `C:\Program Files\Unity\Hub\Editor\2021.3.10f1\Editor\Unity.exe` |  |
| Tuanjie Hub（团结引擎） | 1.4.9 | `C:\Program Files\Tuanjie Hub` |  |
| Tuanjie Editor · 2022.3.62t10 | 2022.3.62t10_94a36fdd07ef | `C:\Program Files\Tuanjie\Hub\Editor\2022.3.62t10\Editor\Tuanjie.exe` |  |
| Tuanjie Cowork | 1.1.2 | `C:\Users\shenyu\AppData\Local\Programs\Tuanjie Cowork` | 提供 tuanjie / unity-mcp 服务 |
| Houdini | Houdini 22.0.466 | `C:\Program Files\Side Effects Software\Houdini 22.0.466` |  |
| ZBrush | 2024.0.4 | `C:\Program Files\Maxon ZBrush 2024` |  |
| ComfyUI（Windows portable） | 0.43.0 | `D:\AI\ComfyUI_windows_portable` |  |
| Cinema 4D 2026 | 2026.3.1 |  |  |
| Redshift | 2026.2.1 |  |  |
| Nuke | 15.1.3 |  |  |
| Substance 3D Painter | 9.1.2 |  |  |
| Substance 3D Designer | 12.4.1 |  |  |
| Plasticity | 26.1.3.0 |  |  |
| SketchUp 2025 | 25.0.575.244 |  |  |
| Photoshop | 28.0.1.8 |  |  |
| Illustrator | 31.0.1 |  |  |
| After Effects 2026 | 26.5 |  |  |
| Premiere Pro | 24.4.1 |  |  |
| DaVinci Resolve | 18.6.30019 |  |  |
| AutoCAD 2026 | 25.1.60.0 |  |  |
| Revit 2026 | 26.2.0.20 |  |  |
| Bambu Studio | 02.09.01.70 |  |  |
| Cursor | 3.6.31 | `C:\Program Files\cursor\Cursor.exe` |  |
| VS Code | 1.151.1 | `C:\Users\shenyu\AppData\Local\Programs\Microsoft VS Code\Code.exe` |  |
| Obsidian | 1.8.4.0 | `C:\Program Files\Obsidian\Obsidian.exe` |  |
| Orca | 1.4.0.0 | `C:\Users\shenyu\AppData\Local\Programs\orca\Orca.exe` | 安装包版本 1.4.327 |
| Google Antigravity（桌面） | 2.39.0.0 | `C:\Users\shenyu\AppData\Local\Programs\antigravity\Antigravity.exe` |  |
| DualMeter（额度挂件） | 1.1.5.0 | `C:\Users\shenyu\AppData\Local\Programs\DualMeter\DualMeter.exe` | 运行中 · 开机自启：是 |
| Antigravity Tools | 4.0.4 |  |  |
| Claude（桌面） | 1.1.4173 |  |  |
| LM Studio | 0.4.25+1 |  |  |
| Ollama | 0.32.14 |  |  |
| Visual Studio 生成工具 2022 | 17.14.23 |  |  |
| 微信开发者工具 | 2.02.2609240 |  |  |
| 火绒终端安全 | 2.0.20.5 |  |  |
| Docker Desktop | 4.63.0 |  |  |
| WSL | 3.0.5.0 |  |  |
| Grok Bot（桌面） | 1.17.0 |  |  |

## MCP 服务

| 项目 | 值 | 路径 | 备注 |
| --- | --- | --- | --- |
| blender | python d:\AI\cursor\blender_MCP\blender_mcp_bridge.py | `C:\Users\shenyu\.cursor\mcp.json` | 官方 Lab MCP 桥接（blender_mcp_bridge.py），默认端口 9876 |
| tuanjie-pixelfxlab | C:\Users\shenyu\AppData\Local\Programs\Tuanjie Cowork\cli\bin\win32-x64\codely.exe serve unity-mcp --stdio --unity-project-path D:\UnityProjects\PixelFxLab | `C:\Users\shenyu\.cursor\mcp.json` | Tuanjie / Unity MCP（stdio） |
| blender-community | C:\Users\shenyu\AppData\Local\hermes\data\bin\uvx.exe mcp-for-blender | `C:\Users\shenyu\.cursor\mcp.json` | 社区版 MCP for Blender（ahujasid/mcp-for-blender），默认端口 9876，与 Lab MCP 共用端口需手动切换 |
| blender | python d:\AI\cursor\blender_MCP\blender_mcp_bridge.py | `D:\AI\cursor\blender_MCP\.cursor\mcp.json` | 官方 Lab MCP 桥接（blender_mcp_bridge.py），默认端口 9876 |
| blender-community | C:\Users\shenyu\AppData\Local\hermes\data\bin\uvx.exe mcp-for-blender | `D:\AI\cursor\blender_MCP\.cursor\mcp.json` | 社区版 MCP for Blender（ahujasid/mcp-for-blender），默认端口 9876，与 Lab MCP 共用端口需手动切换 |
| node_repl | C:\Program Files\WindowsApps\OpenAI.Codex_26.1218.14179.0_x64__2p2nqsd0c76g0\app\resources\cua_node\bin\node_repl.exe | `C:\Users\shenyu\.codex\config.toml` | Codex 配置内的 MCP 服务 |
| tuanjie | C:\Users\shenyu\AppData\Local\Programs\Tuanjie Cowork\cli\bin\win32-x64\codely.exe serve unity-mcp --stdio --unity-project-path D:\UnityProjects\PixelFxLab | `C:\Users\shenyu\.codex\config.toml` | Codex 配置内的 MCP 服务 |

## 更新日志

- **2026-12-31 20:04** · 更新：检测到 7 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 986 GB → 1862 GB · 可用 978 GB
  - 变更：硬件与系统 › 磁盘 D:：3815 GB · 可用 588 GB → 3815 GB · 可用 587 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 936 GB · Google Drive → 1862 GB · 可用 929 GB · Google Drive
  - 变更：订阅与 AI / 模型配置（已脱敏） › Codex 配置（config.toml） [C:\Users\shenyu\.codex\config.toml]：model = gpt-6.3-astra · reasoning = xhigh · provider = 默认（OpenAI / ChatGPT 登录） · windows sandbox = elevated → model = gpt-6.3-astra · reasoning = ultra · provider = 默认（OpenAI / ChatGPT 登录） · windows sandbox = elevated
  - 变更：创作与开发软件 › VS Code [C:\Users\shenyu\AppData\Local\Programs\Microsoft VS Code\Code.exe]：1.138.0 → 1.151.1
  - 变更：创作与开发软件 › Grok Bot（桌面）：1.15.1 → 1.17.0
  - 变更：MCP 服务 › node_repl [C:\Users\shenyu\.codex\config.toml]：C:\Program Files\WindowsApps\OpenAI.Codex_26.1218.6710.0_x64__2p2nqsd0c76g0\app\resources\cua_node\bin\node_repl.exe → C:\Program Files\WindowsApps\OpenAI.Codex_26.1218.14179.0_x64__2p2nqsd0c76g0\app\resources\cua_node\bin\node_repl.exe
- **2026-12-30 20:06** · 更新：检测到 3 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 990 GB → 1862 GB · 可用 986 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 941 GB · Google Drive → 1862 GB · 可用 936 GB · Google Drive
  - 变更：CLI 工具与运行时 › codex [C:\Users\shenyu\AppData\Roaming\npm\codex.ps1]：codex-cli 0.177.4 → codex-cli 0.180.0
- **2026-12-29 20:12** · 更新：检测到 2 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 996 GB → 1862 GB · 可用 990 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 946 GB · Google Drive → 1862 GB · 可用 941 GB · Google Drive
- **2026-12-28 20:07** · 更新：检测到 3 处变化
  - 变更：创作与开发软件 › 火绒终端安全：2.0.20.3 → 2.0.20.5
  - 变更：创作与开发软件 › Grok Bot（桌面）：1.13.1 → 1.15.1
  - 变更：MCP 服务 › node_repl [C:\Users\shenyu\.codex\config.toml]：C:\Program Files\WindowsApps\OpenAI.Codex_26.1215.9514.0_x64__2p2nqsd0c76g0\app\resources\cua_node\bin\node_repl.exe → C:\Program Files\WindowsApps\OpenAI.Codex_26.1218.6710.0_x64__2p2nqsd0c76g0\app\resources\cua_node\bin\node_repl.exe
- **2026-12-27 20:03** · 更新：检测到 2 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 997 GB → 1862 GB · 可用 996 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 947 GB · Google Drive → 1862 GB · 可用 946 GB · Google Drive
- **2026-12-26 20:10** · 更新：检测到 2 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 974 GB → 1862 GB · 可用 997 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 925 GB · Google Drive → 1862 GB · 可用 947 GB · Google Drive
- **2026-12-25 19:59** · 更新：检测到 2 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 975 GB → 1862 GB · 可用 974 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 926 GB · Google Drive → 1862 GB · 可用 925 GB · Google Drive
- **2026-12-24 19:58** · 更新：检测到 2 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 978 GB → 1862 GB · 可用 975 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 929 GB · Google Drive → 1862 GB · 可用 926 GB · Google Drive
- **2026-12-22 20:08** · 更新：检测到 5 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 994 GB → 1862 GB · 可用 978 GB
  - 变更：硬件与系统 › 磁盘 D:：3815 GB · 可用 591 GB → 3815 GB · 可用 588 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 945 GB · Google Drive → 1862 GB · 可用 929 GB · Google Drive
  - 变更：CLI 工具与运行时 › hermes [C:\Users\shenyu\AppData\Local\hermes\bin\hermes.exe]：Hermes Agent v1.0.0 (2026.9.24) · stable · local 2e0157dd9307 → Hermes Agent v1.0.8 (2026.9.24) · stable · local a6a705983d77
  - 变更：MCP 服务 › node_repl [C:\Users\shenyu\.codex\config.toml]：C:\Program Files\WindowsApps\OpenAI.Codex_26.1212.5555.0_x64__2p2nqsd0c76g0\app\resources\cua_node\bin\node_repl.exe → C:\Program Files\WindowsApps\OpenAI.Codex_26.1215.9514.0_x64__2p2nqsd0c76g0\app\resources\cua_node\bin\node_repl.exe
- **2026-12-21 20:03** · 更新：检测到 1 处变化
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 944 GB · Google Drive → 1862 GB · 可用 945 GB · Google Drive
- **2026-12-20 20:07** · 更新：检测到 3 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 992 GB → 1862 GB · 可用 994 GB
  - 变更：硬件与系统 › 磁盘 D:：3815 GB · 可用 592 GB → 3815 GB · 可用 591 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 943 GB · Google Drive → 1862 GB · 可用 944 GB · Google Drive
- **2026-12-19 20:04** · 更新：检测到 2 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 939 GB → 1862 GB · 可用 992 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 892 GB · Google Drive → 1862 GB · 可用 943 GB · Google Drive
- **2026-12-18 20:04** · 更新：检测到 2 处变化
  - 变更：硬件与系统 › 磁盘 C:：1862 GB · 可用 918 GB → 1862 GB · 可用 939 GB
  - 变更：硬件与系统 › 磁盘 G:：1862 GB · 可用 872 GB · Google Drive → 1862 GB · 可用 892 GB · Google Drive
- **2026-12-18 17:05** · 首次盘点：建立 Rayu-Working 开发环境清单（106 项）
  - Blender：Blender 4.5.1 LTS、Blender 5.0.1、Blender 5.1.0、Blender 5.2.2 LTS；尚未安装 5.3+
  - 新建 dev-env.html 网页、DEV_ENV.md 与 data/dev-env.json，并接入日记
