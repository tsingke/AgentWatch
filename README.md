<p align="center">
  <img src="config/logo.svg" width="120" alt="Agent Watch Logo" />
</p>

<h1 align="center"><strong>Agent Watch</strong></h1>

<p align="center">
  在 Apple Watch / iPhone 上实时查看和控制 Claude Code。
  <br/>
  终端输出实时推送、权限审批、语音命令——全在手腕上完成。
</p>

<p align="center">
  <a href="#-快速开始">快速开始</a> •
  <a href="#-架构">架构</a> •
  <a href="#-安装指南">安装指南</a> •
  <a href="#-日常使用">日常使用</a> •
  <a href="#-故障排查">故障排查</a>
</p>

---

## 📱 功能

| 功能 | 描述 |
|------|------|
| 🔴 **实时终端输出** | 手机/手表实时显示 Claude Code 的每一步操作 |
| ✅ **权限审批** | 在手表上点击批准/拒绝 Claude 的工具调用 |
| 💬 **动态问答** | 回答 `AskUserQuestion` 的全部选项都在手表上展示 |
| 🎤 **语音命令** | 通过 watchOS 听写向 Claude 发送指令 |
| 📋 **iPhone 伴侣** | 配对管理、连接状态、终端预览、权限操作 |

## 🏗 架构

```
                    WCSession
 Apple Watch  <===============>  iPhone  <=======>  Mac
  (SwiftUI)     sendMessage       (Relay)   HTTP    Bridge Server
                transferUserInfo           SSE     (Node.js)
                                                      |
                                            HTTP Hooks | PTY stdin
                                                      v
                                              Claude Code Session
```

### 三组件架构

**1. Bridge Server (Mac)**
Node.js HTTP 服务器，通过 [Claude Code HTTP Hooks](https://docs.anthropic.com/en/docs/claude-code/hooks) 接收事件，通过 SSE 推送到手机/手表。支持 Bonjour/mDNS 局域网自动发现。

**2. iPhone App (SwiftUI)**
Bonjour 发现 Bridge → 6 位配对码连接 → 实时终端展示 → 通过 WCSession 中转到 Apple Watch。

**3. watchOS App (SwiftUI)**
直接通过 Wi-Fi 连接 Bridge，或通过 iPhone 中转。支持语音命令输入、触觉反馈。

## 📋 前置要求

| 组件 | 最低版本 |
|------|---------|
| macOS | 13.0+ |
| Node.js | 18+ |
| Xcode | 16+ |
| iOS | 17.0 |
| watchOS | 10.0 |
| Claude Code | 2.1+ |

## 🚀 快速开始

### 一键安装

```bash
cd skill && bash install.sh
```

此脚本会：
1. 安装 Bridge Server 依赖（`npm install`）
2. 安装 Claude Code HTTP Hooks（所有会话自动推送事件到 Bridge）
3. 安装 `agent-watch` CLI 命令
4. 配置开机自启（launchd）

### 手动安装

#### 1️⃣ 安装 Bridge 依赖

```bash
cd skill/bridge
npm install
```

#### 2️⃣ 安装 Claude Code Hooks

所有 Claude Code 会话自动将事件推送到 Bridge：

```bash
bash skill/setup-hooks.sh
```

移除 hooks：`bash skill/setup-hooks.sh --remove`

#### 3️⃣ 启动 Bridge Server

```bash
cd skill/bridge
node server.js
```

你会看到：

```
╔═══════════════════════════════════════╗
║        AGENT WATCH BRIDGE             ║
╠═══════════════════════════════════════╣
║  Pairing Code:  648505                ║
║  IP Address:    192.168.1.4           ║
║  Port:          7860                  ║
╚═══════════════════════════════════════╝
```

#### 4️⃣ 构建 iOS + watchOS App

```bash
cd ios/ClaudeWatch
xcodegen generate        # 生成 .xcodeproj
open ClaudeWatch.xcodeproj
```

在 Xcode 中：
1. 两个 Target（ClaudeWatch + ClaudeWatchWatch）都设置你的 **Development Team**
2. 选择 **ClaudeWatch** scheme → **你的 iPhone** 设备 → `Cmd+R` 构建运行

#### 5️⃣ 配对

**iPhone：** 打开 Agent Watch App → 输入启动时显示的 6 位配对码

**Apple Watch：** 打开 Agent Watch App → 自动发现 Bridge 或手动输入 IP

> ⚠️ 手表需关闭 **私有 Wi-Fi 地址**（设置 → 无线局域网 → 当前网络 → 关闭）

#### 6️⃣ 使用

正常使用 Claude Code，所有操作实时推送到手机和手表！

## 🔧 日常使用

### 启动 Bridge

开机后运行：

```bash
agent-watch restart
```

或命令行直接启动：

```bash
cd skill/bridge && node server.js
```

### 查看配对码

```bash
agent-watch
```

或在 Claude Code 中说"配对码"，Skill 会自动输出。

### CLI 命令

| 命令 | 作用 |
|------|------|
| `agent-watch` | 查看 Bridge 状态和配对码 |
| `agent-watch restart` | 重启 Bridge Server（刷新配对码） |

### 开机自启

安装脚本自动配置了 launchd 开机自启。如需手动配置：

```bash
cp config/com.claude-watch.bridge.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.claude-watch.bridge.plist
```

### 移除 Hooks

```bash
bash skill/setup-hooks.sh --remove
```

## 📁 项目结构

```
AgentWatch/
├── README.md                         # 本文档
├── .gitignore
├── config/
│   ├── agent-watch-code.sh           # CLI 命令脚本
│   ├── com.claude-watch.bridge.plist # launchd 开机自启配置
│   └── agent-watch-pair-skill.md     # Claude Code 配对技能
│
├── skill/
│   ├── bridge/
│   │   ├── server.js                 # Bridge 服务器（HTTP + SSE + Bonjour）
│   │   ├── package.json
│   │   └── package-lock.json
│   ├── install.sh                    # 一键安装脚本
│   ├── setup.sh                      # 安装 Bridge 依赖
│   ├── setup-hooks.sh                # 安装/移除 Claude Code Hooks
│   └── SKILL.md                      # Claude Code 技能定义
│
├── ios/ClaudeWatch/
│   ├── project.yml                   # XcodeGen 项目配置
│   ├── Shared/                       # iOS + watchOS 共享代码
│   │   ├── Models/
│   │   │   ├── SessionState.swift
│   │   │   ├── TerminalLine.swift
│   │   │   ├── ApprovalRequest.swift
│   │   │   ├── WatchMessage.swift
│   │   │   └── OutputRingBuffer.swift
│   │   ├── Connectivity/
│   │   │   └── WatchSessionManager.swift
│   │   └── Extensions/
│   │       ├── Color+Hex.swift
│   │       └── ClaudeMascot.swift
│   │
│   ├── ClaudeWatch iOS/              # iPhone App
│   │   ├── App/ClaudeWatchApp.swift
│   │   ├── Views/
│   │   │   ├── PairingView.swift
│   │   │   ├── ConnectionStatusView.swift
│   │   │   └── SettingsView.swift
│   │   ├── Networking/
│   │   │   ├── BonjourDiscovery.swift
│   │   │   ├── BridgeClient.swift
│   │   │   └── SSEClient.swift
│   │   └── Services/
│   │       ├── RelayService.swift
│   │       └── NotificationService.swift
│   │
│   └── ClaudeWatch watchOS/          # Apple Watch App
│       ├── App/ClaudeWatchWatchApp.swift
│       ├── Views/
│       │   ├── OnboardingView.swift
│       │   ├── SessionView.swift
│       │   ├── ApprovalView.swift
│       │   ├── VoiceInputView.swift
│       │   └── StatusDashboard.swift
│       ├── Services/
│       │   ├── WatchViewState.swift
│       │   ├── WatchBridgeClient.swift
│       │   ├── HapticManager.swift
│       │   └── SpeechService.swift
│       └── Complications/
│           └── ComplicationProvider.swift
```

## 🔌 Claude Code Hooks

| Hook 事件 | 作用 | 阻塞？ |
|----------|------|--------|
| `PostToolUse` | 捕获工具输出（读文件、编辑、命令） | 否 |
| `PreToolUse` | 捕获工具调用 | 否 |
| `PermissionRequest` | 权限审批推送到手机/手表 | **是**（最长 10 分钟） |
| `Stop` | 检测 Claude 响应结束 | 否 |
| `PostToolUseFailure` | 捕获工具错误 | 否 |
| `StopFailure` | 捕获 API 错误 | 否 |
| `Notification` | 空闲/权限通知 | 否 |

## 🔄 事件流

### 终端输出流向

```
Claude Code 执行工具 → HTTP Hook POST 到 Bridge
    → Bridge 推 SSE 到所有客户端 → iPhone 显示 + 中转到手表
```

### 权限审批流向

```
Claude Code 触发权限 → Hook 阻塞等待 → Bridge 推送到手表
    → 用户点击审批/拒绝 → HTTP 回传 Bridge → Hook 返回 → Claude 继续/停止
```

## ❓ 常见问题

### 手表找不到 Bridge
- 确认 `node server.js` 在运行
- 手表和 Mac 在**同一 Wi-Fi 网络**
- 关闭手表的**私有 Wi-Fi 地址**
- 手动输入 IP 地址（运行 `agent-watch` 查看）

### iPhone 显示 "Waiting for session"
- 所有事件自动推送，无需等待会话开始
- 如果一直显示，尝试 **Forget This Mac → 重新配对**
- 检查 Bridge 是否运行中：`agent-watch`

### 安装到手表失败
- 在 Xcode 中用 **ClaudeWatch scheme + iPhone 真机** 部署
- 部署后把手表放充电器上，App 会自动同步
- 如遇到证书问题，iPhone 上 **设置 → 通用 → VPN 与设备管理 → 信任**

### Bridge 端口冲突
默认尝试 7860，如果被占用会自动尝试 7861–7869。

## 📜 许可证

MIT License — 基于 [shobhit/agent-watch](https://github.com/tsingke/claude-watch) 修改增强。
