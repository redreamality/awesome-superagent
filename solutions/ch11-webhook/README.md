# 练习 11-1 参考答案：实现并启用 webhook Source

题目：按本章所讲的 11 步实现 webhook Source，再用脚本模拟 hookq（按 11.4 节的契约输出固定的 JSON，reply 子命令要返回成功）。在 profile 中启用它后，以允许名单里的人的身份发一条 @ Agent 的消息，在触发页、执行页、评估页一路追到底。这个练习会真实创建一张 Ticket、启动执行器，并经 `hookq reply` 回复，请在测试仓库或 13.6 节的演练环境里做。

## 代码

- 11 步的实现：[`ch11/webhook-source/src/sources/webhook.ts`](../../ch11/webhook-source/src/sources/webhook.ts)
- 测试（表 11-9 的全部场景）：[`ch11/webhook-source/tests/webhook.spec.ts`](../../ch11/webhook-source/tests/webhook.spec.ts)
- 注册、KV、架构文档的两张表：[`ch11/webhook-source/prototype.patch`](../../ch11/webhook-source/prototype.patch)
- 模拟的 hookq：[`ch11/webhook-source/fake-hookq/hookq`](../../ch11/webhook-source/fake-hookq/hookq)。它比题目要求的“固定 JSON”多走了一步：消息存在 `~/.hookq/messages.jsonl` 里，`say` 子命令扮演发消息的人，`reply` 会把 Agent 的回复也写回队列，这样能看到完整的来回。

## 步骤

```bash
# 1. 部署用的检出目录（第 5 章那个）里加上 webhook Source 并通过检查
ch11/webhook-source/apply.sh ~/src/dsh-superagent --check
# 2. 装上模拟的 hookq，确认服务进程的 PATH 里有 ~/.local/bin
ch11/11.6.1-enable-webhook/install-fake-hookq.sh
# 3. 在 profile 里启用、重建、重启，看 status
SUPERAGENT_CHECKOUT=~/src/dsh-superagent ch11/11.6.1-enable-webhook/enable-webhook.sh
```

4. 在面板“设置→来源”的“Webhook队列”卡片里添加对话 `ops`（接收“仅 @”）；在“设置→评估→在各来源上”的 Webhook 队列子标签里，把 `alice` 加进允许名单。

5. 以 alice 的身份发一条 @ Agent 的消息：

```bash
hookq say --conversation ops --from alice --mention --text 'Please fix the typo "recieve" in README.md'
```

6. 等一个轮询间隔（30 秒），然后：
   - 触发页：找到 `ops:m1` 这个 Thread，里面是刚才那条消息；
   - 执行页：接单后打开 Ticket 详情，展开“授权详情”，强度为“明确”；
   - 评估页：这条 Decision 的理由为“名单里的人明确请求，由主 Session 接单”。

7. 看 Agent 的回复：

```bash
hookq thread --conversation ops --root m1 --json | jq -r '.items[] | "\(.sender.id): \(.text)"'
```

## 练习 11-2 的提示

在 `src/sources/webhook.ts` 里加一个 `'webhook-cursor'` 字符串字面量后，`pnpm check` 会在 `tests/store.spec.ts` 失败：它要求 KV 键的字面量只出现在 `src/kv.ts` 的注册表里，保证“每种状态只有一个写者、每个键只拼写一次”（11.2 节）。
