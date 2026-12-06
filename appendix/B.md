# 附录B 术语对照表

> 本文是《Super Agent 实战》附录B的 Markdown 版，内容以书为准，按 CC BY-NC-SA 4.0 许可（见仓库根目录 LICENSE-CC-BY-NC-SA-4.0）。其中的代码段与书逐字一致（`>>> book` 标记之间）。书中的“见第X章”指书的章节；本仓库对应的目录见根目录 README。

本附录收录全书用到的术语，供读者随时翻查。B.1节列出DeepSeek原文的设计术语，B.2节列出dsh-superagent原型的领域术语，B.3节列出原型的枚举值和对应的面板文字，B.4节把原文术语和原型里的对应物放在一起对照。

全书的写法约定是：领域名词保留英文原词，动作和通用概念用中文，配置键、枚举值、工具名和命令用代码体。面板支持中英文切换，下文列出的面板中文文字都已对照面板语言包核实。

Session、会话和对话的用法如下。Session一律保留英文，指DSH（以及DeepSeek原文中Agent）运行时的会话单元，如主Session、执行器Session，其名称写作“Session名”。人在GitHub、飞书上与Agent交流的位置按场景写作原Issue、原PR、原群聊，或统称“原消息所在的位置”。“对话”只出现在引用面板文案的地方，如“来源已不再监听这个对话”，指Channel所在的群、私聊或Issue、PR，与Session无关；第11章webhook示例Source的面板文案也把它的conversation称为“对话”。“tmux会话”是tmux自身的术语，与DSH的Session无关。

## B.1 原文术语

本节的术语描述的是原文的设计，原型的行为见B.2至B.4节。DeepSeek原文的设计术语大致按原文的行文顺序排列，“本书章节”一列指该术语主要在什么位置展开，如表B-1所示。

表B-1 DeepSeek原文术语

| 术语 | 英文 | 一句话释义 | 本书章节 |
|----|----|----|----|
| Super-agent | Super-agent | 打破Agent与单次手动Session的绑定，能跨Session保持上下文、同时推进多项复杂任务且互不干扰的连续实体，以及支撑它的系统架构 | 1.2节 |
| 连续 | — | 4个特征之一：在IM、GitHub评论等熟悉的界面里交互，用户感觉始终只有一个Agent | 1.2、1.3节 |
| 高效 | — | 4个特征之一：并行完成多个复杂任务，不必等上一条命令结束就能接收下一条 | 1.2节 |
| 主动 | — | 4个特征之一：持续观察环境事件，推进值得处理的事项，不需要介入时保持安静 | 1.2、1.3节 |
| 持久 | — | 4个特征之一：始终在线，直接接入真实工作环境，长期运行中遇到异常能自动恢复 | 1.2节 |
| 五个模块 | — | 双层架构、事件驱动、面向人的交互、计算/状态/环境分离、Watchdog | 1.4节 |
| Session | Session | Agent与LLM交互的一个上下文单元（常译作“会话”，本书统一写作Session）；原文主张它应当是系统的实现细节，而不是用户的认知负担 | 2.1节 |
| ReAct Loop | ReAct Loop | 模型推理与工具调用交替进行的循环；原文认为单个ReAct Loop无法同时满足四个特征 | 1.4、3.1节 |
| Router层 | Router layer | 常驻的全局路由层，汇聚各入口的用户交互事件，负责任务分派，不直接执行具体任务 | 2.2节 |
| Worker层、Worker | Worker layer | 由上下文彼此隔离、挂载完整执行工具的Session组成，专注单一任务，不直接与人交互 | 2.2节 |
| 序点 | Sequence Point | Router充当的3个全局角色之一，另两个是协调点和记忆；所有跨任务的信息与决策都在Router处汇总 | 1.5、2.2节 |
| 批处理 | Batching | 把Router上一轮推理期间积压的Trigger合并进下一次LLM调用，一并处理 | 2.2、3.5节 |
| 水平切分 | Sharding | 把Router扩展为多个Session；切得越细，吞吐量越大，分片之间的上下文连续性越低 | 2.2、3.6节 |
| Trigger | Trigger | 驱动Agent的环境事件，如群聊消息、邮件与日程提醒、代码审查评论、CI运行结果 | 2.3节 |
| Fast Path / Slow Path | Fast Path / Slow Path | 确定性代码做的低成本判断 / LLM推理做的灵活但高成本的判断 | 2.3节 |
| 两级过滤 | — | 程序层策略（Fast Path）先按来源、群组范围、白名单准入，语义层策略（Slow Path）再由LLM按提示词判断 | 2.3节 |
| Thread | Thread | 同一个PR、同一个IM话题或同一个邮件串下的连续事件构成的事件流 | 2.4节 |
| 订阅与直通 | — | Worker订阅Thread后，该Thread的后续事件由程序直接送达Worker，不再经过Router | 2.4节 |
| Inline / Spill | Inline / Spill | 把近期很可能用到的信息内联进上下文窗口 / 把超预算或低频的信息留在窗口外，只留引用或摘要 | 2.5节 |
| 局部性 | Locality | 按时间和空间上的相邻关系决定先Inline什么，例如相邻消息、所回复的消息 | 1.5、2.5节 |
| 链式召回 | Chain of Recall | 对象带唯一ID并内联关联对象的ID，模型沿ID逐跳读取，按需展开上下文 | 2.5节 |
| 投机执行 | Speculative Execution | 根据环境信号在后台提前尝试，结果有价值就交付，没有价值就丢弃 | 2.6节 |
| 全双工 | full duplex | 后台执行期间前台仍能响应新输入；经典ReAct Loop在工具返回前阻塞，属于半双工 | 3.1节 |
| 异步ReAct Loop | — | 耗时工具改为`start()`和`stop()`，调用后立即返回，完成结果作为一条新事件投递进Session | 3.1节 |
| 多信道交互 | — | 按信道定制说话方式：即时通讯低打扰、给简短结论，GitHub和邮件等异步信道结构化、信息密度高 | 3.2节 |
| 存算分离 | Compute-Storage Separation | “计算、状态与环境的分离”：计算无状态上云，状态存入数据库，执行环境留在原地 | 3.3节 |
| 端侧daemon | — | 部署在执行设备上、不保存Session状态的轻量进程，只负责执行命令和返回结果 | 3.3节 |
| BYOM | Bring Your Own Machine | 把开发机或个人电脑接入云端Agent，作为它的执行环境 | 3.3节 |
| 脑手分离 | Decoupling the brain from the hands | Anthropic提出的思路，原文用它与自己的设计做对照 | 3.3节 |
| Watchdog | Watchdog | 主系统之外由定时消息驱动的Agent Session，既检查基础设施，也检查各Worker是否有实质进展 | 3.4节 |
| 控制回路 | Control Loop | Watchdog构成的外部回路，独立于主系统的内部逻辑 | 3.4节 |
| 消融实验 | — | 原文用合成负载对比Super-agent、移除直通功能的版本和两种单Session方案 | 3.5节 |
| A2A | A2A | 多个隔离的Agent实例之间跨边界协作；原文明确不特指某个协议 | 3.6节 |
| 协同设计 | Co-design | 系统与模型协同设计，例如针对Router的事件判别、批量分派和上下文召回进行专项训练 | 3.6节 |

原文所说的“信道”是IM、GitHub、邮件等与人交互的工作界面；原型里的Channel是Thread的写端，面板译作“渠道”（见B.2节）。两者不是同一个概念。

## B.2 原型领域术语

### B.2.1 领域概念

面板一次只显示一种语言，原型的文档、代码和工具一律使用英文术语，所以正文保留英文原词，便于你快速应用。“面板中文”一列取自面板自带的术语表（单击面板上的(?)按钮可以打开该术语表）。原型的领域概念如表B-2所示。

表B-2 原型领域的概念

| 英文 | 正文写法 | 面板中文 | 一句话含义 |
|----|----|----|----|
| Agent | Agent | 智能体 | dsh-superagent运行的自动化团队成员，通过GitHub账号、飞书机器人等身份在各Source上行动 |
| Main Session | 主Session | 主Session | 评估Trigger、接单派工并回复的DSH Session；代码和提示词里叫`orchestrator` |
| Executor Session | 执行器Session | 执行器Session | 执行器为一个Ticket运行的DSH Session，Session名`worker-<ticket id>`；代码和提示词里叫`worker` |
| Source | Source | 来源 | 一条事件流由插件提供的一种kind加一份实例配置（是否运行、监听哪些内容）构成 |
| Trigger | Trigger | 触发 | Source产生的一个不可变事件，是审计和幂等的单位 |
| Thread | Thread | 线程 | 按时间排列的一串Trigger；同一Thread上同一时间只有一个Eval |
| Correlation | 关联 | 关联 | 一个Trigger同属多个Thread时这些Thread之间的关系，只补充上下文，从不路由 |
| Channel | Channel | 渠道 | Thread的写端，用于确认、回复、提PR和答复评审 |
| Policy | Policy | 策略 | 带版本的接单规则与各Source上的部分（规定谁能通过该Source发起工作） |
| Policy version | Policy版本 | 策略版本 | 规则、各Source上的Policy和接单模式这一组合的标识；每个Mandate都记录所依据的Policy版本 |
| Eval | Eval | 评估 | 把一批Trigger变成一个Decision的过程，分准入和研判两层 |
| Gate | 准入（gate） | 准入 | Eval的确定性第一层，判定谁能发起工作及请求的强度 |
| Assessment | 研判 | 研判 | Eval中由模型做的语义判断 |
| Decision | Decision | 决定 | Eval的结果，取值见B.3节 |
| Mandate | Mandate | 授权 | 接单时授予的内容，包括强度、范围、匹配的规则和所依据的Policy版本，创建后不可变 |
| Ticket | Ticket | 工单 | 一个被授权的工作单位，只有Eval能创建 |
| Assignment | Assignment | 派工 | Ticket与一个执行器实例的绑定；一个Ticket前后可以有多个 |
| Subscription | 订阅 | 订阅 | Ticket与Thread之间的多对多关系，由Thread持有 |
| Fan-out | 扇出 | 扇出 | 把已订阅Thread上的Trigger作为上下文送达Ticket，不带授权 |
| Executor | 执行器 | 执行器 | 运行Assignment的一方，为每个Ticket提供一个执行器Session和一个执行目录 |
| Execution environment | 执行环境 | 执行环境 | 执行器Session和prepare命令运行的环境，由执行器和各Source登记的变量组成，每个变量包含键、值和说明 |
| Report | Report | 报告 | Assignment向Ticket回报的状态，取值见B.3节 |
| Attention | 待人工决定 | 待人工决定 | Ticket上等待人回答的问题 |
| Disposition | 去向 | 去向 | 一个Trigger被过滤、被评估或被扇出的记录 |
| Input | Input | 输入 | 送达Ticket的上下文，包括扇出的Trigger、Policy变更、恢复和文本 |
| Scope | 范围 | 范围 | Mandate允许的工作；扩大范围必须创建新Ticket |
| Strength | 强度 | 强度 | Mandate或Eval所依据的强度，取值见B.3节 |

“人”不是原型的领域概念。Trigger只带着Source给出的发送者标识；允许名单属于各Source的Policy，用该Source自己的身份标识填写；同一个人在不同Source上账号的对应关系写进提示词，由Agent自行读取。

### B.2.2 配置与运维用语

配置键和枚举值保持代码体。正文常用、但不在面板术语表里的配置与运维用语如表B-3所示。

表B-3 配置与运维用语

| 英文 / 代码名 | 正文写法 | 一句话含义 | 本书章节 |
|----|----|----|----|
| DeepSeek Harness | DeepSeek Harness（DSH） | 原型运行的宿主 | 第4章 |
| bundle / profile / preset | bundle、profile、preset | DSH的打包、配置和Session预设概念；原型使用专用profile `superagent` | 第4、5章 |
| `dsh-superagent-router` / `dsh-superagent-worker` | 同左 | 分别是主Session与执行器Session使用的preset，其中前台shell命令运行5秒后转为后台 | 第4、8章 |
| allowed list | 允许名单 | 某个Source上可以发起工作的身份；名单为空时任何请求都无法成为Ticket | 第7章 |
| bot list | bot名单 | 某个Source上能产生推断候选的bot；bot发出的消息永远不能成为明确的请求 | 第7章 |
| admission table | 准入表 | 每个接收范围内，名单内外、是否点名Agent的消息分别如何处理，3格的取值见B.3节 | 第7章 |
| accept mode | 接单模式（accept mode） | 决定推断候选的处理方式，取值为`off`、`observe`、`auto` | 第7章 |
| rule | 规则 | 团队编写的接单规则；默认提供两条：`copy`（Copy fixes）和`visual`（Visual fixes） | 第7章 |
| hand back | 交回 | 执行器把超出本Ticket范围或属于其他Ticket的跟进消息交回，重新进入Eval | 第7、8章 |
| follow-up | 跟进 | 人在已有Ticket的Thread上发来的消息 | 第7章 |
| context-only subscription | 仅上下文订阅 | 执行器为获取上下文而跟随相关Thread，消息送达但不带授权，也不恢复已结束的Ticket | 第7章 |
| prepare command | prepare命令 | 为Ticket准备执行目录的命令，例如取出仓库代码；用`sh`执行，只执行一次 | 第8章 |
| execution root | 执行根目录 | 各Ticket执行目录的上级目录，默认 `<stateDir>/work` | 第8章 |
| stateDir | 状态目录（`stateDir`） | 存放数据库、锁、命令shim（`worker-bin`）、Agent的Git配置和默认执行目录（`work`）的目录，必须是绝对路径 | 第5、13章 |
| `maxWorkers` | 并发上限 | 同时占用执行槽位的Ticket数上限，默认3，范围1–16；人的消息或状态请求可额外占用1个槽位 | 第8章 |
| team sections | 团队段 | 提示词中由团队维护的3段：Communication、Ticket scope、Delivery requirements | 第10章 |
| skill | skill | DSH的skill概念，原型自带若干skill，团队也可以增加或修改；正文不译 | 第10章 |
| panel | 面板 | 监督Agent的管理界面，先列出需要人处理的事项，再给出系统健康状况和历史记录；在DSH Web侧边栏选择Superagent即可打开，默认地址`127.0.0.1:3082` | 第9章 |
| hourly check | 每小时自检 | 构建在日常使用的profile里的定时任务，按状态检查的退出码决定保持沉默、报告问题还是尝试重启 | 第13章 |

团队3段的段名在提示词里是英文，正文照录不译；面板中文界面把它们归在“团队约定”（Team agreements）组下，分别显示为“沟通方式”“工单范围”“交付要求”。

## B.3 枚举值

本节列出你在面板、管理API返回和日志里最常见的枚举值。“面板中文 / English”一列是面板切换语言后显示的文字。

### B.3.1 Decision

Eval的每次结果记为一个Decision，记录在Thread上，如表B-4所示。

表B-4 Decision取值

| 值 | 面板中文 / English | 含义 |
|----|----|----|
| `accept` | 接单 / Accept | 接下工作，一次性创建Ticket、Mandate、Assignment、订阅和确认消息 |
| `stop` | 停止 / Stop | 有人要求停止；停止后收回Mandate，之后Thread上的消息不再恢复这个Ticket |
| `ignore` | 忽略 / Ignore | 不接下工作。接单模式为`observe`时，研判认为可以接单的候选也记为忽略，面板标作“忽略（可接单，仅观察）”（Ignore (would accept; observe only)） |
| `unavailable` | 未完成 / Unavailable | 未能做出判断。Eval第三次超时或研判失败时记为未完成，之后到达的Trigger可以开始新的Eval；Policy变更或按过期Policy做出的决定也记为未完成，这批Trigger会立即按当前版本重新排队 |

较早版本的记录里还可能出现`reopen`（续做/Reopen）。现在，人在已结束Ticket的Thread上发送消息即可直接恢复该Ticket，恢复后沿用原来的Mandate，不再产生这种Decision。旧Ticket的Input列表里相应也可能出现`reopen`（续做/Reopened）。

### B.3.2 Strength与准入表

Strength（强度）表示一次请求的依据有多强，准入不通过的消息不产生候选。各强度值的面板文字和典型情形如表B-5所示。

表B-5 各强度值的面板文字和典型情形如表B-5所示

| 值 | 面板中文 / English | 典型情形 |
|----|----|----|
| `explicit` | 明确 / Explicit | 名单上的人点名Agent，或在已有Ticket的Thread上跟进；准入表某格设为明确的请求 |
| `inferred` | 推断 / Inferred | 名单外的人在已有Ticket的Thread上跟进；准入表某格设为推断的候选；bot名单上的bot点名Agent，或在接收全部消息的范围里发的消息 |

准入表按接收范围设置，每行最多3格；未点名的两格只在接收全部消息的范围里出现，CI结果的行只有最后一格。面板上3种取值分别显示为“明确的请求”“推断的候选”“忽略”。3格的代码键、面板标签、可选值和默认值如表B-6所示。

表B-6 准入表各格的取值

| 代码键 | 面板标签 | 情形 | 可选值 | 默认 |
|----|----|----|----|----|
| `listedUnaddressed` | 名单内 · 未 @ | 在名单上，没有点名Agent | `inferred`、`ignore` | `inferred` |
| `unlistedAddressed` | 名单外 · 点名智能体 | 不在名单上，点名了Agent | `explicit`、`inferred`、`ignore` | `ignore` |
| `unlistedUnaddressed` | 名单外 · 未 @ | 不在名单上，没有点名Agent | `inferred`、`ignore` | `ignore` |

### B.3.3 接单模式

接单模式只影响推断的候选，明确的请求在任何模式下都有效。3种接单模式的面板文字和含义如表B-7所示。

表B-7 3种接单模式的面板文字和含义

| 值        | 面板中文 / English | 含义                                        |
|-----------|--------------------|---------------------------------------------|
| `off`     | 关闭 / Off         | 只处理明确的请求，不评估其他Trigger         |
| `observe` | 仅观察 / Observe   | 默认值。评估其他Trigger并记录研判，但不接单 |
| `auto`    | 自动接单 / Auto    | 其他Trigger符合某条规则时接单               |

原型文档建议从`observe`起步，查看记录下来的Decision后再切换到`auto`。

### B.3.4 Assignment状态

Assignment的状态独立于Ticket变化，如表B-8所示。

表B-8 Assignment状态

| 值 | 面板中文 / English | 含义 |
|----|----|----|
| `pending` | 待启动 / Pending | 已创建，执行器尚未开始执行 |
| `running` | 执行中 / Running | 执行器Session正在运行 |
| `ended` | 已结束 / Ended | 这次派工结束；只有它的最后一份Report能从执行器一侧结束Ticket |

### B.3.5 Report状态

Report是执行器通过Assignment向Ticket回报的状态，如表B-9所示。

表B-9 Report状态

| 值 | 面板中文 / English | 含义 |
|----|----|----|
| `progress` | 进展 / progress | 工作正在进行 |
| `waiting` | 等待 / waiting | 执行器正在等待新的Trigger |
| `ready` | 就绪 / ready | 结果已就绪：没有PR时Ticket直接以“已完成”结束；有PR时Ticket进入“待验收”，等PR关闭或合并后结束 |
| `blocked` | 受阻 / blocked | 需要人介入以解除阻碍 |
| `failed` | 失败 / failed | 需要人介入才能恢复 |
| `dropped` | 无需处理 / no action needed | 没有需要处理的工作 |

### B.3.6 Ticket阶段

每个未结束的Ticket都处于一个阶段，这个阶段由它正在等待的对象决定。判定细节见第8章，面板用法见第9章。原型按表B-10中各行自上而下依次判定Ticket所处的阶段，取第一条满足条件的行，如表B-10所示。

表B-10 Ticket阶段

| 阶段 | 条件（简述） | 面板中文 / English |
|----|----|----|
| `person` / delivery | 向执行器Session投递Input失败 | 输入未送达 / Input undelivered |
| `person` / answer | 有一个Attention | 待回答 / Awaiting answer |
| `person` / review | 最新Report为`ready` | 待验收 / Awaiting review |
| `person` / blocked、failed | 最新Report为`blocked`或`failed`，之后没有人的消息 | 待处理受阻 / Blocked；待处理失败 / Failed |
| `working` / queued | 没有Assignment，或Assignment尚未启动 | 排队中 / Queued |
| `idle` | 最新Report为`waiting`，或Assignment已结束 | 等待新触发 / Waiting for a Trigger |
| `working` | 其余情况 | 执行中 / Working |

`person`阶段表示没有人的输入，Ticket就无法继续。Ticket结束后，面板显示“已结束”（ended），并标出结束结果：已完成（Completed）、PR已合并（Pull request merged）、PR已关闭（未合并）（Pull request closed unmerged）、无需处理（Nothing to do）或人工停止（Stopped by a person）。

### B.3.7 Input种类

Ticket详情里列出它收到的每条Input，如表B-11所示。

表B-11 Input种类

| 种类 | 面板中文 / English | 含义 |
|----|----|----|
| `trigger` | 触发 / Trigger | 订阅的Thread上的Trigger，或主Session明确挂接（attach）到这个Ticket上的Trigger |
| `policy-changed` | 策略变更 / Policy change | Policy的变更影响到这个Ticket |
| `resumed` | 恢复：线程上有人发了新消息 / Resumed by a new message on its thread | 人的消息恢复了已结束的Ticket，Mandate不变 |
| `text` | dsh-superagent说明 / dsh-superagent note | 原型自己给出的文字说明 |
| `note` | 主Session的备注 / Orchestrator note | 主Session从其他工作带来的事实，只作上下文，不请求也不授权 |

### B.3.8 Source状态

来源页为每个Source显示一个状态。根据表B-12自上而下地判定Source状态，取第一个满足条件的状态，如表B-12所示。

表B-12 Source状态

| 值 | 面板中文 / English | 含义 |
|----|----|----|
| `missing` | 插件未安装 / Plugin not installed | 提供这个Source的插件没有加载，配置保持保存时的状态 |
| `off` | 已关闭 / Off | 这个Source被停用 |
| `error` | 出错 / Failing | 这个Source的部署检查未通过，或它的某个部件报错 |
| `setup` | 等待部署检查 / Waiting for the deployment check | 全局部署检查未通过，所有Source都在等待 |
| `starting` | 启动中 / Starting | 有部件仍在启动 |
| `paused` | 待处理 / Pending | 有部件处于暂停状态 |
| `ready` | 运行中 / Running | 正常运行 |

## B.4 原文与原型的术语对应

原型实现了原文的部分设计。表B-13所示为原文术语与原型对应物。表B-13把原文机制和原型里的对应物放在一起：左列是阅读原文时会遇到的术语，中列是你在原型的面板、配置和日志里会看到的对应术语，“无”表示原型里没有对应实现。

表B-13 原文术语与原型对应物

| 原文术语 | 原型对应物 | 说明 | 本书章节 |
|----|----|----|----|
| Router层 | 主Session（`orchestrator`） | 用`dsh-superagent-router` preset，DSH工具集只含路由所需（没有子Agent、网络、文件搜索和写文件），负责评估、接单派工和回复 | 2.2节、第4章 |
| Worker、Worker Session | 执行器Session（`worker`） | 每个Ticket一个，Session名`worker-<ticket id>`，用`dsh-superagent-worker` preset | 2.2节、第8章 |
| Trigger、Thread | Trigger、Thread | 同名概念；什么算一个事件、哪些事件属于同一个Thread，由各Source定义 | 第4、6章 |
| 两级过滤 | Source的监听范围+准入+研判 | 监听范围和准入是确定性的Fast Path，研判由模型完成，相当于Slow Path | 2.3节、第6、7章 |
| 程序层策略的“仅响应明确请求/作为候选/直接忽略” | 准入表的`explicit`、`inferred`、`ignore` | 按接收范围逐格设置 | 第7章 |
| 语义层策略 | 规则+研判 | 团队用自然语言写规则，研判对每条启用的规则各判断一次 | 第7章 |
| 订阅与直通 | Subscription扇出 | 已订阅Thread上的Trigger不经过Eval直接送达Ticket，不带新的授权 | 2.4节、第7章 |
| Worker取消订阅 | 执行器退订无关Thread | 执行器只能退订与本Ticket无关的Thread，并交回它在该Thread上负责的跟进消息；Ticket起始的Thread和Source让它跟随的Thread（如它的PR）不能退订 | 第7章 |
| 交回Router重新分派 | 交回（hand back） | 超出Ticket范围或属于其他Ticket的跟进消息被交回，重新进入Eval | 第7章 |
| Inline、Spill、链式召回 | Trigger卡片内联、截断内容带资源指针、`orchestrator_read` | 模型沿资源逐级读取Trigger、Thread等对象 | 2.5节 |
| 投机执行 | 规则 + 接单模式`auto` | 无人请求的主动工作必须命中规则；默认的`observe`只记录“可接单” | 2.6节、第7章 |
| 批处理 | 同一Thread的Eval串行，期间到达的Trigger合并进下一批 | 原型按Thread合并，原文讲的是Router一轮推理的合并 | 2.2节、第4章 |
| 全双工、异步ReAct Loop | 前台shell命令5秒后转为后台 + `noWait`守卫 | 作业完成后作为消息唤醒Session；主Session拒绝`sleep`和长时间等待 | 3.1节、第8章 |
| 多信道交互规范 | 内置回复规范 + Communication团队段 | IM消息硬上限100词，由工具强制，团队段无法修改；Communication团队段默认要求聊天消息只发一句短句，每条GitHub消息以披露行This is by an automated agent, not a human开头 | 3.2节、第10章 |
| 存算分离 | 单个SQLite文件 + 先存储后执行 | 状态都在 `<stateDir>/orchestrator.sqlite`；副作用在事务提交后才执行，重启后带恢复说明继续执行 | 3.3节、第4章 |
| 端侧daemon、BYOM | 无 | 原型单机运行，执行器以运维者的系统用户在本机执行 | 3.3节 |
| Watchdog、控制回路 | 每小时自检 | 范围更窄，构建在日常使用的profile里，按`scripts/dsh-superagent status`的退出码决定保持沉默、报告问题还是尝试重启 | 3.4节、第13章 |
| 水平切分 | 无 | 原型只有一个主Session | 3.6节 |
| A2A | 无 | 原型只部署单个实例（一个主Session加各Ticket的执行器Session），没有与其他Agent实例通信的机制；A2A在原文里也是开放问题 | 3.6节 |
| 信道 | Source（读）与Channel（写） | 原文的“信道”在原型里拆成读端Source和写端Channel | 第4、6章 |

此外还有一处差异需要特别注意：原文的Worker不直接与人交互，原型的执行器可以直接确认并处理授权范围内的跟进消息。
