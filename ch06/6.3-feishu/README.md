# 6.3 实操：接入飞书机器人

包括 6.3.2 节的 bot 配置与 `lark-bot` 包装、6.3.3 节的实操框“在面板上接好飞书 Source”，以及 6.4 节用管理 API 保存 `source:feishu` 块的写法。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`setup-lark-bot.sh`](setup-lark-bot.sh) | 6.3.2 节的命令原样：独立的 lark-cli 配置目录、只能以 bot 身份运行、创建 `lark-bot` | 写 `~/.lark-cli-dsh-superagent`、`~/.local/bin/lark-bot`；会从标准输入读 App Secret |
| [`lark-bot`](lark-bot) | 包装脚本本身 | — |
| [`enable-feishu.sh`](enable-feishu.sh) | 6.3.3 节：把 profile 示例末尾两行由注释改为有效配置 | 改 `~/.dsh/profiles/superagent/cordis.patch.yml`，原文件备份为 `.bak` |
| [`source-feishu.json`](source-feishu.json) | 6.4 节 `source:feishu` 块的结构（书中示例，`oc_…` 等是占位） | — |
| [`save-feishu-source.sh`](save-feishu-source.sh) | 用管理 API 保存 `source:feishu` 块，自动带上当前 revision | 默认只打印，`--apply` 才保存 |

**平台限制**：`lark-bot` 是 `#!/bin/sh` 脚本，原型服务也依赖 tmux，Windows 原生跑不起来，请在 Linux、macOS 或 WSL 里操作。

## 6.3.2 独立的bot配置与lark-bot包装

`<cli_…>` 换成你的应用的 App ID；App Secret 从标准输入读，不出现在命令行和 shell 历史里：

<!-- >>> book 6.3.2#1 (P1483) -->
```bash
LARKSUITE_CLI_CONFIG_DIR="$HOME/.lark-cli-dsh-superagent" lark-cli config init --app-id <cli_…> --app-secret-stdin
LARKSUITE_CLI_CONFIG_DIR="$HOME/.lark-cli-dsh-superagent" lark-cli config strict-mode bot --global
cat > ~/.local/bin/lark-bot <<'EOF'
#!/bin/sh
export LARKSUITE_CLI_CONFIG_DIR="$HOME/.lark-cli-dsh-superagent"
exec lark-cli "$@"
EOF
chmod +x ~/.local/bin/lark-bot
```
<!-- <<< book -->

脚本版（App ID 作为参数）：`ch06/6.3-feishu/setup-lark-bot.sh cli_xxxxxxxx`。

## 6.3.3 在profile和面板里启用

飞书 Source 默认不加载。打开 `~/.dsh/profiles/superagent/cordis.patch.yml`，把示例配置末尾的两行由注释改为有效配置：

<!-- >>> book 6.3.3#1 (P1492) -->
```yaml
- id: dsh-superagent-feishu
  disabled: false
```
<!-- <<< book -->

（`ch06/6.3-feishu/enable-feishu.sh` 做的就是这件事。）服务还没启动时，直接运行 `scripts/dsh-superagent start`；已经在运行时，让 DSH 按新的 profile 重新加载插件：

<!-- >>> book 6.3.3#2 (P1494) -->
```bash
scripts/dsh-superagent restart
```
<!-- <<< book -->

### 实操：在面板上接好飞书Source

**目标**：让飞书 Source 进入“运行中”，并能在一个群里收到 @ 机器人的消息。

**前提**：已完成自建应用创建、bot 配置与 `lark-bot` 包装，改好了 profile；机器人已被加进至少一个测试群。

（1）打开面板，进入“设置→来源”，找到飞书卡片，打开它的开关。

（2）在“机器人的lark-cli（Bot lark-cli）”一栏填写 `lark-bot` 的绝对路径，例如 `/home/me/.local/bin/lark-bot`，保存。保存时宿主会读取应用和机器人信息，然后重启 dsh-superagent。

（3）重启完成后，卡片上应显示“当前机器人”及机器人的名字，如图 6-4 所示。

## 6.4 用管理API保存source:feishu

按原型部署文档列出的字段，`source:feishu` 块的结构如下：

<!-- >>> book 6.4#1 (P1532) -->
```json
{"enabled": true, "config": {"cli": "/home/me/.local/bin/lark-bot", "chats": [{"chatId": "oc_…", "name": "…", "listen": "mentions"}], "directMessages": true, "otherChats": "none"}}
```
<!-- <<< book -->

`PUT settings/source:feishu` 的请求体要包成 `{"value": <上面的块>, "revision": <当前 revision>}`。[`save-feishu-source.sh`](save-feishu-source.sh) 读出当前 revision 再保存；先把 [`source-feishu.json`](source-feishu.json) 复制一份，填进真实的群 ID 和机器人路径：

```bash
cp ch06/6.3-feishu/source-feishu.json my-feishu.json   # 编辑 my-feishu.json
ch06/6.3-feishu/save-feishu-source.sh my-feishu.json           # 只打印
ch06/6.3-feishu/save-feishu-source.sh my-feishu.json --apply   # 保存
```
