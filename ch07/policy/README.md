# 第 7 章 policy 块：完整示例、片段与合并保存

书中 7.3.3、7.4.8、7.6.5 节给出的 policy 写法都只是局部：保存时要合并进完整的 policy 块，否则没写的规则和其他 Source 的名单会恢复为默认值。本目录把它们补成能直接保存的形式。

| 文件 | 内容 |
|---|---|
| [`full-policy.json`](full-policy.json) | 一份完整、能通过原型 schema 校验的 policy 块：默认的 copy、visual 两条规则，加上本章示例的 doc-links 规则、bot 名单和准入设置 |
| [`fragments/admission.json`](fragments/admission.json) | 7.3.3 节：评论和 CI 设为推断候选 |
| [`fragments/doc-links.json`](fragments/doc-links.json) | 7.4.8 节：新增 doc-links 规则 |
| [`fragments/bots.json`](fragments/bots.json) | 7.6.5 节：把 `dependabot[bot]` 加进 bot 名单 |
| [`merge-policy.sh`](merge-policy.sh) | 读出当前 policy 块，合并一个片段，带 revision 写回；默认只打印，`--apply` 才保存 |

`<operator-login>` 是占位，换成你自己的 GitHub login。CI 用原型自己的 `SettingsSchema` 校验 `full-policy.json` 和三个片段合并后的结果（[`scripts/validate-config.mjs`](../../scripts/validate-config.mjs)）。

## 书中的写法

原型部署文档给出的 policy 块示例（7.3.3 节；`[…]` 是书中的省略，不是合法 JSON，完整写法见 `full-policy.json`）：

<!-- >>> book 7.3.3#1 (P1754) -->
```json
{"rules": […], "sources": {"github": {"allowed": [{"id": "<login>"}], "bots": [{"id": "dependabot[bot]"}]}, "feishu": {"allowed": [{"id": "ou_…", "name": "…"}], "syncChat": "oc_…", "admission": {"oc_…": {"unlistedAddressed": "explicit"}}}}}
```
<!-- <<< book -->

评论在名单内不 @ Agent 时为推断候选（默认值），默认分支的 CI 结果也设为推断候选（7.3.3 节）：

<!-- >>> book 7.3.3#2 (P1757) -->
```json
{
  "sources": {
    "github": {
      "allowed": [{"id": "<operator-login>"}],
      "admission": {
        "comments": {"listedUnaddressed": "inferred"},
        "ci": {"unlistedUnaddressed": "inferred"}
      }
    }
  }
}
```
<!-- <<< book -->

7.4.8 节的实操：为文档仓库写一条规则（rules 数组里的一项）：

<!-- >>> book 7.4.8#1 (P1829) -->
```json
{"id": "doc-links", "name": "Broken doc links", "enabled": true, "instruction": "Explicit requests to fix broken links in existing docs. Do not add pages, change product promises or rewrite surrounding text."}
```
<!-- <<< book -->

7.6.5 节：把 bot 账号加进 bot 名单：

<!-- >>> book 7.6.5#1 (P1913) -->
```json
{"sources": {"github": {"allowed": [{"id": "<operator-login>"}], "bots": [{"id": "dependabot[bot]"}]}}}
```
<!-- <<< book -->

## 合并与保存

```bash
ch07/policy/merge-policy.sh ch07/policy/fragments/doc-links.json            # 打印合并后的块和请求
ch07/policy/merge-policy.sh ch07/policy/fragments/doc-links.json --apply    # 保存
```

合并规则：`rules` 按 `id` 合并（同 id 替换，新 id 追加到末尾），其余键做深合并；数组（如 `allowed`、`bots`）整体替换，所以片段里的名单要写全。保存返回 409 说明有人在你读出之后保存过，重新运行即可。
