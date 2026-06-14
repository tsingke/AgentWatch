---
name: agent-watch-pair
description: 查询或刷新 Agent Watch 配对的 6 位配对码
author: tsingke
version: 1.0.0
trigger:
  keywords: [配对码, 手机配对, 配对, agent配对, 手表配对, agent-watch配对, pair code, pairing code]
---

# Agent Watch 配对码查询

当用户提到"配对码"、"配对"、"手机配对"、"手表配对"等关键词时，输出当前 Bridge 的 6 位配对码和连接信息。

## 操作步骤

1. 执行 `curl -s http://127.0.0.1:7860/status` 检查 Bridge 是否运行
2. 如果 Bridge 未运行，运行 `agent-watch-code restart` 或手动启动 Bridge
3. 输出配对码（7 天内有效的配对码，含 5 分钟倒计时说明）
4. 同时输出 IP 地址 `192.168.50.160:7860`
5. 如果需要刷新配对码，运行 `agent-watch-code restart` 重启 Bridge

## 输出格式

```
📱 Agent Watch 配对信息
━━━━━━━━━━━━━━━━━━━━
配对码: XXXXXX  (5分钟有效)
IP: 192.168.50.160:7860
━━━━━━━━━━━━━━━━━━━━
在手机上打开 Agent Watch → 输入以上配对码
```

## 注意

- 配对码 5 分钟过期，过期后需要重启 Bridge 刷新
- 手机和 Mac 须在同一个 Wi-Fi 网络
