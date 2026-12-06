# 2.6.2 实操：在面板上追踪Trigger的去向

**目标**：在原型里找到两级过滤、订阅直通和接单模式各自留下的记录。

**前提**：原型已启动，GitHub Source 已配置，面板地址为 `127.0.0.1:3082`；已安装 `curl` 和 `jq`。

| 文件 | 作用 |
|---|---|
| [`github-config.sh`](github-config.sh) | 第（1）步：读出 GitHub Source 的当前配置（只读） |

## 步骤

（1）查看 GitHub Source 当前的配置，留意 `observeIssues`、`observePulls`、`observeComments`、`observeCi` 4 个开关（默认 `false`）。书中的两行命令：

```bash
api=http://127.0.0.1:3082/orchestrator/api
curl -s -H 'x-orchestrator-request: 1' $api/settings | jq '.sources[] | select(.id == "github") | .value.config'
```

或者运行 `ch02/2.6.2-trace-trigger/github-config.sh`，它另外把 4 个开关单独列成一行。

（2）打开面板的来源页，查看 24 小时内被过滤的触发，这是 Fast Path 第一道关留下的记录。

（3）在触发页选择“全部线程”（All Threads），打开一个有 Ticket 的 Thread，查看 Trigger、Decision 和订阅；切换到“已被订阅”（Subscribed）筛选，确认列表中只剩下有订阅的 Thread。

（4）在评估页查看 Decision 的理由和匹配规则。被准入拒绝的 Trigger 也在这里，显示为 Ignore，原因如“发送者不在这个来源的名单里”；接单模式为 `observe` 时，留意标记为“忽略（可接单，仅观察）”的记录。

**验证**：在同一个 Thread 下，能确认每条 Trigger 的去向：被过滤、进入 Eval，或者状态变为“已送达工单”。
