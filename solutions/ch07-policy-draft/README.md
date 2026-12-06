# 练习 7-2 参考答案：policy 块草稿

题目：为你的仓库写一份 policy 块草稿：GitHub 允许名单只放你自己，加一条你的团队需要的规则（写明接什么、不接什么），并决定 comments 行的 `listedUnaddressed` 是保持默认还是设为 `ignore`，并说明理由。

一份答案见 [`policy-draft.json`](policy-draft.json)。示例团队维护一个文档站，要的规则是“修正已有文档里过时的命令示例”。

## 要点

1. **允许名单只放自己**：`sources.github.allowed` 只有一项，`<operator-login>` 换成你的 login。其他人的请求都按准入表里“不在名单”的格子处理。
2. **新规则写清接什么、不接什么**：`instruction` 用英文，第一句说接什么（明确的请求、已有文档、过时的命令），第二句起说不接什么（不新增页面、不改产品承诺、不重写周边文字、不改命令以外的内容）。和默认的 `copy`、`visual` 一样，以 `Explicit requests to …` 开头，表示只接明确请求。
3. **保留默认规则**：`rules` 是整组保存的。草稿里不写 `copy`、`visual`，保存后它们就没了；要保留就原样写上（这里保留了 `copy`，去掉了与文档站无关的 `visual`）。
4. **comments 行的 `listedUnaddressed`**：这份答案设为 `ignore`。理由：允许名单上只有你自己，你在评论里讨论时不 @ Agent，多半是在和别人商量，而不是在派活；设为 `ignore` 后，只有你明确 @ Agent 时它才动手，`observe` 阶段评估页的噪声也少。保持默认的 `inferred` 也说得通：Agent 会把你未 @ 它的评论当作推断候选，在 `auto` 模式下可能主动接下符合规则的小改动；适合你希望它“看到就顺手做”的团队。

## 保存前先校验

```bash
# 在原型检出目录里，用原型自己的 schema 校验（与 CI 相同）
node --experimental-transform-types /path/to/awesome-superagent/scripts/validate-config.mjs --prototype . --policy policy-draft.json
# 保存（先只打印，确认后加 --apply）
/path/to/awesome-superagent/ch07/policy/merge-policy.sh --file policy-draft.json
```
