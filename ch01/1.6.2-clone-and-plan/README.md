# 1.6.2 实操：克隆原型仓库，借助编码Agent阅读安装引导

**目标**：了解安装过程中要回答的问题和将要安装的内容，但不实际安装。

**前提**：已安装 Git，并有一个能读文件、执行命令的编码Agent。

| 文件 | 作用 |
|---|---|
| [`clone.sh`](clone.sh) | 第（1）步：把原型仓库克隆到你打算长期保留的位置，并切到本书核对的版本 |
| [`prompt.txt`](prompt.txt) | 第（2）步：发给编码Agent的那句话（原型 README 原文） |

## 步骤

（1）克隆原型仓库并进入目录。书中的命令是 `git clone <this repository> dsh-superagent && cd dsh-superagent`，`<this repository>` 换成原型仓库地址（附录 C 表 C-2）。也可以直接运行：

```bash
ch01/1.6.2-clone-and-plan/clone.sh ~/src/dsh-superagent
```

脚本调用 [`scripts/fetch-prototype.sh`](../../scripts/fetch-prototype.sh)，把仓库切到本书核对的提交（见 [`upstream.lock`](../../upstream.lock)）。想跟随上游最新版本时，在检出目录里执行 `git switch main`。

（2）在检出目录里启动编码Agent，把 [`prompt.txt`](prompt.txt) 里的这句话发给它：

```text
Read SETUP.md in this repository and set up dsh-superagent with me.
```

（3）Agent 先运行一次探测命令（第 5 章的 [`probe.sh`](../../ch05/5.2-probe/probe.sh) 是同一组命令），然后一次问一个问题，每题附推荐答案。按实际情况回答。

（4）问完后它会发来一份完整的安装计划。读完计划，**不要确认**，告诉它到此为止。

**验证**：你拿到一份完整的安装计划，默认值包括专用 profile `superagent`、端口 `3082`、接单模式 `observe`；本机没有安装任何东西。

保存这份计划。这个检出目录就是第 5 章要用的目录，DSH profile 会以 `link:` 方式直接链接它，所以请克隆到长期保留的位置。
