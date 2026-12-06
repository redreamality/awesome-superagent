# 8.2.5 实操：为每个Ticket配置独立worktree

**目标**：让每个新 Ticket 都在目标仓库的独立 worktree 和 `agent/<短名>` 分支上工作。

**前提**：已按第 5 章完成部署，GitHub Source 已配置好；宿主机上有目标仓库的本地 clone（下文以 `/home/me/src/widgets` 为例）；仓库用 Git LFS 时，先安装 `git-lfs`。

| 文件 | 作用 |
|---|---|
| [`prepare-command.sh`](prepare-command.sh) | 打印换好本地 clone 路径的 prepare 命令，并检查这个路径确实是 Git 仓库；只打印，不改任何东西 |

## 8.2.2 节的 prepare 命令

下面的 prepare 命令来自原型部署文档，假设你在 `/home/me/src/widgets` 保留了目标仓库的本地 clone：

<!-- >>> book 8.2.2#1 (P2030) -->
```bash
git -C /home/me/src/widgets fetch --no-tags "https://github.com/$DSH_SUPERAGENT_GITHUB_REPOSITORY.git" "${DSH_SUPERAGENT_GITHUB_PR_HEAD:-HEAD}:refs/dsh-superagent/$DSH_SUPERAGENT_TICKET" &&
git -C /home/me/src/widgets worktree add -b "agent/$DSH_SUPERAGENT_NAME" "$DSH_SUPERAGENT_DIR" "refs/dsh-superagent/$DSH_SUPERAGENT_TICKET"
```
<!-- <<< book -->

书中分两行排印，两行之间用 `&&` 连接，粘贴时两行都要贴。`DSH_SUPERAGENT_*` 变量由原型在运行 prepare 时注入，不要在终端里直接运行这条命令。生成换好路径的版本：

```bash
ch08/8.2.5-worktree/prepare-command.sh ~/src/widgets
```

## 步骤

（1）在 DSH Web 侧边栏选择 **Superagent**，进入“设置”的“执行”组。单击可用变量的键名，可以把它插入准备命令。

（2）“执行目录的根目录”留空（使用 `<stateDir>/work`），或填一个绝对路径。

（3）在“准备命令”（Prepare command）里粘贴上面的 prepare 命令，把 `/home/me/src/widgets` 换成你的本地 clone 的绝对路径。

（4）在“禁止调用的命令”里填入你个人账号登录的 CLI 名称（见第 13 章 [`ch13/13.3.6-block-personal-cli`](../../ch13/13.3.6-block-personal-cli/)）。

（5）保存设置。保存后会重新运行部署检查，确认概览页上没有新的配置问题。

（6）用允许名单上的账号在 Issue 下发一条**新评论**：`@<agent-login> <request>`，然后等这条请求成为 Ticket。只编辑已有 Issue 的正文、在正文里加上 @<agent-login>，Agent 不会处理。

**验证**：执行根目录下出现以短名命名的目录，里面是仓库文件；Ticket 没有因 prepare 命令失败而显示以“`The prepare command failed:`”开头的报错；执行器创建的 PR 来自 `agent/<短名>` 分支。

prepare 失败后怎样修复并重试，见第 12 章 [`ch12/12.4.6-retry-prepare`](../../ch12/12.4.6-retry-prepare/)。

## 本章其他代码

| 书中位置 | 内容 | 仓库里 |
|---|---|---|
| 8.3.2 节 | 槽位预留函数 `reserve()` | 上游摘录，见 [`reference/upstream-refs.md`](../../reference/upstream-refs.md) |
| 8.4.1 节 | Ticket 阶段判定函数 `ticketStage()` | 同上 |
| 8.5.2 节 | auto-merge 的开启与撤回命令 | [`../8.5.2-auto-merge/`](../8.5.2-auto-merge/) |
| 8.6.5 节 | 宿主重启后的恢复说明 | 上游摘录 |
