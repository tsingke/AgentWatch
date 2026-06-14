#!/bin/bash
# ============================================================
# Agent Watch — 一键安装脚本
# 配置：Bridge 依赖 / Claude Code Hooks / 开机自启 / CLI 命令
# ============================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BRIDGE_DIR="$SCRIPT_DIR/bridge"
CONFIG_DIR="$(dirname "$SCRIPT_DIR")/config"

echo ""
echo "╔═══════════════════════════════════════╗"
echo "║        AGENT WATCH 安装脚本           ║"
echo "╚═══════════════════════════════════════╝"
echo ""

# ── 1. 安装 Bridge 依赖 ───────────────────────────────────
echo "📦 [1/5] 安装 Bridge Server 依赖..."
cd "$BRIDGE_DIR"
npm install --silent
echo "      ✅ 完成"

# ── 2. 安装 Claude Code Hooks ─────────────────────────────
echo "🔌 [2/5] 安装 Claude Code HTTP Hooks..."
bash "$SCRIPT_DIR/setup-hooks.sh"
echo "      ✅ 完成"

# ── 3. 安装 CLI 命令 ──────────────────────────────────────
echo "🔧 [3/5] 安装 CLI 命令 (agent-watch)..."
mkdir -p "$HOME/.local/bin"
cp "$CONFIG_DIR/agent-watch-code.sh" "$HOME/.local/bin/agent-watch"
chmod +x "$HOME/.local/bin/agent-watch"
echo "      ✅ 完成 (运行 agent-watch 查看配对码)"

# ── 4. 配置开机自启 ───────────────────────────────────────
echo "🚀 [4/5] 配置开机自启..."
mkdir -p "$HOME/Library/LaunchAgents"
cp "$CONFIG_DIR/com.claude-watch.bridge.plist" "$HOME/Library/LaunchAgents/"
launchctl unload "$HOME/Library/LaunchAgents/com.claude-watch.bridge.plist" 2>/dev/null || true
launchctl load "$HOME/Library/LaunchAgents/com.claude-watch.bridge.plist" 2>/dev/null && \
  echo "      ✅ 开机自启已配置" || \
  echo "      ⚠️  launchd 加载失败，可手动用 agent-watch restart 启动"

# ── 5. 检查 XcodeGen ──────────────────────────────────────
echo "🛠  [5/5] 检查构建工具..."
if command -v xcodegen &>/dev/null; then
  echo "      ✅ XcodeGen $(xcodegen --version 2>/dev/null || echo '已安装')"
else
  echo "      ⚡ 未安装 XcodeGen，构建 iOS App 需要: brew install xcodegen"
fi

# ── 完成 ──────────────────────────────────────────────────
echo ""
echo "╔═══════════════════════════════════════╗"
echo "║         安装完成！                     ║"
echo "╠═══════════════════════════════════════╣"
echo "║  启动 Bridge:  agent-watch restart     ║"
echo "║  查看配对码:   agent-watch             ║"
echo "║  构建 Xcode工程: cd ios/ClaudeWatch &&  ║"
echo "║                xcodegen generate       ║"
echo "╚═══════════════════════════════════════╝"
echo ""
