# 附录A 命令、配置与管理API速查

> 本文是《Super Agent 实战》附录A的 Markdown 版，内容以书为准，按 CC BY-NC-SA 4.0 许可（见仓库根目录 LICENSE-CC-BY-NC-SA-4.0）。其中的代码段与书逐字一致（`>>> book` 标记之间）。书中的“见第X章”指书的章节；本仓库对应的目录见根目录 README。

本附录把正文中分散的命令、配置键、默认值、执行变量和接口集中整理成表，供部署和值守时查阅。每张表只列出各项的含义、默认值和修改位置，原理和取舍请参阅表前注明的章节。

表中的值都来自原型仓库的部署文档、设置schema和服务脚本。原型升级后，键名和默认值可能变化，以你检出的版本为准。

## A.1 安装与启停

### A.1.1 安装5条命令

下面5条命令只在还没有`superagent` profile的设备上运行一次，详解见第5章。

<!-- >>> book A.1.1#1 (P4049) -->
```bash
npm install -g @deepseek-ai/dsh@0.2.1-rc.3
git clone <this repository> dsh-superagent && cd dsh-superagent
pnpm install && pnpm build
dsh superagent --from-default-profile web --dump-config > /dev/null
dsh plugin --profile superagent add "link:$PWD"
```
<!-- <<< book -->

各条命令的作用如表A-1所示。

表A-1 安装命令的作用

| 序号 | 作用 | 备注 |
|----|----|----|
| 1 | 全局安装DSH | 安装指定的公开版本`0.2.1-rc.3`；也可以改用其他版本，但版本号须在`engines.dsh`的范围 `^0.2.1-alpha.2` 内 |
| 2 | 克隆原型仓库 | 将 `<this repository>` 替换为原型仓库地址，见附录C |
| 3 | 安装依赖并构建 | 包管理器为pnpm；Node须满足 `^22.19.0 \|\| >=24.0.0` |
| 4 | 从Web模板创建 `~/.dsh/profiles/superagent` | 设置`DSH_HOME`可替换默认的 `~/.dsh` 目录 |
| 5 | 把bundle安装进`superagent` profile | 以`link:` 方式指向当前检出目录 |

> **注意**：第4条命令在profile已存在时会替换整个profile，并删除其中的`cordis.patch.yml`，机器配置随之丢失。升级时不要运行这条命令。

开发时可用`pnpm check`一次运行类型检查、测试和构建（依次是`pnpm typecheck`、`pnpm test`、`pnpm build`）。

### A.1.2 前置条件

安装前要逐项确认依赖是否满足要求，详解见第5章。各项依赖及其版本要求如表A-2所示。

表A-2 安装的前置条件

| 依赖 | 版本或要求 |
|----|----|
| Node.js | 22.19+ 或24+ |
| pnpm | 已安装 |
| git | 2.32+（更低版本读不到原型写的github.com凭据配置） |
| Python | 3.8+（服务脚本用） |
| tmux | 已安装（服务脚本用） |
| GitHub CLI `gh` | 2.48+ |
| 仓库 | 须托管在github.com，不支持GitHub Enterprise Server；使用Git LFS时须安装`git-lfs` |
| 飞书（可选） | `lark-cli`（已验证的版本为1.0.90），带机器人的飞书或Lark应用 |
| 模型提供方 | 已在DSH中配置；Eval或执行设置里没有指定模型时，使用profile的默认模型 |
| Agent账号 | 一个GitHub用户账号（不能用GitHub App，原型要读它的通知），对目标仓库有写权限，经`gh`包装脚本登录 |
| jq（可选） | 运行A.5节的curl示例时需要 |

### A.1.3 升级的4个步骤

升级步骤的详解与回滚注意事项见第13章。

（1）等到没有执行器正处于一轮工作的中途。

（2）备份 `<stateDir>/orchestrator.sqlite`。

（3）运行`git pull && pnpm install && pnpm build`。

（4）运行`scripts/dsh-superagent restart`，再检查服务状态。

升级后到面板的提示词页，检查标有“默认内容已更新”的部件。经新版本迁移的数据库无法被旧版本打开，因此回滚只能依靠第2步的备份。

### A.1.4 服务脚本

服务脚本`scripts/dsh-superagent`管理一个profile的后台服务，用法是`scripts/dsh-superagent [参数] <子命令>`，启停的基本操作见第5章，根据退出码排障的方法见第12章。脚本的4个子命令及其行为如表A-3所示。

表A-3 服务脚本的子命令

| 子命令 | 行为 |
|----|----|
| `start` | 在tmux会话里运行`dsh --profile <profile>`；最多等待 `--timeout`秒，直到运行时就绪或报告配置需求；已有实例在运行时拒绝启动 |
| `stop` | 请求优雅关闭，最多等待 `--stop-timeout`秒，让执行器完成收尾；从不强制结束进程；写入“主动停止”标记 |
| `restart` | 先停止再启动，等待规则同上；不写入“主动停止”标记 |
| `status` | 打印进程id、健康状况和配置问题；失败部件列在`errors`下，配置需求列在`setup`下 |

脚本接受的参数及对应的环境变量如表A-4所示。

表A-4 服务脚本的参数

| 参数 | 默认值 | 含义 |
|----|----|----|
| `--profile` | 取环境变量`DSH_SUPERAGENT_PROFILE`，未设置时为`superagent` | 加载dsh-superagent的DSH profile；tmux会话名为`dsh-<profile>` |
| `--url` | 取环境变量`DSH_SUPERAGENT_URL`，未设置时为`http://127.0.0.1:3082` | 健康检查地址；修改profile的端口后要同步修改此项 |
| `--timeout` | 60（秒） | 启动等待时限，须为正数 |
| `--stop-timeout` | 300（秒） | 优雅关闭时限，须为正数 |
| `--respect-stop` | 关闭 | 供监控使用：主动`stop`后，不再执行`start`或`restart` |

`status`、`start`、`restart`共用一套退出码，如表A-5所示。

表A-5 服务脚本的退出码

| 退出码 | 含义 | 重启是否有用 |
|----|----|----|
| 0 | 服务正常运行 | 无须重启 |
| 1 | 服务未运行、同时运行了多个实例、无响应，或runtime自身报错 | 可能有用 |
| 2 | 服务在运行，但runtime以外的某个部件报错，如某Source或某允许名单同步（`sync:<source id>`） | 无效，需要人处理 |
| 3 | 服务在运行，正在等待配置 | 无效，需要人处理 |

仍在启动中的Source视为正常；在配置阶段无法检查的飞书机器人也视为正常。

脚本在检出目录的 `.artifacts/` 下留下两类文件，如表A-6所示。

表A-6 服务脚本留下的文件

| 文件 | 位置与规则 |
|----|----|
| 启动日志 | `.artifacts/dsh-superagent-<profile>-<date>-<time>-<pid>.log`，pid是脚本自己的进程号；保留最新20份 |
| 控制文件 | `.artifacts/control/profiles/<profile>/` 下的`manually-stopped`（主动停止标记）、`service.pid`、`operation.lock` |

> **提示**：服务脚本依赖tmux、`ps`和POSIX文件锁，原型没有给出Windows原生的部署步骤。Windows读者可以考虑在WSL里部署。

## A.2 机器配置

机器配置写在profile的`cordis.patch.yml`里，路径是 `~/.dsh/profiles/superagent/cordis.patch.yml`（设置了`DSH_HOME`时以它代替 `~/.dsh`）。把原型的`examples/profile.cordis.patch.yml`复制到该路径，替换原文件，再替换所有尖括号占位符，详解见第5章。示例全文如下；第二行注释的末尾原本指向仓库里的部署文档，这里改写为the deployment guide。

<!-- >>> book A.2#1 (P4168) -->
```yaml
# Example profile configuration ($DSH_HOME/profiles/<profile>/cordis.patch.yml).
# Replace <placeholders> before first start; see the deployment guide.
- id: webserver
  config:
    host: 127.0.0.1
    port: 3082
- id: dsh-superagent
  config:
    stateDir: <absolute path, for example /home/me/.dsh/state/superagent>
# Feishu is optional: uncomment to enable its Source, then set the bot's lark-cli on the Feishu Source.
# - id: dsh-superagent-feishu
#   disabled: false
```
<!-- <<< book -->

示例中3个条目各自的作用如表A-7所示。

表A-7 机器配置的条目

| 条目 | 作用 |
|----|----|
| `webserver` | 面板与管理API的监听地址；`host`必须是`127.0.0.1`，否则管理API拒绝挂载；示例端口为3082 |
| `dsh-superagent` | 原型主插件的机器配置，键见表A-8 |
| `dsh-superagent-feishu` | 飞书Source插件；去掉注释并设置`disabled: false`后才会启用 |

`dsh-superagent`条目只接受如表A-8所示的4个键。

表A-8 dsh-superagent条目的配置键

| 键 | 必需 | 默认值 | 范围 | 含义 |
|----|----|----|----|----|
| `stateDir` | 是 | 无 | 以 `/` 开头的绝对路径 | 存放数据库、锁、`worker-bin`里的命令shim、Agent的Git配置，以及默认的Ticket目录`work`；升级前要备份 |
| `promptMaxChars` | 否 | 100000 | 1000～1000000 | 保存的提示词配置的最大字符数 |
| `admissionContextMaxPages` | 否 | 10 | 1～100 | 一次研判最多读取的Thread上下文页数 |
| `admissionContextTimeoutMs` | 否 | 15000 | 1～90000 | 研判时单次读取上下文的时限，单位毫秒 |

使用这些键时要注意以下3点。

- 后3个键是热更新的：首次启动后可以在面板“设置”的“部署”一组或Plugin Manager里修改，无须重启。`stateDir`不能在那里修改，修改它会重新挂载插件。
- 非法值或未知键会阻止启动，日志中会指明出错的键。日志还会报告旧版本的键（如`repository`、`blockedCommands`），并提示该键现在的位置。
- 状态目录建议用 `<home>/.dsh/state/superagent`，数据库是其中的`orchestrator.sqlite`。

## A.3 设置块

机器配置之外的设置都在面板中修改，也可以通过管理API按块保存（见A.5节）。设置有5个顶层键，结构如图A-1所示。按块保存时，`policy`、`eval`、`executor`和每个`source:<name>` 各是一块；`paused`用`POST executor/pause`单独保存。

（图 A-1 的 mermaid 源：[`diagrams/A-01.mmd`](../diagrams/A-01.mmd)）

图A-1 设置结构

保存时缺省的键取默认值；未知键会被拒绝。Policy版本只由`policy.rules`、`eval.mode`和`policy.sources`计算，修改模型、并发、暂停状态或轮询间隔都不会使已有的Decision失效，详解见第7章。

### A.3.1 顶层与executor

表A-9列出了顶层的`paused`、`sources` 和 `executor`这3个键，执行相关的详解见第8章。

表A-9 顶层键与executor块

| 键 | 默认值 | 取值与范围 | 含义 |
|----|----|----|----|
| `paused` | `false` | 布尔 | 暂停处理；单独保存，不属于`executor`块 |
| `sources.<name>.enabled` | `true` | 布尔 | 是否启用该Source实例 |
| `sources.<name>.config` | `{}` | 由该Source的kind校验 | Source配置，键见表A-12和表A-13 |
| `executor.model` | `null` | `null`或 `{provider, model, reasoningEffort?}` | 执行器使用的模型；为`null`时使用profile的默认模型 |
| `executor.maxWorkers` | 3 | 整数1～16 | 执行器并发上限；人的消息或状态请求可以额外占用1个槽位 |
| `executor.directory` | `''` | 空或绝对路径 | 执行根目录；为空时使用 `<stateDir>/work` |
| `executor.prepare` | `''` | 最长4000字符 | prepare命令；用`sh`在执行根目录下运行，每个Ticket只运行一次，时限10分钟 |
| `executor.blockedCommands` | `[]` | 命令名须匹配 `^[A-Za-z0-9._-]+$` | 执行器不得运行的命令；`gh`、`git`、`lark-cli`不能列入 |

Source实例名须匹配 `^[a-z][a-z0-9-]*$`，内置的两个实例名是`github`和`feishu`。

### A.3.2 policy与eval

授权相关的详解见第7章，policy和eval两个块的键如表A-10所示。

表A-10 policy块与eval块

| 键 | 默认值 | 取值与范围 | 含义 |
|----|----|----|----|
| `policy.rules` | `copy`、`visual`两条，均启用 | 规则id不得重复 | 主动工作的接单规则 |
| `policy.rules[].id` | — | 匹配 `^[a-zA-Z0-9_-]{1,80}$` | 规则id |
| `policy.rules[].name` | — | 1–100字符 | 规则名，例如`Copy fixes`、`Visual fixes` |
| `policy.rules[].enabled` | — | 布尔 | 是否启用 |
| `policy.rules[].instruction` | — | 1～2000字符 | 规则说明，主Session研判时和执行器工作时都会读到 |
| `policy.sources.<name>.allowed` | `[]` | 条目结构由Source校验（通用上限：`id`不超过200字符，`name`不超过100字符） | 允许名单；所有名单都为空时，任何请求都无法成为Ticket |
| `policy.sources.<name>.admission` | `{}` | 键为准入表的行键，值为该行的3格 | 准入表，见A.3.5节 |
| `policy.sources.<name>.bots` | 无 | 由Source校验 | bot名单；名单上bot的消息至多成为`inferred`候选 |
| `eval.mode` | `observe` | `off`、`observe`、`auto` | 接单模式（accept mode） |
| `eval.timeoutSeconds` | 120 | 整数30～600 | 一次Eval的时限；超时后重新排队两次，第三次超时记为`unavailable` |
| `eval.model` | `null` | `null`或 `{provider, model, reasoningEffort?}` | 研判使用的模型；为null时使用profile的默认模型 |

3种接单模式的效果如表A-11所示。

表A-11 3种接单模式的效果

| 模式 | 效果 |
|----|----|
| `off` | 任何`inferred`消息都不成为候选 |
| `observe` | 研判`inferred`候选；正面研判记为`ignore`，并标注would accept，但不接受任何工作 |
| `auto` | `inferred`候选的研判结果为正面时即接单 |

`explicit`请求在3种模式下都有效。

### A.3.3 GitHub Source配置

GitHub Source实例名为`github`，`config`的键如表A-12所示，详解见第6章。

表A-12 GitHub Source的配置键

| 键 | 默认值 | 范围 | 面板标签 | 含义 |
|----|----|----|----|----|
| `repository` | `''` | `owner/name` | 监听的仓库 | 监听的仓库 |
| `cli` | `''` | 命令名或绝对路径 | 智能体的GitHub CLI | Agent账号的`gh`包装脚本，例如 `/home/me/.local/bin/gh-agent` |
| `pollSeconds` | 60 | 60～3600 | 轮询间隔/秒（高级） | GitHub要求更长间隔时以GitHub为准 |
| `failuresBeforeError` | 3 | 1～20 | 连续失败几次后报告异常（高级） | 单次网络中断会在下次轮询时自动重试 |
| `observeIssues` | `false` | 布尔 | 接收仓库里的新Issue | 打开后新Issue行变为“全部” |
| `observePulls` | `false` | 布尔 | 接收仓库里的新PR | 打开后新PR行变为“全部” |
| `observeComments` | `false` | 布尔 | 接收仓库里的评论 | 打开后评论行变为“全部” |
| `observeCi` | `false` | 布尔 | 接收默认分支的CI | 打开后才接收CI结果 |

修改`repository`或`cli`时，原型会先运行账号检查，确认该账号能推送到仓库，检查成功后重启dsh-superagent。

GitHub的Policy部分有两个名单：`allowed`的条目`id`是GitHub login（匹配 `^[A-Za-z0-9-]+$`），GitHub条目只有`id`，不能带`name`；`bots`的条目`id`可以带`[bot]`后缀，例如`dependabot[bot]`。

### A.3.4 飞书Source配置

飞书Source实例名为`feishu`，`config`的键如表A-13所示，详解见第6章。

表A-13 飞书Source的配置键

| 键 | 默认值 | 取值与范围 | 面板标签 | 含义 |
|----|----|----|----|----|
| `cli` | `''` | 命令名或绝对路径 | 机器人的lark-cli | 只允许机器人身份（strict mode bot）的`lark-cli`包装脚本 |
| `chats` | `[]` | 条目 `{chatId, name?, listen}`；`chatId`形如`oc_…`，不得重复；`name`不超过60字符 | 接收的群 | 已配置的群 |
| `chats[].listen` | — | `mentions`、`all` | 接收：仅 @ / 全部消息 | 该群接收全部消息，或只接收 @ 机器人的消息 |
| `otherChats` | `none` | `none`、`mentions` | 其他群：不接收 / 仅 @ | 对机器人所在的其他群的接收方式 |
| `directMessages` | `true` | 布尔 | 接收私聊 | 是否接收私聊 |
| `readPageSize` | 20 | 1～50 | 每页消息数（高级） | Agent读Thread和群历史时每页的消息数 |
| `linkTimeoutMs` | 5000 | 1～90000 | 原消息链接的查询时限 / 毫秒（高级） | 查询原消息链接的时限 |

飞书的Policy部分有3项：`allowed`的条目`id`是用户的`open_id`（形如`ou_…`），可带`name`；`syncChat`是同步来源群的chat id（形如`oc_…`，空表示不同步），启动时和单击“立即同步”（Sync now）时，原型把名单替换为该群的成员；`bots`的条目`id`是App ID（`cli_…`）或`open_id`（`ou_…`）。

### A.3.5 准入表的行与格

每个Source的Policy部分有一张准入表`admission`，行是接收范围，格是发送者与 @ 的组合。行键如表A-14所示。

表A-14 准入表的行键

| Source | 行键 | 对应范围 |
|----|----|----|
| GitHub | `issues`、`pulls`、`comments` | 新Issue、新PR、评论 |
| GitHub | `ci` | 默认分支的CI |
| 飞书 | `oc_…`（群的chat id） | 每个已配置的群 |
| 飞书 | `other` | 其他群（`otherChats`为`mentions`时才接收） |
| 飞书 | `direct` | 私聊 |

准入表每行最多3格，各格的含义、可选值与默认值如表A-15所示。

表A-15 准入表3格的可选值与默认值

| 格 | 含义 | 可选值 | 默认值 |
|----|----|----|----|
| `listedUnaddressed` | 在名单上，未 @ Agent | `inferred`、`ignore` | `inferred` |
| `unlistedAddressed` | 不在名单上，@ 了Agent | `explicit`、`inferred`、`ignore` | `ignore` |
| `unlistedUnaddressed` | 不在名单上，未 @ Agent | `inferred`、`ignore` | `ignore` |

在名单上且 @ 了Agent的消息（飞书里也包括名单上的人发来的私聊）总是`explicit`，不占用格子。两个“未 @”格只在该范围接收全部消息时可用：GitHub打开对应的`observe*` 开关，飞书群设为“全部消息”。`ci`行没有发送者，只有`unlistedUnaddressed`一格；`other`和`direct`行只有`unlistedAddressed`一格。

## A.4 执行环境变量

prepare命令和执行器共用同一组执行变量：prepare命令以环境变量的形式读取它们，执行器则在提示词中读到它们的值和说明。这些变量都不含凭据，它们背后的执行设置只能在面板或管理API上修改，详解见第8章。原型注册的全部执行变量如表A-16所示。

表A-16 原型注册的执行变量

| 变量 | 注册者 | 含义 |
|----|----|----|
| `DSH_SUPERAGENT_DIR` | 执行器 | 这个Ticket的执行目录，执行器Session在其中工作 |
| `DSH_SUPERAGENT_NAME` | 执行器 | Ticket的短名，也是执行目录的名字 |
| `DSH_SUPERAGENT_TICKET` | 执行器 | Ticket id |
| `DSH_SUPERAGENT_BLOCKED_COMMANDS` | 执行器 | 禁止调用的命令，以空格分隔 |
| `DSH_SUPERAGENT_GITHUB_REPOSITORY` | GitHub Source | Source监听的仓库，格式为`owner/name` |
| `DSH_SUPERAGENT_GITHUB_ACCOUNT` | GitHub Source | Agent账号的login |
| `DSH_SUPERAGENT_GITHUB_COMMIT_EMAIL` | GitHub Source | Agent账号的提交邮箱 |
| `DSH_SUPERAGENT_GITHUB_NUMBER` | GitHub Source | 发起Ticket的Issue或PR编号；Ticket不是由GitHub发起时为空 |
| `DSH_SUPERAGENT_GITHUB_PR_HEAD` | GitHub Source | 发起Ticket的PR的head引用`refs/pull/<编号>/head`；不是PR时为空 |
| `DSH_SUPERAGENT_FEISHU_BOT` | 飞书Source | 飞书机器人，`lark-cli`以它的身份运行 |
| `DSH_SUPERAGENT_FEISHU_CHAT` | 飞书Source | 发起Ticket的飞书群chat id；Ticket不是由飞书发起时为空 |

Ticket专属的值（目录、短名、id、编号、PR head、群）来自Ticket目录和发起它的Trigger，其余来自当前部署设置。Agent在仓库里创建的PR，分支最后一段等于`DSH_SUPERAGENT_NAME`时（例如`agent/$DSH_SUPERAGENT_NAME`）会关联到该Ticket。

另有两个变量仅供服务脚本使用，不进入执行环境：`DSH_SUPERAGENT_PROFILE`和`DSH_SUPERAGENT_URL`，见A.1节。

## A.5 管理API

管理API是面板使用的本地HTTP接口，Agent和脚本也可以调用。第9章9.7节概述了它与面板的关系，信任边界见13.3.5节。

### A.5.1 地址与请求头

调用管理API前要确认4项条件，如表A-17所示。

表A-17 管理API的地址与请求头

| 项 | 要求 |
|----|----|
| 地址 | `http://127.0.0.1:<port>/orchestrator/api/`，`<port>` 是profile里`webserver`的端口 |
| 必需请求头 | `x-orchestrator-request: 1` |
| Host | 必须是`127.0.0.1:<port>` 或`localhost:<port>` |
| Origin | 为空或同源；缺少请求头、Host不符或`Origin`来自其他站点时返回403 |

通过管理API保存设置的权限与面板相同，可以修改执行环境和部署检查用到的账号字段；主Session通过工具保存设置时无法修改这些字段。下面是原型部署文档给出的保存GitHub Source的示例：先读出当前revision，再只写`repository`和`cli`这两个键，其余键取默认值。运行该示例需要`jq`；第三行的`PUT`会真正改写GitHub Source的仓库和CLI，并触发账号检查，只想读取设置时不要运行这一行。

<!-- >>> book A.5.1#1 (P4508) -->
```bash
api=http://127.0.0.1:3082/orchestrator/api
rev=$(curl -s -H 'x-orchestrator-request: 1' $api/settings | jq '.sources[] | select(.id == "github") | .revision')
curl -s -X PUT -H 'x-orchestrator-request: 1' -H 'content-type: application/json' $api/settings/source:github \
  -d "{\"value\": {\"enabled\": true, \"config\": {\"repository\": \"acme/widgets\", \"cli\": \"$HOME/.local/bin/gh-agent\"}}, \"revision\": $rev}"
```
<!-- <<< book -->

> **注意**：这条命令只适合首次填写仓库和CLI。在已有配置上照搬这条命令，会把4个“全收”开关和`pollSeconds`、`failuresBeforeError`重置为默认值。修改已有配置时，先`GET settings`读出整块，在整块上修改后再写回，写法见6.2节。

### A.5.2 稳定路由

原型的部署文档承诺，有一批路由和字段保持稳定，可供Agent依赖；其他路由只为面板服务，会随面板一起变化。这些稳定的路由及其返回内容或作用如表A-18所示。

表A-18 管理API的稳定路由

| 请求 | 返回或作用 |
|----|----|
| `GET state` | `setup`（`problem`、`feishuProblem`，各为`null`或含`place`、`code`、`values`、`detail`的问题；解析后有`accounts`）；`health`（每个部件的`state`、`detail`、`at`，`state`取`starting`、`ready`、`paused`、`error`）；`load`（`running`、`queued`、`maxWorkers`）；`paused`；`masterId` |
| `GET settings` | `blocks`（`policy`、`eval`、`executor`，各含`value`与`revision`）；`sources`（每个实例的`id`、`kind`、`installed`、`value`、`revision`、表单和setup `problem`）；`policyVersion`；`environment`（`root`、`variables`） |
| `GET sources` | 每个Source的`state`（`missing`、`off`、`error`、`setup`、`starting`、`paused`、`ready`）、各部件`health`、`problem`、近一天的`stats`、`filtered`、`dropped` |
| `PUT settings/<block>`，请求体 `{"value": …, "revision": n}` | 整块保存设置；返回`saved`、新`revision`、`policy_changed`、`restarting`；缺省的键取默认值 |
| `POST executor/pause`，请求体 `{"paused": true}` 或`false` | 暂停或恢复处理；返回`paused` |
| `POST setup/check` | 通过重启dsh-superagent重新运行部署检查，返回`restarting: true`；没有需要修复的问题时拒绝该请求 |
| `POST policy-sync/<source id>` | 立即同步该Source的允许名单；返回`policy` |
| `GET prompts` | 返回`current`（含`revision`与`config`）、`defaults`、`sections`、`skillName`、`builtin`、`skillPrefix` |
| `PUT prompts`，请求体 `{"config", "baseRevision"}` | 保存提示词配置，返回新`revision` |
| `POST tickets/<id>/retry`、`POST tickets/<id>/stop` | 重试或停止Ticket，与面板上的操作相同 |

`<block>` 取`policy`、`eval`、`executor`或`source:<name>`。修改仓库或CLI时，原型会先运行对应的部署检查；检查失败时返回400，详细信息在`setup`字段中。账号修改成功后，或在部署检查尚未通过时进行任何保存，响应中都会返回`restarting: true`，重启期间API暂时不可用。等服务恢复后再发送下一次请求，revision以PUT返回的新值为准。

### A.5.3 错误码

被拒绝的请求会返回状态码和英文的`error`文本，各状态码对应的情形如表A-19所示。

表A-19 管理API的错误状态码

| 状态码 | 情形 |
|----|----|
| 400 | 值无效（`issues`列出每处的`path`）；账号检查失败（`setup`）；固定的拒绝（`code`与`values`）；请求体不是JSON或过大 |
| 403 | 缺少`x-orchestrator-request`请求头、Host不符，或`Origin`来自其他站点 |
| 404 | 对象不存在 |
| 409 | revision已过期，设置在你读取之后被修改过 |
| 500 | 其他错误 |

### A.5.4 健康条目

`GET state`返回的`health`按职责分组，详解见第12章。排障时可以按条目定位出问题的部件，各条目报告的内容如表A-20所示。

表A-20 GET state健康条目的报告内容

| 条目 | 报告内容 |
|----|----|
| `runtime` | 应用本身 |
| `models` | 等待模型额度重试的Session |
| `evals` | 近一小时内、之后既没有新判断也没有被单击过“不再提示”的unavailable Eval |
| `assessment`、`launch`、`delivery`、`relay`、`notice`、`reply` | 存储的待办工作；`delivery`统计等待中的投递，`reply`覆盖Channel消息 |
| `worker` | 执行器Session的事件处理；首次失败后才出现 |
| `github`、`feishu`、`history` | Source的轮询、事件和历史恢复 |
| `sync:<source id>` | 允许名单同步 |

## A.6 模型可见的工具

原型给主Session和执行器Session注册的应用工具都以`orchestrator_` 开头。阅读日志或Session历史时可以借助表A-21和表A-22判断模型正在执行的操作。工具的代码结构与扩展方法见第11章。

### A.6.1 主Session的14个应用工具

主Session的应用工具按用途分组如表A-21所示。

表A-21 主Session的应用工具

| 用途 | 工具 | 作用 |
|----|----|----|
| 读取与路由 | `orchestrator_read` | 读取主Session可用的资源，例如设置块及其revision、提示词配置 |
| 读取与路由 | `orchestrator_route` | 一次处理1～20项：把`explicit`请求接为新Ticket、把Trigger挂到已有Ticket、按人的停止消息停止Ticket，或忽略候选 |
| 管理Ticket | `orchestrator_ticket_retry` | 应人的明确请求，为报告`failed`、`blocked`或Input未送达的Ticket创建新的Assignment |
| 管理Ticket | `orchestrator_ticket_request_status` | 向回合已结束却没有报告的空闲Ticket索取一份状态报告 |
| 管理Ticket | `orchestrator_ticket_note` | 把其他工作中得到的事实告诉某个Ticket的执行器，不授予任何权限 |
| 重新评估 | `orchestrator_trigger_requeue` | 把Trigger重新排队研判，如在Source的访问权限变化后 |
| 研判主动工作 | `orchestrator_eval` | 载入主动候选的消息窗口及其Thread上的Ticket |
| 研判主动工作 | `orchestrator_eval_read` | 按`trigger_id`读取候选的更多上下文：消息、图片、根消息、父消息、Thread分页、文件或目录 |
| 研判主动工作 | `orchestrator_eval_decide` | 在`orchestrator_eval`后记录研判的Decision |
| 沟通与退订 | `orchestrator_reply` | 发送对人提问的回答、`ready`结果或需要人处理的事项；进度一类消息会被拒绝 |
| 沟通与退订 | `orchestrator_thread_unsubscribe` | 删除某个Thread上的全部Ticket订阅 |
| 配置 | `orchestrator_settings_save` | 应人明确的配置请求保存一个设置块（`policy`、`eval`、`executor`、`pause`或某个Source） |
| 配置 | `orchestrator_policy_sync` | 从Source保存名单的位置刷新该Source的Policy部分，作用与面板上的同步按钮相同 |
| 配置 | `orchestrator_prompts_save` | 应用户的明确请求，按`baseRevision`保存完整的提示词配置，下次模型请求时生效 |

主Session另外只保留DSH的`skill`、`bash`、`read`、`read_image`、`job_output`、`job_list`、`job_kill`。主Session的shell命令中，处于命令位置的`sleep`、超过30秒的`timeoutMs`，以及超过5秒的`job_output`等待都会被拒绝。

### A.6.2 执行器的6个应用工具

每个执行器Session注册了6个应用工具，如表A-22所示。

表A-22 执行器的应用工具

| 工具 | 作用 |
|----|----|
| `orchestrator_read` | 分页读取本Ticket的资源，例如被截断的Assignment或Trigger的全文 |
| `orchestrator_ack` | 在开始实质工作前确认一条原始请求，以回复的形式发出，上限100词 |
| `orchestrator_report` | 汇报`progress`、`ready`、`blocked`、`failed`或`dropped`，可附带human_action问题和pr_number |
| `orchestrator_thread_unrelated` | 停止关注一个后来关联到本Ticket、但与本Ticket无关的Thread，交回其中的跟进，并告知主Session原因 |
| `orchestrator_thread_follow` | 只为了解情况而关注一个相关Thread，例如另一个Issue或PR |
| `orchestrator_trigger_handback` | 把超出范围或属于其他Ticket的消息交回，重新进入Eval；每条消息只能交回一次 |

执行器还保留profile中实际可用的文件、搜索、shell、作业、网页、skill、待办和子Agent工具；Ticket结束后，所有工具调用都会被拒绝。

## A.7 扩展点与源文件

无须修改代码即可完成的扩展排在前面，各类扩展需要修改的位置如表A-23所示。

表A-23 扩展点与修改位置

| 扩展 | 需要改代码 | 修改位置 | 详解 |
|----|----|----|----|
| 新增规则 | 否 | 面板“设置”中“评估”一组的“接单规则”（Accept rules），或`PUT settings/policy`；单击“评估→在各来源上”可查看各Source的名单和准入表 | 第7章 |
| 团队3段 | 否 | 面板“提示词”页，或`PUT prompts`；段键`communication`、`scope`、`delivery` | 第10章 |
| 覆盖内置部件 | 否 | 同上，按部件键覆盖15个内置部件 | 第10章 |
| 团队自定义skill | 否 | 同上，写在提示词配置的`skills`里；名字匹配 `^[a-z][a-z0-9-]*$`，不能用`feishu`、`github`；注册时加前缀`dsh-superagent-` | 第10章 |
| 修改内置提示词默认文本 | 是 | `prompts/*.md`（每句一行，空行分段）；`tests/cards.spec.ts`检查内置文本必须陈述的规则 | 第10章 |
| 新增应用工具 | 是 | 主Session改`src/app/tools/main.ts`，执行器改`src/app/tools/executor.ts`，用`src/app/tools/tool.ts`的`tool()`定义；`tests/model-surface.spec.ts`检查模型可见表面 | 第11章 |
| 让执行器用上新的DSH工具 | 是 | `src/app/sessions.ts`的`WORK_TOOLS`，并确认bundle的`cordis.patch.yml`中worker preset已安装对应插件 | 第11章 |
| 新增Source | 是 | 见表A-24 | 第11章 |

以新建一个webhook Source为例，新增Source需要修改的文件如表A-24所示。

表A-24 新增Source需要修改的文件

| 文件 | 改动 |
|----|----|
| `src/sources/kind.ts` | 只读；定义`SourceKind`协议，新Source按此协议实现 |
| `src/sources/webhook.ts`（新建） | kind定义（schema、fields、health、scope、channel、policy、environment）、插件入口和轮询循环；可参照`src/sources/github.ts` |
| `src/kv.ts` | 登记轮询游标的键 |
| `tsdown.config.ts` | `entry`增加 `'webhook-watch': 'src/sources/webhook.ts'` |
| `package.json` | `exports`增加 `"./webhook-watch": "./lib/webhook-watch.js"` |
| `cordis.patch.yml`（bundle） | `insert`增加`id: dsh-superagent-webhook`、`name: dsh-superagent/webhook-watch`、`disabled: true`；再在profile的`cordis.patch.yml`里设置`disabled: false`以启用 |
| `tests/webhook.spec.ts`（新建） | 参照`tests/sources.spec.ts`编写测试 |
| 原型架构文档的模块表与测试表 | 登记`src/sources/webhook.ts`和`tests/webhook.spec.ts`；`tests/docs.spec.ts`检查两张表是否列全，漏登记会导致`pnpm test`失败 |

新Source注册的执行变量使用`DSH_SUPERAGENT_<KIND>_` 前缀，不放凭据，名字里也不要出现`KEY`、`PASSWORD`、`SECRET`、`TOKEN`，否则会被DSH从子进程环境中移除。健康条目名不能和`runtime`、`reply`、`worker`等已有条目冲突，也不能用保留前缀`sync:`。
