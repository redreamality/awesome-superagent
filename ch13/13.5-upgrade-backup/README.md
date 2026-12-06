# 13.5 升级、备份与回滚

| 文件 | 作用 | 会改动什么 |
|---|---|---|
| [`backup.sh`](backup.sh) | 13.5.5 节：用 SQLite 的 `.backup` 做一份一致的在线备份 | 只写备份文件 |
| [`upgrade.sh`](upgrade.sh) | 13.5.1 节的 4 个步骤：先备份，再记下当前提交、拉取、安装、构建、重启、看状态 | **升级并重启服务**；默认只打印，`--apply` 才执行 |
| [`rollback.sh`](rollback.sh) | 13.5.2 节的回滚骨架 | **停止服务、覆盖数据库**；默认只打印，`--apply` 才执行 |

## 13.5.1 升级的4个步骤

（1）等到没有执行器正处于一轮工作的中途。（2）备份 `<stateDir>/orchestrator.sqlite`。（3）（4）记下当前提交后升级、重启并检查状态：

<!-- >>> book 13.5.1#1 (P3955) -->
```bash
git rev-parse HEAD
git pull && pnpm install && pnpm build
scripts/dsh-superagent restart
scripts/dsh-superagent status
```
<!-- <<< book -->

```bash
ch13/13.5-upgrade-backup/upgrade.sh --state-dir /home/me/.dsh/state/superagent --backup ~/backups/superagent-$(date +%F).sqlite          # 只打印
ch13/13.5-upgrade-backup/upgrade.sh --state-dir /home/me/.dsh/state/superagent --backup ~/backups/superagent-$(date +%F).sqlite --apply  # 执行
```

升级后到面板的提示词页检查标有“默认内容已更新”的部件（第 10 章 [`10.6.3-upgrade-defaults`](../../ch10/10.6.3-upgrade-defaults/)）。经新版本迁移的数据库无法被旧版本打开，回滚只能依靠升级前的备份。

## 13.5.2 回滚只能依靠备份

原型文档没有写回滚步骤。下面的骨架来自 Git 与 SQLite 的通用做法，`<old commit>` 是升级前执行 `git rev-parse HEAD` 得到的提交（`upgrade.sh` 会打印并记在备份文件旁的 `.commit` 文件里）：

<!-- >>> book 13.5.2#1 (P3964) -->
```bash
scripts/dsh-superagent stop
git checkout <old commit> && pnpm install && pnpm build
cp <backup file> <stateDir>/orchestrator.sqlite
rm -f <stateDir>/orchestrator.sqlite-wal <stateDir>/orchestrator.sqlite-shm
scripts/dsh-superagent start
scripts/dsh-superagent status
```
<!-- <<< book -->

## 13.5.5 社区建议：在线备份用.backup

服务运行时，最近的写入可能还留在同目录的 `orchestrator.sqlite-wal` 文件里，只复制主文件会漏掉它们。`.backup` 由 SQLite 自己生成一份一致的副本：

<!-- >>> book 13.5.5#1 (P3979) -->
```bash
umask 077
sqlite3 "<stateDir>/orchestrator.sqlite" ".backup '<backup file>'"
ls -l "<backup file>"
```
<!-- <<< book -->

```bash
ch13/13.5-upgrade-backup/backup.sh /home/me/.dsh/state/superagent ~/backups/superagent-$(date +%F).sqlite
```
