# 11.6.1 实操：在superagent profile中启用webhook Source

**目标**：让运行中的 dsh-superagent 加载新 Source，并在面板上看到它。

**前提**：已按第 5 章部署好 `superagent` profile；11.6.1 节的四处注册已完成、`pnpm check` 通过（[`../webhook-source/apply.sh`](../webhook-source/apply.sh) 对**部署用的检出目录**运行一次即可）；`hookq`（或按 11.4 节契约输出固定 JSON 的替身脚本，`pull`、`reply`、`thread` 3 个子命令都要有）已在 dsh-superagent 服务进程的 PATH 上。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`enable-webhook.sh`](enable-webhook.sh) | 第（1）～（3）步：在 profile 末尾加两行、重新构建、重启、等两个轮询间隔后看 `status` | 改 profile 的 `cordis.patch.yml`（先备份）、重启服务 |
| [`install-fake-hookq.sh`](install-fake-hookq.sh) | 把仓库里的假 `hookq` 装到 `~/.local/bin/hookq` | 写 `~/.local/bin/hookq` |

## 步骤

（1）在 `~/.dsh/profiles/superagent/cordis.patch.yml` 末尾加入下面两行，写法与飞书条目相同：

```yaml
- id: dsh-superagent-webhook
  disabled: false
```

（2）在原型目录运行 `pnpm build`，重新构建 `lib/`。

（3）运行 `scripts/dsh-superagent restart`。等两个轮询间隔（约 1 分钟）后，运行 `scripts/dsh-superagent status`。

前三步合在一起（在原型检出目录里运行）：

```bash
/path/to/awesome-superagent/ch11/11.6.1-enable-webhook/install-fake-hookq.sh   # 没有真的 hookq 时
/path/to/awesome-superagent/ch11/11.6.1-enable-webhook/enable-webhook.sh
```

服务进程的 PATH 要包含 `~/.local/bin`；不包含时，`webhook` 条目约 90 秒后会报 `pollFailures`（见下）。

（4）打开面板，单击“设置→来源”，在“Webhook队列”卡片的“接收的对话”里添加对话；再单击“设置→评估组→在各来源上”，切换到 Webhook 队列的子标签填写允许名单。

**验证**：`status` 的退出码为 0，来源页上 `webhook` 条目为 `ready`，detail 形如 `0 messages, 0 unreadable`；来源组里出现“Webhook队列”卡片，评估组的在各来源上出现它的子标签。

注册表默认会创建一个已启用的实例，即使还没添加对话，循环也会每 30 秒执行一次 `hookq pull`。机器上没有 `hookq` 时，先在设置里关闭这个 Source，否则约 90 秒后连续 3 次失败，`webhook` 条目会报 `pollFailures`。

用假 `hookq` 模拟一个人发消息（练习 11-1）：

```bash
hookq say --conversation ops --from alice --mention --text 'README 里 recieve 拼错了'
```
