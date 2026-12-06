# 附录C 资源索引

> 本文是《Super Agent 实战》附录C的 Markdown 版，内容以书为准，按 CC BY-NC-SA 4.0 许可（见仓库根目录 LICENSE-CC-BY-NC-SA-4.0）。其中的代码段与书逐字一致（`>>> book` 标记之间）。书中的“见第X章”指书的章节；本仓库对应的目录见根目录 README。

本附录列出本书依据的上游资源，供你查原文、读源码和跟进更新，最后一节介绍本书的配套仓库。全书正文不给出链接，所有上游URL都集中列在本附录中。

各条资源按与本书的关系排列：先列一手材料（DeepSeek原文、原型仓库），再列DSH，最后是第三方的转述与解读。各处说法不一致时，以原型仓库的文档为准，其次是原型的源码与提示词，再次是DeepSeek原文，媒体转述排在最后。

## C.1 DeepSeek原文

本书第1–3章介绍的设计思想都出自DeepSeek发布的一篇文章，这篇文章的基本信息如表C-1所示。

表C-1 DeepSeek原文的基本信息

| 项目 | 内容 |
|----|----|
| 中文标题 | 《Super-agent设计探索：迈向更自主的Agent系统》 |
| 英文标题 | *Exploring Super-agent Design: Towards a More Autonomous Agent System* |
| 首发时间与平台 | 2026年10月31日，DeepSeek微信公众号 |
| 作者 | Yujia Qiao完成系统实现和写作；DeepSeek Harness团队多位成员参与审阅讨论 |
| 篇幅 | 9节，含14张图，其中3张是实验结果图表 |
| 与原型的关系 | 文末说明，文中部分设计已在dsh-superagent-prototype中实现，并通过“阅读原文”链接到GitHub仓库 |

英文标题出自原型仓库README的开头说明。README同时指出，公开的原型为发布做过改编，与团队内部版本以及文章描述的实现并不完全一致，文章中有些设计是后续方向，原型尚未实现。本书第4章的表4-4正是据此区分“原文”与“原型”。

原文发布在DeepSeek微信公众号上。如需阅读中文全文，可以在微信中找到该公众号，按标题搜索；如需先阅读完整的中文转述，可以参考C.4.1节介绍的智东西全文转述。

> **提示**：阅读原文时，请留意第7节的实验设置。实验使用合成负载，用只消耗时间、不进行代码修改的占位工具代替编码，消息间隔与任务时长按1/4缩放，每个方案重复5次。本书第3章引用实验数字时都以这些设置为前提。

## C.2 原型仓库

原型仓库是本书第4–13章的主要依据，其基本信息如表C-2所示。

表C-2 原型仓库的基本信息

| 项目 | 内容 |
|----|----|
| 地址 | https://github.com/deepseek-ai/dsh-superagent-prototype |
| 许可 | MIT（版权声明为2026 DeepSeek Harness Team） |
| 包名与版本 | `dsh-superagent`，`package.json`中的版本为`0.1.0` |
| 形态 | DeepSeek Harness的bundle，面向单个GitHub仓库，可选接入飞书 |
| 本书核对的提交 | `8c32a9dc5d72c033816c6a8110b37f40cf94fba4`（短哈希`8c32a9d`），默认分支`main` |

第1、4、5章与附录A的命令中出现的 `<this repository>`，替换为表C-2中的地址即可，例如`git clone https://github.com/deepseek-ai/dsh-superagent-prototype dsh-superagent`。

README用一句话给原型定位：面向单个GitHub仓库的主动式编码Agent，打包为DeepSeek Harness的bundle。它监听GitHub，也可以监听飞书；获准的人向它提出请求时，它创建一项工作，在自己的Agent Session和目录里完成，再回到原Issue或原群聊里答复，例如提交一个Pull Request。

### C.2.1 按顺序阅读的编号文档

README要求按编号顺序阅读文档，每篇文档只以前面几篇为基础。原型仓库共有9篇编号文档，按阅读顺序排列如表C-3所示。

表C-3 原型仓库的编号文档

| 编号 | 标题 | 内容概要 | 本书对应章节 |
|----|----|----|----|
| 000 | Philosophy | 阐述核心原则“少占人的注意力，多给价值”，以及该原则对Agent、设计和运维者的要求 | 第4章 |
| 001 | Domain model | 定义Source、Trigger、Thread、Eval、Ticket、Mandate等概念及各自的规则，并列出被否决的概念 | 第4章 |
| 002 | Authorization | 规定哪些人可以发起工作、工作可以包含哪些内容，涵盖准入、强度、准入表、接单模式与规则、Policy版本、恢复与停止 | 第7章 |
| 003 | Execution | 说明已接受的Ticket如何经过执行、交付和恢复，涵盖阶段表、执行器、合并、结束、故障与恢复 | 第8章 |
| 004 | Prompts | 说明Agent读到的内容、团队可以修改的部分以及改动的生效时机，涵盖团队3段、组装与优先级、内置原则、版本 | 第10章 |
| 005 | Panel | 说明面板要回答的3个问题，以及各标签页、Settings分组、搜索和设计原则 | 第9章 |
| 006 | Deployment | 说明安装、配置和运维，涵盖账号、安装、机器配置、启停、设置检查、升级、排障 | 第5、6、9、12、13章 |
| 007 | Architecture | 面向开发者的实现指南，涵盖核心类与胶水层、依赖规则、模块、测试、持久化、模型接口 | 第11章 |
| 008 | Cookbook | 扩展示例，目前只有一个场景：新增一种Source（示例名为`webhook`） | 第11章 |

这些链接固定指向本书核对的提交，内容不会随上游更新而变化；如需查看最新版本，将链接中的提交哈希替换为main即可。各篇文档的链接如下：

- 000 Philosophy：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/000-philosophy.md
- 001 Domain model：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/001-domain.md
- 002 Authorization：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/002-authorization.md
- 003 Execution：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/003-execution.md
- 004 Prompts：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/004-prompts.md
- 005 Panel：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/005-panel.md
- 006 Deployment：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/006-deployment.md
- 007 Architecture：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/007-architecture.md
- 008 Cookbook：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/docs/008-cookbook.md

正文用以下名称称呼各篇编号文档：理念文档000、领域文档001、授权文档002、执行文档003、提示词文档004、面板文档005、部署文档006、架构文档007、扩展手册008。第9章9.7节介绍的管理API也出自部署文档006。

### C.2.2 SETUP.md：交给编码Agent的安装引导

`SETUP.md`不是写给人逐行照做的手册，而是写给编码Agent的指令。README的建议是对你的编码Agent说：`Read SETUP.md in this repository and set up dsh-superagent with me.`（读取这个仓库里的SETUP.md，和我一起安装dsh-superagent。）编码Agent按照SETUP.md分5个阶段完成安装，各阶段的内容如表C-4所示。

表C-4 SETUP.md的5个阶段

| 阶段 | 内容 |
|----|----|
| 1\. Probe（探测） | 在仓库目录中运行一次探测命令，检查前置工具、运维者自己的GitHub登录名和已有的profile |
| 2\. Questions（提问） | 一次问一个问题，按请求的来源、可以发起请求的人、Ticket的执行方式的顺序提问，每题附推荐答案 |
| 3\. Plan（计划） | 用一条不超过300词的消息给出完整计划，请你确认一次 |
| 4\. Execute（执行） | 先把只能由运维者完成的事项集中在一条消息里交给你，再安装、编写机器配置、启动服务，并通过管理API保存设置 |
| 5\. Verify and hand over（验证与交接） | 确认`scripts/dsh-superagent status`以退出码0返回且没有配置问题；创建每小时自检，或把自检提示词交给你自行排程；最后用一条消息说明面板地址、试运行方式和运维者的纪律（见13.6.2节） |

`SETUP.md`的几条约束值得留意：每条消息都控制在300词以内（除非你要求更详细）；不在聊天消息里索要任何密钥，需要人工操作的步骤会整理成一条消息，并附上可直接在本地终端运行的命令；有合理默认值的项（profile名`superagent`、端口`3082`、分支前缀`agent/`、接单模式`observe`等）只写进计划，不单独提问。手动部署的完整步骤见第5章。

### C.2.3 实操中直接使用的仓库文件

表C-5列出了正文实操中直接打开或运行的仓库文件，便于你在检出目录里定位。

表C-5 实操中直接打开或运行的仓库文件

| 文件或目录 | 用途 | 本书对应章节 |
|----|----|----|
| `SETUP.md` | 编码Agent的安装引导 | 第5章 |
| `scripts/dsh-superagent` | 服务脚本：`start`、`stop`、`restart`、`status` | 第5、12、13章 |
| `examples/profile.cordis.patch.yml` | profile配置示例，含机器配置与面板端口 | 第5章 |
| `cordis.patch.yml` | bundle自带的插件配置，定义两个preset | 第8、11章 |
| `prompts/` | 内置提示词，含`team/` 下团队3段的默认值 | 第10章 |
| `skills/` | 内置skill：`dsh-superagent-github`、`dsh-superagent-feishu` | 第10章 |
| `src/`、`tests/` | 源码与测试；`pnpm check`依次运行类型检查、测试和构建 | 第11章 |

## C.3 DeepSeek Harness

原型以bundle的形式运行在DSH之上。本节只列出与原型直接相关、能在原型仓库中核实的DSH信息，如表C-6所示。

表C-6 与原型相关的DSH信息

| 项目 | 内容 | 出处 |
|----|----|----|
| 官方介绍页 | https://www.deepseek.com/en/harness/ | 原型README中的链接 |
| npm包 | `@deepseek-ai/dsh` | 原型的部署文档 |
| 安装时指定的版本 | `@deepseek-ai/dsh@0.2.1-rc.3`（部署文档说明这是公开发布的版本） | 原型的部署文档 |
| 兼容范围 | `package.json`的`engines.dsh`为 `^0.2.1-alpha.2`；Node版本范围见表后说明 | 原型的`package.json` |
| 其他前置工具 | pnpm、git 2.32+、tmux、Python 3.8+、GitHub CLI 2.48+ | `SETUP.md`的Probe一节 |
| 默认目录 | `~/.dsh`，可用环境变量`DSH_HOME`改到别处 | 原型的部署文档 |

同一个`package.json`里，`engines.node`声明的Node版本范围是 `^22.19.0 || >=24.0.0`。`engines.dsh`的 `^0.2.1-alpha.2`按npm的semver规则理解：版本须 ≥0.2.1-alpha.2且 \<0.3.0；只接受0.2.1的预发布（如0.2.1-rc.3），0.3.x不在范围内。

安装DSH的命令照录部署文档原文，用的是npm而不是pnpm：

<!-- >>> book C.3#1 (P5487) -->
```bash
npm install -g @deepseek-ai/dsh@0.2.1-rc.3
```
<!-- <<< book -->

部署文档写明，指定的版本之外，其他版本必须满足`engines.dsh`的范围；日志提示插件与正在运行的dsh不兼容时，就应安装一个在该范围内的DSH版本（见第12章）。

> **注意**：指定的版本号和兼容范围是两个不同的概念。`0.2.1-rc.3`是安装文档给出的具体版本；`^0.2.1-alpha.2`是包声明能接受的范围。升级DSH前，先对照你检出的那一版`package.json`。

### 第三方DSH教程

DSH本身的用法（如Web界面、模型配置、运行模式等）不在原型仓库的范围内。初次接触DSH的读者可以参考下面这篇第三方教程，但要注意它并非官方文档。

**标题**：How to Use DeepSeek Harness: Install, Set Up, and Run Your First Agent

**地址**：https://docs.kanaries.net/topics/AICoding/deepseek-harness-how-to-use

**性质**：Kanaries的第三方英文教程，页面标注日期为2026年8月26日，自述依据DSH官方README和开发者文档写成，介绍安装、连接模型、4种运行模式和插件生态。它不是DeepSeek的官方文档，其中的命令、默认端口和界面路径以你安装的DSH版本为准。另外，该教程提到的DSH Web默认端口与原型面板使用的`3082`端口无关：原型使用独立的`superagent` profile，面板端口在该profile的配置里设定（见第5章）。

## C.4 延伸阅读

下面5篇第三方文章可以帮助你从不同角度理解原文。它们都不是一手材料：凡是涉及原型行为的说法，都以原型仓库为准；涉及原文数字的说法，以原文正文和图表为准。后面各节逐篇介绍，5篇文章的总览如表C-7所示。

表C-7 延伸阅读文章总览

| 文章                     | 语言 | 发布时间       | 性质                         |
|--------------------------|------|----------------|------------------------------|
| 智东西全文转述（网易号） | 中文 | 2026年11月1日  | 全文转述                     |
| IT之家稿（凤凰网转载）   | 中文 | 2026年10月31日 | 媒体转载                     |
| kingy.ai深度解读         | 英文 | 2026年11月1日  | 深度解读，作者自述未安装原型 |
| 掘金评论                 | 中文 | 2026年11月1日  | 软件工程视角评论             |
| dev.to安全视角文章       | 英文 | 2026年11月1日  | 安全分析，作者自述未运行原型 |

发布时间取自各页面标注的发布日期。

### C.4.1 智东西：全文转述

**标题**：DeepSeek又开源了！公布Super agent架构

**地址**：https://www.163.com/dy/article/LAK152S2051180F7.html

**性质**：智东西的中文全文转述，网易号转载。覆盖原文的全部章节和实验数据，适合用来快速了解原文全貌。

**阅读时注意**：转述省略了一些原文细节，例如“一个人通常只能同时跟进3～5个活跃Session”的经验、第7节的两段英文提示词和实验的1/4时间缩放。其中把直通的效果概括成“省三成Token”是不准确的：原文是移除直通功能后，Router需要做的决定增加约30%，全部Session的读缓存Token增加约37%（见3.5.6节）。

### C.4.2 凤凰网转载的IT之家稿

**标题**：DeepSeek提出Super-agent架构设计：Router与Worker双层架构

**地址**：https://tech.ifeng.com/c/8xg9tbvWnnf

**性质**：IT之家的报道稿，凤凰网转载，发布于原文首发当晚（页面时间10月31日21:37）。按原文结构概述了双层架构、Inline与Spill、链式召回等机制，保留了实验图的设置说明。

### C.4.3 kingy.ai：英文深度解读

**标题**：DeepSeek’s Super-agent Design Explained: Architecture, Experiments and Open Problems

**作者**：Curtis Pyke

**地址**：https://kingy.ai/blog/deepseek-super-agent-design-explained/

**性质**：英文深度解读，作者自述未安装或测试原型（原话为“We did not install or test it”）。它把图3-6的消融实验表整表转录成文字，并逐项讨论设计的边界，例如四个特征是设计目标而非已证明的保证、订阅不是锁。适合想从批判角度阅读原文的读者。

**阅读时注意**：作者称其解读依据的是机器翻译的译文（原话为“This explanation is based on the full English machine translation supplied to us”）。其中数据经过四舍五入（如把605万写作6.1 million），引用时可核对原文图表。

### C.4.4 掘金：软件工程视角的评论

**标题**：DeepSeek Super-agent：一场软件工程的胜利

**作者**：青红皂白

**地址**：https://juejin.cn/post/7702475357689806857

**性质**：中文评论文章，把原文的机制对应到经典软件工程思想：Router与Worker对应关注点分离，Trigger对应事件驱动架构，把Session管理和上下文同步对用户隐藏对应抽象与封装，异步启停对应异步处理与消息队列，计算与状态分离对应持久化执行，Watchdog对应可靠性工程。作者也提醒，依赖模型的监督同样可能出错，不能取代确定性的工程约束。这篇文章属于个人观点，没有提供原文之外的事实。

### C.4.5 dev.to：安全视角

**标题**：DeepSeek’s Super-agent Defaults to Observe Mode, but Its Workers Get Full Access as You

**作者**：Gabriel Anhaia

**地址**：https://dev.to/gabrielanhaia/deepseeks-super-agent-defaults-to-observe-mode-but-its-workers-get-full-access-as-you-427

**性质**：英文安全分析，作者自述没有亲自运行过原型（原话为“I haven’t run Super-agent myself”）。核心观点是：原型的接单模式默认是`observe`，但执行器一旦开工，就以运行服务的那个系统用户的身份工作。文中给出的具体加固命令（用`useradd`建专用用户、用`chmod 700 ~` 收紧家目录、用`sqlite3`的 `.backup`做在线备份）属于社区建议，是作者参照通用的Linux用户管理和SQLite使用惯例推导出来的。原型的部署文档只建议用一个只装有Agent凭据的专用OS账号做隔离，没有给出这些具体步骤。第13章讲安全运维时引用了其中的思路。

## C.5 本书配套仓库

本书各章实操用到的脚本、配置模板和示例代码，以及附录A～C的Markdown版，都整理在配套仓库awesome-superagent中。仓库的基本情况如下。

**地址**：https://github.com/redreamality/awesome-superagent

**目录**：ch01～ch13按章存放各章的实操，每个实操框对应一个子目录，目录名以小节号开头，例如ch05/5.3-gh-agent对应5.3节的实操；ch11/webhook-source是第11章webhook Source的完整代码和测试；solutions是动手练习7-2、9-3、11-1的参考答案；appendix是附录A～C的Markdown版；diagrams是书中流程图的Mermaid源文件。

**与本书的对应**：书中印出的代码段在仓库里原样保留，并用注释标出所在的小节；仓库补充的内容（如补全的测试、带检查的脚本）在各目录的说明里单独列出。仓库根目录的upstream.lock记录了本书核对的原型提交（见表C-2），运行scripts/fetch-prototype.sh可以克隆原型并切换到这个版本。

**许可**：代码采用MIT许可；附录、术语表和图的源文件采用CC BY-NC-SA 4.0许可；改编自原型的部分保留原型的MIT版权声明。

**平台**：与1.6.1节的说明一致，仓库里的命令适用于Linux、macOS或WSL。会改动部署的脚本默认只显示将要执行的操作，加上--apply参数才会执行。书中代码的勘误会同步记录在仓库的ERRATA.md里。
