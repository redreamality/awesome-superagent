# awesome-superagent

《Super Agent 实战：从双层架构到 dsh-superagent 的部署、扩展与安全运维》的配套仓库。

书中各章实操用到的脚本、配置模板和示例代码都在这里，可以直接复制运行；第 11 章的 webhook Source 是能在原型上通过 `pnpm check` 的完整代码；附录 A～C 有 Markdown 版。内容以书为准。

## 开始之前

- **平台**：Linux、macOS，或 Windows 上的 WSL。原型的服务脚本依赖 tmux 和 POSIX 文件锁，`gh-agent`、`lark-bot` 是 `/bin/sh` 脚本，Windows 原生跑不起来（书 1.6.1 节）。
- **工具**：Node.js 22.19+ 或 24+、pnpm、git 2.32+、Python 3.8+、tmux、GitHub CLI 2.48+；用到管理 API 的脚本还要 `curl` 和 `jq`（附录 A.1.2）。
- **原型版本**：本书核对的是 dsh-superagent 原型的提交 `8c32a9d`（[`upstream.lock`](upstream.lock)）。`scripts/fetch-prototype.sh <目录>` 克隆原型、切到这个提交，并校验内容没有变化。

```bash
git clone https://github.com/redreamality/awesome-superagent.git
cd awesome-superagent
scripts/fetch-prototype.sh ~/src/dsh-superagent     # 第 1 章要的原型检出目录
```

**会改动你的部署的脚本默认只打印将要做的事**（发送的请求、执行的命令），确认后加 `--apply` 才真正执行。各目录 README 的表格里写明了每个文件会改动什么。管理 API 的地址默认是 `http://127.0.0.1:3082/orchestrator/api`，改了端口时设置环境变量 `SUPERAGENT_API`；要在原型检出目录里运行的脚本，也可以用 `SUPERAGENT_CHECKOUT` 指定目录。

## 24 个实操框

| 书中位置 | 实操 | 目录 |
|---|---|---|
| 1.6.2 | 克隆原型仓库，借助编码Agent阅读安装引导 | [`ch01/1.6.2-clone-and-plan`](ch01/1.6.2-clone-and-plan/) |
| 2.6.2 | 在面板上追踪Trigger的去向 | [`ch02/2.6.2-trace-trigger`](ch02/2.6.2-trace-trigger/) |
| 3.2.2 | 在面板里找到信道交互规范 | [`ch03/3.2.2-find-channel-rules`](ch03/3.2.2-find-channel-rules/) |
| 4.5.5 | 在本地构建原型并完成检查 | [`ch04/4.5.5-build-and-check`](ch04/4.5.5-build-and-check/) |
| 5.3 | 为Agent账号创建gh包装脚本 | [`ch05/5.3-gh-agent`](ch05/5.3-gh-agent/) |
| 5.4.2 | 写入superagent profile的机器配置 | [`ch05/5.4-install`](ch05/5.4-install/) |
| 5.6.6 | 发出第一个请求 | [`ch05/5.6.6-first-request`](ch05/5.6.6-first-request/) |
| 6.2.6 | 打开“接收仓库里的新Issue” | [`ch06/6.2.6-observe-issues`](ch06/6.2.6-observe-issues/) |
| 6.3.3 | 在面板上接好飞书Source | [`ch06/6.3-feishu`](ch06/6.3-feishu/) |
| 6.6.3 | 找出一条被过滤的消息 | [`ch06/6.6.3-filtered-message`](ch06/6.6.3-filtered-message/) |
| 7.4.8 | 为文档仓库写一条规则（示例） | [`ch07/7.4.8-doc-links-rule`](ch07/7.4.8-doc-links-rule/) |
| 7.6.2 | 审阅“可接单，仅观察”的记录 | [`ch07/7.6.2-review-observe`](ch07/7.6.2-review-observe/) |
| 8.2.5 | 为每个Ticket配置独立worktree | [`ch08/8.2.5-worktree`](ch08/8.2.5-worktree/) |
| 9.3 | 追踪Issue #12上的一条请求 | [`ch09/9.3-trace-request`](ch09/9.3-trace-request/) |
| 10.3.1 | 点名团队的评审bot | [`ch10/10.3.1-review-bot`](ch10/10.3.1-review-bot/) |
| 10.3.3 | 指定提交作者并开启auto-merge | [`ch10/10.3.3-commit-author-auto-merge`](ch10/10.3.3-commit-author-auto-merge/) |
| 10.4.3 | 在面板中添加identities skill | [`ch10/10.4.3-identities-skill`](ch10/10.4.3-identities-skill/) |
| 10.5.3 | 给policy模板加一句团队约定 | [`ch10/10.5.3-policy-template`](ch10/10.5.3-policy-template/) |
| 10.6.3 | 升级后处理默认内容变化 | [`ch10/10.6.3-upgrade-defaults`](ch10/10.6.3-upgrade-defaults/) |
| 11.6.1 | 在superagent profile中启用webhook Source | [`ch11/11.6.1-enable-webhook`](ch11/11.6.1-enable-webhook/) |
| 12.1.5 | 读懂一次status | [`ch12/12.1.5-read-status`](ch12/12.1.5-read-status/) |
| 12.4.6 | 修复prepare失败并重试Ticket | [`ch12/12.4.6-retry-prepare`](ch12/12.4.6-retry-prepare/) |
| 13.3.6 | 禁止执行器按名字调用你的个人CLI | [`ch13/13.3.6-block-personal-cli`](ch13/13.3.6-block-personal-cli/) |
| 13.4.3 | 配置并验证每小时自检 | [`ch13/13.4-hourly-check`](ch13/13.4-hourly-check/) |

有些实操框全在面板上操作（如 2.6.2、3.2.2、7.6.2、9.3），目录里是完整步骤和要复制的文字；有命令的，都给了能直接运行的脚本。

## 书中其他代码在哪里

| 书中位置 | 内容 | 仓库里 |
|---|---|---|
| 第 3 章练习 3 | `status` 并记录退出码 | [`ch03/exercise-status.sh`](ch03/exercise-status.sh) |
| 5.2 | 环境体检（Probe） | [`ch05/5.2-probe/probe.sh`](ch05/5.2-probe/probe.sh) |
| 5.4.1 | 5 条安装命令 | [`ch05/5.4-install/install.sh`](ch05/5.4-install/install.sh) |
| 5.5 | 启动、状态、停止与重启 | [`ch05/5.5-service`](ch05/5.5-service/) |
| 6.3.2、6.4 | lark-bot 包装、`source:feishu` 块 | [`ch06/6.3-feishu`](ch06/6.3-feishu/) |
| 7.3.3、7.6.5 | policy 块、准入设置、bot 名单 | [`ch07/policy`](ch07/policy/)（含完整 policy 块和合并保存脚本） |
| 8.2.2 | worktree 版 prepare 命令 | [`ch08/8.2.5-worktree`](ch08/8.2.5-worktree/) |
| 8.5.2 | auto-merge 的开启与撤回 | [`ch08/8.5.2-auto-merge`](ch08/8.5.2-auto-merge/) |
| 10.4.2、10.4.3 | identities 示例正文、用管理 API 保存 skill | [`ch10/10.4.3-identities-skill`](ch10/10.4.3-identities-skill/) |
| 11.4～11.6 | webhook Source 的代码、测试、四处注册 | [`ch11/webhook-source`](ch11/webhook-source/) |
| 12.1.4、12.4.4 | `GET state` 的健康条目与负载 | [`ch12/health.sh`](ch12/health.sh)、[`ch12/load.sh`](ch12/load.sh) |
| 13.2.3 | 专用用户 | [`ch13/13.2.3-dedicated-user`](ch13/13.2.3-dedicated-user/) |
| 13.5 | 升级、回滚、在线备份 | [`ch13/13.5-upgrade-backup`](ch13/13.5-upgrade-backup/) |
| 13.6.1 | 演练环境 | [`ch13/13.6.1-rehearsal`](ch13/13.6.1-rehearsal/) |
| 附录 A～C | 速查、术语、资源索引 | [`appendix/`](appendix/)（[A](appendix/A.md)、[B](appendix/B.md)、[C](appendix/C.md)） |
| 3.1.3、4.5.2、7.4.4、8.3.2、8.4.1、8.6.5、11.3、11.6.4、13.3.3、13.3.5 | 原型源码的摘录（供阅读） | [`reference/upstream-refs.md`](reference/upstream-refs.md)：只列出处，不复制 |
| 练习 7-2、9-3、11-1 | 参考答案 | [`solutions/`](solutions/) |
| 各章流程图、架构图 | Mermaid 源 | [`diagrams/`](diagrams/) |

## 与书保持一致

- 书中印出的每一段代码，在仓库里都有一份原样的副本，前后用注释标出：`>>> book 11.4.4#2 (P3158)` 到 `<<< book`。`11.4.4#2` 指 11.4.4 节的第 2 段代码，`P…` 是书稿里的段号（只作提示）。标记之外的内容是仓库补的。
- 书稿仓库里的 `build/companion_sync.py check` 逐段比对书稿与本仓库，交稿和打 tag 前各跑一次。
- 书中代码有错时，付印前两边一起改；付印后改仓库，并记进 [`ERRATA.md`](ERRATA.md)。仓库按印次打 tag（`print-1`、`print-2` …）。

## 测试

[CI](.github/workflows/ci.yml) 在每次提交时运行：

1. `scripts/lint.sh`：shellcheck、`bash -n`、JSON 与 YAML 能否解析、脚本的可执行位；
2. `scripts/validate-config.mjs`：用原型自己的 schema 校验仓库里的 policy 块、片段和 `source:feishu` 块；
3. `scripts/smoke.sh`：在模拟的管理 API（`scripts/mock-api.mjs`）上运行各章脚本，核对输出和 `--apply` 时发出的请求；
4. 第 11 章：在钉住的原型上 `apply.sh --check`，即 `pnpm install` 和 `pnpm check`。

需要真实 GitHub、飞书账号或正在运行的 dsh-superagent 的步骤（登录、发评论、重启服务）不在 CI 里，按各目录 README 手动验证。

## 许可

- 代码（脚本、TypeScript、JavaScript、补丁、JSON 与 YAML 配置）：[MIT](LICENSE)。
- 非代码（附录、速查、术语、图的源文件、各目录说明）：[CC BY-NC-SA 4.0](LICENSE-CC-BY-NC-SA-4.0)。
- 改编自 dsh-superagent 原型的部分保留其 MIT 版权声明，见 [`NOTICE`](NOTICE)。DeepSeek 原文的图和书中引用的网页不在本仓库里。
