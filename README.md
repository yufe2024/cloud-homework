# 作业 11

姓名 / 学号：姜书锦 24281163；班级：计科2402。

## 实际完成范围

豆包已真实交互一轮，会话及原文节选在 evidence/doubao-record.txt。src 是审查修订版。项目已推送到 https://github.com/yufe2024/cloud-homework ，commit 2f7f788。真实运行 https://github.com/yufe2024/cloud-homework/actions/runs/48790335866 已完成修复重跑，test、publish、deploy 全部成功。远程容器 healthy，首页及 /health 均为 HTTP 200。

已配置 DOCKERHUB_USERNAME=yufe2026，已创建 lab 并加密配置 SSH_HOST、SSH_USER、SSH_PORT。DOCKERHUB_TOKEN、SSH_PASSWORD、SSH_KNOWN_HOSTS 均已配置。密码登录时不需要 SSH_PRIVATE_KEY。获取的 ED25519 主机指纹是 SHA256:lxChJxxZ+V4L20TXQa7/c3JONucqsvxmY0u/T1m686k，已按用户授权首次连接的主机公钥进行严格校验，并登录服务器读取主机指纹确认一致。

## GitHub 配置

将 src 的内容放到仓库根目录，而不是保留 src 这一层。默认分支设为 main。

在 Settings → Secrets and variables → Actions 的 Variables 页添加 DOCKERHUB_USERNAME，值为 Docker Hub 用户名。用户名属于普通配置，用 Variable 传递，可避免含 Secret 的 job output 被屏蔽。

在 Secrets 页添加 DOCKERHUB_TOKEN：仅对实验镜像仓库有写权限的 Docker Hub token。请自行在服务网页填写，不放入源码或聊天。

在 Settings → Environments 创建 lab，并在其中添加 SSH_HOST、SSH_USER、SSH_PORT（通常22）、SSH_KNOWN_HOSTS。密钥登录填 SSH_PRIVATE_KEY；密码登录填 SSH_PASSWORD，二选一。密码只填写在 GitHub 的 lab Environment Secret 中，不写进聊天、源码或命令行。SSH_KNOWN_HOSTS 填写通过可信渠道核对的服务器SSH主机公钥行，非用户登录公钥；非22端口需使用 [host]:port 格式。不要用关闭主机校验代替配置。

服务器需安装 Docker Engine、curl、bash；部署用户需要执行 Docker 的权限，且只在实验服务器使用。把该部署密钥对应的公钥加入目标用户 authorized_keys。工作流假定 Docker Hub 镜像公开可拉取；私有仓库需要预先在服务器使用只读凭据 docker login。服务器必须可从 GitHub runner 通过 SSH 连接，并能访问 Docker Hub。

部署应用仅绑定服务器127.0.0.1:18080，通过SSH隧道访问或接入既有反向代理，不自动开放公网端口：

```sh
ssh -L 18080:127.0.0.1:18080 USER@HOST
curl http://127.0.0.1:18080/health
```

提交并 push main，Actions 页面应依次显示 test、publish、deploy。记录运行URL、commit SHA、镜像tag和各job结果，成功后截图。PR只执行测试。任一步失败保存原始日志，再提交豆包求助；不要提交任何token或私钥。

## 本地运行

```sh
cd src
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
.venv/bin/python -m pytest -v
docker build -t cloud-hw11:v1 .
PULL_IMAGE=0 bash deploy.sh cloud-hw11:v1
curl http://127.0.0.1:18080/health
docker tag cloud-hw11:v1 cloud-hw11:v2
docker compose -p cloud-hw11-canary -f canary/compose.yml up -d
curl http://127.0.0.1:18081/
```

金丝雀示例按请求做9:1加权轮询，不保证用户粘性。正式发布先检查两个后端健康，再放流量；观察错误率与延迟，将权重逐步从9:1调到5:5再到0:1。回退时移除canary行，运行nginx -t再reload。此示例没有自动分析指标或自动晋级。

deploy.sh采用候选检查后替换单容器，切换阶段有短暂中断；它不是蓝绿零停机实现。候选健康检查不通过时保留旧容器；正式替换后HTTP检查不通过则尝试启动旧镜像并检查健康，脚本仍返回非零。首次部署失败无旧版本可恢复。

清理仅限本实验资源：docker rm -f cloud-hw11-app；docker compose -p cloud-hw11-canary -f canary/compose.yml down。

## 提交包

仅包含report.pdf与src下无注释实验源码和配置。HTML、证据原文、构建日志、报告辅助脚本保留工作目录，不进入提交压缩包。

