# 13.6.1 用真实数据演练改动

在一套与生产完全分开的 profile 里，用生产数据的备份演练改动。

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`rehearsal.sh`](rehearsal.sh) | 建演练用的 `DSH_HOME` 和 profile、装 bundle、放入备份、删掉 `master-id` | 只写演练目录；拒绝对生产的 `stateDir` 操作 |

在临时 `DSH_HOME` 下，仿照 5.4.1 节 5 条安装命令中的第 4、5 条，新建一个不同名字的 profile，并安装 bundle：

<!-- >>> book 13.6.1#1 (P4011) -->
```bash
DSH_HOME=<rehearsal home> dsh <rehearsal profile> --from-default-profile web --dump-config > /dev/null
DSH_HOME=<rehearsal home> dsh plugin --profile <rehearsal profile> add "link:<rehearsal checkout>"
ls <rehearsal home>/profiles/<rehearsal profile>
```
<!-- <<< book -->

演练库里的 `master-id` 要删掉，否则演练实例会把自己当成生产实例的主 Session。原型没有提供这个操作，只能直接改数据库。键值表的结构是 `kv (key TEXT PRIMARY KEY, value TEXT NOT NULL)`，键名是 `master-id`：

<!-- >>> book 13.6.1#2 (P4017) -->
```bash
sqlite3 "<rehearsal stateDir>/orchestrator.sqlite" "DELETE FROM kv WHERE key = 'master-id'"
sqlite3 "<rehearsal stateDir>/orchestrator.sqlite" "SELECT count(*) FROM kv WHERE key = 'master-id'"
```
<!-- <<< book -->

第二条命令应输出 `0`。**这两条只能对演练库运行。**

脚本版：

```bash
ch13/13.6.1-rehearsal/rehearsal.sh \
  --home ~/rehearsal/dsh --profile rehearsal \
  --checkout ~/rehearsal/dsh-superagent \
  --state-dir ~/rehearsal/state --backup ~/backups/superagent-2026-12-01.sqlite
```

脚本建好 profile 后，按第 5 章 [`write-profile.sh`](../../ch05/5.4-install/write-profile.sh) 的写法给演练 profile 写机器配置（`stateDir` 指向 `--state-dir`，端口换一个不冲突的，例如 3083），再用 `DSH_HOME=<rehearsal home> SUPERAGENT_CHECKOUT=<rehearsal checkout>` 启动。
