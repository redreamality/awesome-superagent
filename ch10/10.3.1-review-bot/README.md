# 10.3.1 实操：点名团队的评审bot

**目标**：让 Agent 把普通账号 `acme-review` 当作自动评审者处理（示例账号）。

**前提**：面板能正常打开，提示词页可以编辑。

| 文件 | 作用 |
|---|---|
| [`communication-line.txt`](communication-line.txt) | 第（2）步要加的一行 |

默认的 Communication 段里有这样两句（10.3.1 节）：

<!-- >>> book 10.3.1#1 (P2673) -->
```text
Begin every message posted on GitHub, including comments, review replies and PR descriptions, with this line: This is by an automated agent, not a human.
IM messages do not carry it: the bot account already identifies itself.
```
<!-- <<< book -->

## 步骤

（1）单击“设置→提示词→编辑”，选中“沟通方式”。

（2）在评审相关段落的末尾另起一行，加入这句示例（评审 bot：GitHub 账号 acme-review 是自动评审者）：

```text
Review bots: the GitHub account acme-review is an automated reviewer.
```

（3）切换到“完整提示词”，选“与已保存比较”（Against saved），确认只多了这一行。

（4）保存。

**验证**：提示词页的“历史”出现新版本，它的修改段包含“沟通方式”。

之后可以观察到：`acme-review` 的评审按自动评审者的轮数上限处理，提交上也不再为它加 Co-authored-by 署名。
