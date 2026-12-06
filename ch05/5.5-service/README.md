# 5.5 启动、查看状态与停止

服务脚本 `scripts/dsh-superagent` 在原型检出目录里，依赖 tmux 和 POSIX 文件锁（Windows 用 WSL）。以下命令都在检出目录里运行。

首次部署只需要 `start` 和 `status`：

<!-- >>> book 5.5#1 (P1208) -->
```bash
scripts/dsh-superagent start; echo $?
scripts/dsh-superagent status; echo $?
```
<!-- <<< book -->

刚配置的服务还没有仓库、没有 Agent CLI，首次启动几乎一定看到退出码 3，并输出类似下面两行的信息（这是正常的，见 5.5.2 节）：

<!-- >>> book 5.5.2#1 (P1219) -->
```text
dsh-superagent is waiting for setup: ...
Open the URL DSH printed in the log, then the dsh-superagent overview.
```
<!-- <<< book -->

停止与重启（5.5.4 节）：

<!-- >>> book 5.5.4#1 (P1225) -->
```bash
scripts/dsh-superagent stop
scripts/dsh-superagent restart
```
<!-- <<< book -->

各退出码的含义见第 12 章，或运行 [`ch12/12.1.5-read-status/explain-status.sh`](../../ch12/12.1.5-read-status/explain-status.sh)。
