# 9.3 实操：追踪Issue #12上的一条请求

**目标**：说清一条请求是否已到达、是否已被接单，以及当前在等谁处理。

**前提**：dsh-superagent 正在运行，GitHub Source 已打开。

这一节全部在面板上操作，没有要运行的命令。面板背后的管理 API 见附录 A.5；用它读运行状态的小脚本是动手练习 9-3 的参考答案 [`solutions/ch09-status-line/`](../../solutions/ch09-status-line/)。

## 步骤

（1）在页头的搜索框中输入 `#12`，或粘贴那条评论的 GitHub URL。搜索结果会分别列出匹配到的工单、线程和触发的数量。

（2）打开匹配的 Thread，进入触发页的 Thread 详情。按从新到旧的顺序查看该 Thread 的 Trigger，确认那条评论在不在列表里，并看它旁边的标记是一个 Decision、“已送达工单”（Delivered to Ticket），还是“已过滤”及其原因。

（3）在 Thread 详情中展开“这个线程的决定”（Decisions in this Thread），可以看到每条 Decision 的取值（`accept`、`stop`、`ignore`、`unavailable`）、理由和命中的规则；用评估页的筛选条件也能定位到同一条 Decision。

（4）如果 Decision 是接单或续做，单击这条 Decision 或 Trigger 旁的“查看工单”（Open Ticket），进入执行页的 Ticket 详情，查看阶段标签。

（5）在 Ticket 详情中查看授权详情和“未送达的输入”，展开“已送达的输入 · N”查看送达记录；派工超过一次时，“派工 · N”（Assignment · N）会列出每一次派工。

**验证**：能用一句话说明该请求停在哪个节点，例如“已忽略：发送者不在这个来源的名单里”“已过滤：群不在监听的群里”，或“已接单，Ticket 处于待验收”。
