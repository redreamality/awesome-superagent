# 12.4.6 实操：修复prepare失败并重试Ticket

**目标**：让一个因 prepare 命令失败的 Ticket 重新开始。

**前提**：概览上有一个“待处理失败”的 Ticket，详情里写着“`The prepare command failed: …`”。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`retry-ticket.sh`](retry-ticket.sh) | 第（3）～（4）步：检查执行根目录下有没有这个 Ticket 的目录，然后调用 `POST tickets/<id>/retry` | 重试 Ticket；默认只打印，`--apply` 才发送 |

## 步骤

（1）阅读失败详情里的命令输出，找到出错的路径或参数。

（2）单击“设置→执行”，更改 prepare 命令并保存（第 8 章 [`prepare-command.sh`](../../ch08/8.2.5-worktree/prepare-command.sh) 能生成正确路径的版本）。

（3）检查执行根目录（默认 `<stateDir>/work`）下有没有以这个 Ticket 短名命名的目录；如果有，先将其移走。

（4）在 Ticket 详情里单击“重试”，或者用下面的命令（`<id>` 是 Ticket id）：

```bash
curl -s -X POST -H 'x-orchestrator-request: 1' http://127.0.0.1:3082/orchestrator/api/tickets/<id>/retry
```

脚本版：

```bash
ch12/12.4.6-retry-prepare/retry-ticket.sh <id> --work-root <stateDir>/work --name <短名>            # 只检查和打印
ch12/12.4.6-retry-prepare/retry-ticket.sh <id> --work-root <stateDir>/work --name <短名> --apply    # 重试
```

**验证**：Ticket 的阶段变成“排队中”或“执行中”，执行根目录下出现了以这个 Ticket 短名命名的目录。
