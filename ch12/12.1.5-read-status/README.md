# 12.1.5 实操：读懂一次status

**目标**：判断服务属于哪一类状态，并找到对应的日志。

**前提**：已按第 5 章部署并启动过服务。

| 文件 | 作用 |
|---|---|
| [`explain-status.sh`](explain-status.sh) | 运行 `status`，按表 12-1 说明退出码和下一步，退出码为 2、3 时摘出 `errors`、`setup`，并列出最新的启动日志（只读） |

## 步骤

（1）在检出目录下运行下面的命令，记下退出码：

<!-- >>> book 12.1.5#1 (P3479) -->
```bash
scripts/dsh-superagent status; echo "exit=$?"
ls -t .artifacts/dsh-superagent-superagent-*.log | head -1
```
<!-- <<< book -->

（2）退出码为 2 时，读取 `errors`，在健康条目表里找到对应的部件。

（3）退出码为 3 时，读取 `setup` 的 `detail`，到 12.2 节的对照表里找处理办法。

（4）退出码为 1 时，打开第二条命令列出的最新日志，从末尾往上读。

一步完成：

```bash
SUPERAGENT_CHECKOUT=~/src/dsh-superagent ch12/12.1.5-read-status/explain-status.sh
ch12/12.1.5-read-status/explain-status.sh --code 2      # 只解释某个退出码，不运行 status
```

**验证**：能说出当前退出码对应表 12-1 中的哪一行，以及应当修改配置、重启服务还是无须处理。

## 本章其他代码

图 12-1 排障入口的第一步（同第 3 章练习）：

<!-- >>> book 12.1#1 (P3354) -->
```bash
scripts/dsh-superagent status
echo $?
```
<!-- <<< book -->

`status` 读的是管理 API 的 `GET state`，也可以直接调用它，查看每个部件的健康条目（12.1.4 节；脚本版 [`../health.sh`](../health.sh)）：

<!-- >>> book 12.1.4#1 (P3412) -->
```bash
api=http://127.0.0.1:3082/orchestrator/api
curl -s -H 'x-orchestrator-request: 1' $api/state | jq '.health'
```
<!-- <<< book -->

CLI 没有打印原因时，报错常见以下 4 种形式（12.2.2 节；原型运行中调用 gh、lark-cli 或 git 时，单次时限为 90 秒）：

<!-- >>> book 12.2.2#1 (P3527) -->
```text
… timed out after 90 s
… was stopped by …
… exited with code …
… could not run: …
```
<!-- <<< book -->

这时以运维者的系统用户身份手动运行报错里点名的程序，查看它自身的输出。例如 GitHub 包装脚本出问题时，运行部署时用过的那条命令（12.2.2 节）：

<!-- >>> book 12.2.2#2 (P3530) -->
```bash
gh-agent api user --jq .login
```
<!-- <<< book -->

机器配置里有未知的键时，日志里的报错以这句开头（12.2.3 节）：

<!-- >>> book 12.2.3#1 (P3535) -->
```text
dsh-superagent configuration has keys it does not use: …
```
<!-- <<< book -->

查看执行器负载：`GET state` 的 `load` 字段，`running` 是正在运行的执行器 Session 数，`queued` 是排队的 Ticket 数，`maxWorkers` 是上限（12.4.4 节；脚本版 [`../load.sh`](../load.sh)）：

<!-- >>> book 12.4.4#1 (P3682) -->
```bash
api=http://127.0.0.1:3082/orchestrator/api
curl -s -H 'x-orchestrator-request: 1' $api/state | jq '.load'
```
<!-- <<< book -->
