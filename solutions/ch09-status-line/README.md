# 练习 9-3 参考答案：一行状态信息

题目：编写一个小脚本，用管理 API 的 `GET state`（附录 A.5）读取 `load` 中的 `running`、`queued`、`maxWorkers`，以及 `paused` 字段，输出为一行状态信息；思考在哪些情况下这一行应当提醒你打开面板。

```bash
solutions/ch09-status-line/status-line.sh
# superagent: 2/3 running, 0 queued
# superagent: 3/3 running, 2 queued, PAUSED  -> open the panel: paused, 2 queued
```

脚本（[`status-line.sh`](status-line.sh)）在下面几种情况下在行末加上 `-> open the panel: …` 并以退出码 1 结束，可以直接放进 tmux 状态栏、shell 提示符或定时任务：

| 情况 | 为什么要看面板 |
|---|---|
| `paused` 为 true | 暂停处理时新请求不会派工；暂停多半是你自己为了止损按下的，要记得解除（9.5.1 节） |
| `queued` > 0 且 `running` = `maxWorkers` | 槽位满了，请求在排队；看执行页里是哪些 Ticket 占着槽位、是否有卡住的 |
| `queued` > 0 且 `running` < `maxWorkers` | 有空槽位却在排队，通常是派工失败或某个 Ticket 卡在启动阶段，要看概览上的问题 |
| `health` 里有 `error` | 某个部件报错（同 `status` 退出码 2） |
| 读不到 `GET state` | 服务没在运行或不应答（同 `status` 退出码 1） |

其余情况（`running` 在上限以内、没有排队、没有暂停、没有报错）不需要打开面板：这正是 Super-agent “少占人的注意力”的设计目标。
