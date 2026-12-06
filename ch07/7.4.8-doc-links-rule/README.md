# 7.4.8 实操：为文档仓库写一条规则（示例）

**目标**：新增一条只接“修复已有文档中失效链接”的主动规则，并确认它进入了 Policy。

**前提**：dsh-superagent 已运行，接单模式为默认的 `observe`。

| 文件 | 作用 |
|---|---|
| [`instruction.txt`](instruction.txt) | 第（3）步要填的“接单条件”原文 |
| [`../policy/fragments/doc-links.json`](../policy/fragments/doc-links.json) | 同一条规则的 JSON 形式；用 [`../policy/merge-policy.sh`](../policy/merge-policy.sh) 可以不经面板保存 |

## 步骤

（1）打开面板，单击“设置→评估→添加规则”。

（2）“规则名称”（Rule name）填写 `Broken doc links`。

（3）“接单条件”（Acceptance condition）用英文填写下面这段（这是本书的示例，不是原型自带规则）：

```text
Explicit requests to fix broken links in existing docs. Do not add pages, change product promises or rewrite surrounding text.
```

（4）确认规则开关已打开（新建规则默认启用），保存。

不用面板时：

```bash
ch07/policy/merge-policy.sh ch07/policy/fragments/doc-links.json --apply
```

**验证**：页面顶部的“策略版本”（Policy version）变成新值；页面底部的保存历史里出现“新增规则：Broken doc links”和“生成策略版本 …”。此后的研判若匹配这条规则，评估页的 Decision 会把它列在匹配的规则里。
