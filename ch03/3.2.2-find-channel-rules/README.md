# 3.2.2 实操：在面板里找到信道交互规范

**目标**：亲眼确认 100 词上限和披露行在组装后的提示词里处在什么位置。

**前提**：已按第 5 章部署好原型并能打开面板；提示词未经修改（修改后面板显示差异视图，未改动的行会被折叠）。没有部署的读者可以先跳过。

这一节全部在面板上操作，没有要运行的命令。要搜索的两句话放在 [`search-terms.txt`](search-terms.txt)，方便复制。

## 步骤

（1）在 DSH Web 的侧边栏打开 Super-agent，进入设置（Settings）。

（2）展开提示词（Prompts）分组，选择完整提示词（Full prompt），查看组装后的全文。

（3）预览目标保持默认的“主Session”，用浏览器的页内查找（Ctrl+F）搜索：

```text
100 words is a hard ceiling
This is by an automated agent, not a human
```

**验证**：两句话都能找到。前者所在段的标题是“回复与确认”（Replies and acknowledgements），标签为“内置”（Built in），段文字以 `## replies` 开头；后者所在段的标题是“沟通方式（Communication）”，标签为“团队约定（Team agreement）”，段文字以 `## Communication` 开头。

## 本章其他代码

| 书中位置 | 内容 | 仓库里 |
|---|---|---|
| 3.1.3 节 | `cordis.patch.yml` 中把前台命令转为后台作业的摘录 | 上游摘录，见 [`reference/upstream-refs.md`](../../reference/upstream-refs.md) |
| 3.2.2 节 | Communication 段默认文本中与信道相关的 3 句 | 同上 |
| 动手练习第 3 题 | 运行 `status` 并记录退出码 | [`../exercise-status.sh`](../exercise-status.sh) |
