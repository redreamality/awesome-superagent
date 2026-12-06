# 5.4 实操：安装DSH与bundle，写机器配置

本节有两部分：5.4.1 的 5 条安装命令，和 5.4.2 的实操框“写入 superagent profile 的机器配置”。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`install.sh`](install.sh) | 5 条安装命令，`<this repository>` 已换成原型地址；profile 已存在时拒绝运行 | 全局安装 DSH，新建 `~/.dsh/profiles/superagent`；默认只打印，`--apply` 才执行 |
| [`profile.cordis.patch.yml`](profile.cordis.patch.yml) | 原型的 `examples/profile.cordis.patch.yml`（附录 A.2 全文） | — |
| [`write-profile.sh`](write-profile.sh) | 实操框第（1）～（3）步：复制示例、填入 `stateDir` 绝对路径、核对没有尖括号占位符 | 覆盖 profile 里的 `cordis.patch.yml`；原文件先备份 |

## 5.4.1 5条安装命令

原型部署文档给出的安装块，只在还没有 `superagent` profile 的设备上运行一次：

<!-- >>> book 5.4.1#1 (P1161) -->
```bash
npm install -g @deepseek-ai/dsh@0.2.1-rc.3
git clone <this repository> dsh-superagent && cd dsh-superagent
pnpm install && pnpm build
dsh superagent --from-default-profile web --dump-config > /dev/null
dsh plugin --profile superagent add "link:$PWD"
```
<!-- <<< book -->

`<this repository>` 换成原型仓库地址（附录 C 表 C-2）。如果第 1 章已经克隆过，跳过 `git clone`，在那个目录里运行其余命令。用脚本：

```bash
cd ~/src/dsh-superagent                       # 第 1 章克隆的检出目录
/path/to/awesome-superagent/ch05/5.4-install/install.sh            # 只打印将要执行的命令
/path/to/awesome-superagent/ch05/5.4-install/install.sh --apply    # 真正执行
```

> **注意**：第 4 条命令在 profile 已存在时会替换整个 profile，并删掉其中的 `cordis.patch.yml`，机器配置随之丢失。升级时不要运行它。`install.sh` 发现 profile 已存在会直接退出。

## 5.4.2 实操：写入superagent profile的机器配置

**目标**：为 `superagent` profile 配置合法的状态目录，并在 3082 端口提供面板。

**前提**：已经运行完 5 条安装命令，当前目录是原型仓库的检出目录。

原型仓库的示例 `examples/profile.cordis.patch.yml`（省略开头两行注释）：

<!-- >>> book 5.4.2#1 (P1172) -->
```yaml
- id: webserver
  config:
    host: 127.0.0.1
    port: 3082
- id: dsh-superagent
  config:
    stateDir: <absolute path, for example /home/me/.dsh/state/superagent>
# Feishu is optional: uncomment to enable its Source, then set the bot's lark-cli on the Feishu Source.
# - id: dsh-superagent-feishu
#   disabled: false
```
<!-- <<< book -->

（1）用示例文件替换 profile 里的 `cordis.patch.yml`：

```bash
cp examples/profile.cordis.patch.yml ~/.dsh/profiles/superagent/cordis.patch.yml
```

（2）打开这个文件，把 `stateDir` 的占位文本换成绝对路径，例如 `/home/me/.dsh/state/superagent`（`me` 换成你的用户名）。

（3）确认文件里没有尖括号占位符。

三步合在一起：

```bash
ch05/5.4-install/write-profile.sh "$HOME/.dsh/state/superagent"
```

**验证**：

```bash
grep -n stateDir ~/.dsh/profiles/superagent/cordis.patch.yml
```

输出的是一个以 `/` 开头的路径；写成 `~/...` 也不行。
