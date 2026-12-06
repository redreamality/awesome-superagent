# 5.6.6 实操：发出第一个请求

**目标**：在面板的概览上看到第一张 Ticket。

**前提**：`scripts/dsh-superagent status; echo $?` 打印的退出码为 0；允许名单里有你自己的 GitHub 账号。

| 文件 | 作用 |
|---|---|
| [`precheck.sh`](precheck.sh) | 核对前提：服务状态的退出码，以及允许名单里有没有你给出的 login（只读） |
| [`comment.txt`](comment.txt) | 第（1）步评论的格式 |

5.6.1～5.6.5 节的最小配置里，第三步“执行”要填的 prepare 命令（worktree 版）是：

<!-- >>> book 5.6.3#1 (P1262) -->
```bash
git -C /home/me/src/widgets fetch --no-tags "https://github.com/$DSH_SUPERAGENT_GITHUB_REPOSITORY.git" "${DSH_SUPERAGENT_GITHUB_PR_HEAD:-HEAD}:refs/dsh-superagent/$DSH_SUPERAGENT_TICKET" &&
git -C /home/me/src/widgets worktree add -b "agent/$DSH_SUPERAGENT_NAME" "$DSH_SUPERAGENT_DIR" "refs/dsh-superagent/$DSH_SUPERAGENT_TICKET"
```
<!-- <<< book -->

它填在面板“设置›执行›准备命令”里，不在终端直接运行；`/home/me/src/widgets` 换成你的本地 clone。逐段解释见第 8 章 [`ch08/8.2.5-worktree`](../../ch08/8.2.5-worktree/)。

## 步骤

先核对前提（把 `<your-login>` 换成你自己的 GitHub login）：

```bash
SUPERAGENT_CHECKOUT=~/src/dsh-superagent ch05/5.6.6-first-request/precheck.sh <your-login>
```

（1）用你的 GitHub 账号在目标仓库的 Issue 下发一条**新评论**，格式如下；`<agent-login>` 换成 Agent 账号的 login，`<request>` 换成一个小请求：

```text
@<agent-login> <request>
```

（2）等一个轮询间隔。

（3）在面板的概览里查看新出现的 Ticket。

**验证**：概览中出现一个 Ticket；Agent 账号在该 Issue 下回复确认。
