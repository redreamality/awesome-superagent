# 13.4 实操：配置每小时自检

包括 13.4.1 节的自检提示词，和 13.4.3 节的实操框“配置并验证每小时自检”。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`hourly-prompt.sh`](hourly-prompt.sh) | 打印换好 `<checkout>` 的自检提示词，交给日常 profile 里的 Agent | — |
| [`verify-respect-stop.sh`](verify-respect-stop.sh) | 实操框第（2）步：主动停止、模拟一次自检的重启、再启动，并逐条核对输出和退出码 | **会停止再启动服务**；默认只打印，`--apply` 才执行 |

## 13.4.1 自检提示词

在你日常使用的 profile 里（不是 `superagent` profile），让那里的 Agent 用计划工具创建一个每小时执行的计划。提示词照录原型部署文档，`<checkout>` 换成原型仓库检出目录的绝对路径：

<!-- >>> book 13.4.1#1 (P3915) -->
```text
Check dsh-superagent: run `scripts/dsh-superagent --profile superagent status` in <checkout>. Exit 0: do nothing and say nothing. Exit 2: do not restart; tell me each part under `errors` with its detail, unless you already told me about the same ones. Exit 3: do not restart; tell me what `setup` says setup needs, unless you already told me. If it reports manually_stopped: true, leave it stopped. Otherwise (exit 1) run `scripts/dsh-superagent --profile superagent --respect-stop restart`, which exits the same way: 0 means it recovered, so say nothing; 2 and 3 are reported as above; if it exits 1 or fails otherwise, read the newest .artifacts/dsh-superagent-superagent-*.log and the Troubleshooting section of the deployment guide in <checkout>, fix what you can, and tell me what was wrong and what you did.
```
<!-- <<< book -->

生成换好路径的版本：

```bash
ch13/13.4-hourly-check/hourly-prompt.sh ~/src/dsh-superagent
```

## 实操：配置并验证每小时自检

**目标**：在日常 profile 里建好自检，并确认它会尊重你的主动停止。

**前提**：服务已运行；你知道原型检出目录的绝对路径 `<checkout>`。

（1）在日常 profile 的 Session 里，把上面的提示词（已填好 `<checkout>`）交给 Agent，请它创建一个每小时执行的计划。

（2）在 `<checkout>` 里主动停止服务，再模拟一次自检会执行的重启：

```bash
scripts/dsh-superagent stop
scripts/dsh-superagent --profile superagent --respect-stop restart; echo $?
scripts/dsh-superagent start
scripts/dsh-superagent status; echo $?
```

脚本版：

```bash
SUPERAGENT_CHECKOUT=~/src/dsh-superagent ch13/13.4-hourly-check/verify-respect-stop.sh --apply
```

**验证**：运行第二条命令后输出 `Intentional stop is active; automatic recovery skipped.` 和 `0`，服务没有被重新启动；`start` 清除标记后，`status` 的退出码为 `0`。
