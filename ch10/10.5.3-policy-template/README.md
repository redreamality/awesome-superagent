# 10.5.3 实操：给policy模板加一句团队约定

**目标**：在主 Session 的 Policy 段末尾加一句约定，并验证占位符校验。

| 文件 | 作用 |
|---|---|
| [`policy-line.txt`](policy-line.txt) | 第（3）步要加的一句 |

`runtime/policy` 的默认模板（10.5.1 节，摘自原型源码 `src/app/prompts.ts`；`{version}`、`{mode}`、`{rules}` 是占位符）：

<!-- >>> book 10.5.1#1 (P2846) -->
```text
## Policy
Policy version {version}; accept mode {mode}. The accept mode and the rules decide proactive candidates only: an explicit request is routed as dispatch says, in any mode and whatever the rules. The enabled rules, by name and id:
{rules}
```
<!-- <<< book -->

## 步骤

（1）单击“设置→提示词→编辑”，在“内置段落”里选择“策略与启用的规则”。面板会提示“这是模板：保留占位符……，由系统填入内容。”

（2）先故意删掉 `{rules}` 再保存，确认面板拒绝保存并提示缺少的占位符。

（3）恢复 `{rules}`，在模板末尾另起一行，加一句约定（如果没有规则明确匹配某个主动候选，就忽略该候选）：

```text
When no rule clearly matches a proactive candidate, ignore it.
```

（4）切换到“完整提示词”，预览目标选主 Session，比较对象选“与已保存比较”，其他段都折叠为“与已保存相同”；Policy 段是生成段，不做逐行比较，显示的是填好后的全文。确认新句子出现在规则列表之后。

（5）保存。

**验证**：该部件在编辑页标为“已改”（Changed）。要撤销修改，选“恢复此段默认内容”：恢复后该部件的覆盖文本与默认文本相同，保存时这条覆盖会被自动删除，部件重新使用内置的默认文本。

> 提示：能用团队段解决的，就不要覆盖内置部件。被覆盖的部件不再自动跟随新的默认文本，每次升级都可能需要人工合并（见 [`../10.6.3-upgrade-defaults`](../10.6.3-upgrade-defaults/)）。
