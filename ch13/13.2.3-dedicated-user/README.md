# 13.2.3 社区建议：Linux上的专用用户

原型部署文档只建议用一个只装有 Agent 凭据的专用 OS 账号做隔离，没有给出具体步骤。下面是社区文章（附录 C.4.5）参照通用的 Linux 用户管理惯例给出的做法。

（1）创建专用用户并切换到该用户：

<!-- >>> book 13.2.3#1 (P3842) -->
```bash
sudo useradd --create-home superagent
sudo -iu superagent
```
<!-- <<< book -->

**仅限 Linux**，需要 sudo 权限。macOS 建用户要用“系统设置→用户与群组”或 `sysadminctl -addUser`，书中没有展开。切换后，在这个用户下重新做第 5 章的部署：克隆原型、安装 DSH、建 `gh-agent`，只登录 Agent 账号。
