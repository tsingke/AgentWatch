#!/bin/bash
# Agent Watch — 查看配对码和 Bridge 状态
BRIDGE_URL="http://127.0.0.1:7860"
BRIDGE_DIR="$HOME/Workspace/OpenProject/claude-watch-main/skill/bridge"

if [ "$1" = "restart" ]; then
  echo "🔄 重启 Bridge 刷新配对码..."
  kill $(ps aux | grep "node server.js" | grep -v grep | awk '{print $2}') 2>/dev/null
  sleep 1
  cd "$BRIDGE_DIR" && nohup node server.js > /tmp/agent-watch-bridge.log 2>&1 &
  sleep 2
  echo "✅ 已重启 (日志: /tmp/agent-watch-bridge.log)"
  exit 0
fi

RESULT=$(curl -s --connect-timeout 2 $BRIDGE_URL/status 2>/dev/null)
if [ $? -ne 0 ] || [ -z "$RESULT" ]; then
  echo "❌ Bridge 未运行"
  echo "   运行: agent-watch-code restart"
  exit 1
fi

echo "$RESULT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(f'状态:     {d[\"state\"]}')
print(f'SSE客户端: {d[\"sseClients\"]}')
print(f'事件缓存: {d[\"eventBufferSize\"]}')
code = d.get('pairingCode', '')
if code:
    print(f'')
    print(f'📱 配对码: {code}  (5分钟有效)')
    print(f'')
print(f'🌐 IP: 192.168.50.160:7860')
"
