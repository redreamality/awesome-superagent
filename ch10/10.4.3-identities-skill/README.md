# 10.4 实操：编写自定义skill（identities）

包括 10.4.2 节的示例正文、10.4.3 节用管理 API 保存的写法，以及实操框“在面板中添加 identities skill”。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`identities.md`](identities.md) | 10.4.2 节的示例正文（人名、`ou_` 开头的飞书用户 ID、GitHub 登录名都是虚构的），换成真实的再用 | — |
| [`save-skill.sh`](save-skill.sh) | 10.4.3 节的管理 API 保存法：读当前提示词配置，写入 `skills.identities`，带 `baseRevision` 保存 | 写提示词；默认只打印，`--apply` 才保存 |

## 10.4.2 示例正文

<!-- >>> book 10.4.2#1 (P2732) -->
```text
Which GitHub account each Feishu colleague uses. The same colleague may use a different account on each Source. When you mention, assign or request a review from someone you met on another Source, use their account on this one:
- Ada Lin (Feishu ou_example_ada) is @adalin on GitHub
- Ben Wu (Feishu ou_example_ben) is @benwu-dev on GitHub
```
<!-- <<< book -->

## 10.4.3 用管理API保存

下面的命令沿用管理 API 的约定（`127.0.0.1:3082`、必需的 `x-orchestrator-request: 1` 请求头），并假定正文已经存成当前目录下的 `identities.md`：

<!-- >>> book 10.4.3#1 (P2759) -->
```bash
api=http://127.0.0.1:3082/orchestrator/api
curl -s -H 'x-orchestrator-request: 1' $api/prompts > prompts.json
jq --rawfile text identities.md \
  '{config: (.current.config | .skills.identities = $text), baseRevision: .current.revision}' \
  prompts.json > save.json
curl -s -X PUT -H 'x-orchestrator-request: 1' -H 'content-type: application/json' \
  $api/prompts -d @save.json
```
<!-- <<< book -->

脚本版：

```bash
ch10/10.4.3-identities-skill/save-skill.sh my-identities.md            # 只打印
ch10/10.4.3-identities-skill/save-skill.sh my-identities.md --apply    # 保存
```

## 实操：在面板中添加identities skill

**目标**：新增团队 skill `identities`，让两种 Session 都能加载。

**前提**：面板能正常打开；准备好上面的示例正文，并换成真实的人名和账号。

（1）单击“设置→提示词→编辑”，在左列“技能”组下方的输入框里填 `identities`，单击“添加到草稿”。名字不合规时，面板会提示“技能名称须唯一，仅使用小写字母、数字和连字符，以字母开头”。

（2）在正文框粘贴 identities 正文。

（3）保存。

**验证**：“历史”里出现新版本，修改段包含 `dsh-superagent-identities`；主 Session 用 `orchestrator_read` 读 `prompts` 时，结果的 `skills.team` 里列出 `dsh-superagent-identities`。
