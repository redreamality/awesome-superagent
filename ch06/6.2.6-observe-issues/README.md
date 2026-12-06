# 6.2.6 实操：打开“接收仓库里的新Issue”

**目标**：让 Agent 收到仓库里没有 @ 它的新 Issue，并在面板上看到它们被研判。

**前提**：已按第 5 章完成部署，GitHub Source 运行正常，接单模式保持默认的 `observe`。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`set-observe-issues.sh`](set-observe-issues.sh) | 用管理 API 完成第（1）～（2）步（也是动手练习 6-2 的做法） | 写 `source:github` 设置块；默认只打印请求，`--apply` 才保存 |
| [`issue.md`](issue.md) | 第（4）步要创建的 Issue 示例 | — |

## 步骤

（1）打开面板，进入“设置→来源”，找到 GitHub 卡片（界面见图 5-3，4 个全收开关在卡片下方）。

（2）打开“接收仓库里的新Issue”开关，保存。

用管理 API 也能完成这两步。`PUT settings/source:github` 保存的是整个块，缺少的键会取默认值，所以要先读出当前的块，只改一个开关再写回（书中 6.2.6 节）：

<!-- >>> book 6.2.6#1 (P1469) -->
```bash
api=http://127.0.0.1:3082/orchestrator/api
src=$(curl -s -H 'x-orchestrator-request: 1' $api/settings | jq '.sources[] | select(.id == "github")')
body=$(echo "$src" | jq '{value: (.value | .config.observeIssues = true), revision: .revision}')
curl -s -X PUT -H 'x-orchestrator-request: 1' -H 'content-type: application/json' $api/settings/source:github -d "$body"
```
<!-- <<< book -->

脚本版先只打印将要发送的请求，确认后加 `--apply`：

```bash
ch06/6.2.6-observe-issues/set-observe-issues.sh            # 只打印
ch06/6.2.6-observe-issues/set-observe-issues.sh --apply    # 保存
ch06/6.2.6-observe-issues/set-observe-issues.sh --off --apply   # 改回 false
```

（3）进入“设置→评估→在各来源上”的 GitHub 标签（界面见图 7-3），查看准入表的“新Issue”一行：备注从“仅@”变成“全部”，“未@”的两格可以编辑了。

（4）用允许名单上的账号在仓库里创建一个**不 @ Agent** 的 Issue，内容命中默认规则“Copy fixes”（`copy`：纠正错字、措辞、标点或已有翻译），例如 [`issue.md`](issue.md)：标题“README里recieve拼错了”，正文“应为receive”。

（5）等一个轮询间隔，到触发页找到这个 Issue 对应的 Thread。

**验证**：评估页出现该 Issue 的 Decision，标记为“Ignore (would accept; observe only)”，说明它已被收进来并研判，只是 `observe` 模式下不实际执行。内容与规则无关时会直接记为忽略。
