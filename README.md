# focus-infra

Focus 所有应用的统一部署基础设施。**任何仓库推 `main` 就自动上线**，流程只有一份，改这里所有仓库一起生效。

## 架构

```
GitHub Actions（托管 runner）
   │  1. 构建镜像（静态站自动 npm build）
   │  2. docker save | ssh | docker load   ← 不走镜像仓库，避免国内拉不到 Docker Hub
   │  3. 渲染 compose → scp 到服务器
   ▼
ECS 47.102.218.59
   /srv/edge/traefik        Traefik：80/443、按域名路由、Let's Encrypt 自动签证书
   /srv/stack/<app>/       每个应用一个 compose + 自动生成的 .prev 回滚点
   /srv/stack/<app>/compose.yml
   │
   └─► docker network `edge` ──► 应用容器（不占宿主端口，无公网暴露）
```

关键取舍：

- **不用镜像仓库**：服务器的 Docker Hub 出口是断的（拉镜像超时），ACR 又要额外维护凭据。现在镜像直接从 runner 用 SSH 送过去，静态站镜像约 25 MB，比走仓库还快。以后要做多机部署再换 ACR。
- **不占宿主端口**：容器只在内网，公网入口只有 Traefik 的 80/443。
- **账账包保持原样**：仍在宿主机 nginx（127.0.0.1:8080 / docker 网关），由 Traefik 的 file provider 路由，不迁移。

## 接入一个新仓库（三步）

### 1. 加 workflow

在仓库里创建 `.github/workflows/deploy.yml`：

```yaml
name: deploy

on:
  push:
    branches: [main]
  workflow_dispatch:

jobs:
  deploy:
    uses: zhaomaota97/focus-infra/.github/workflows/deploy-app.yml@v1
    with:
      app: my-app                 # 容器名/目录名，kebab-case
      domain: my.focus.beer       # 多个域名用逗号分隔
    secrets: inherit
```

其它可选项（都有默认值，一般不用写）：

| 输入 | 默认 | 说明 |
|---|---|---|
| `type` | `static` | `static` 自动跑 `build_command`；`docker` 用仓库自带 Dockerfile |
| `port` | `80` | 容器内监听端口 |
| `build_command` | `npm ci && npm run build` | 静态站构建命令 |
| `dist_dir` | `dist` | 静态产物目录 |
| `node_version` | `22` | 构建用 Node |
| `dockerfile` | `Dockerfile` | `type: docker` 时的路径 |
| `health_path` | `/` | 部署后健康检查路径 |
| `memory_limit` | `256m` | 容器内存上限（这台机只有 3.5 GB，别乱调大） |

### 2. 配 3 个 secret

```powershell
# 在仓库所在目录执行（需要 gh 已登录）
.\scripts\onboard.ps1 -Repo zhaomaota97/my-app
```

或者手动：

```powershell
gh secret set DEPLOY_HOST    -R zhaomaota97/my-app -b "47.102.218.59"
gh secret set DEPLOY_USER    -R zhaomaota97/my-app -b "deploy"
gh secret set DEPLOY_SSH_KEY -R zhaomaota97/my-app -f "$env:USERPROFILE\.ssh\focus-deploy_20261213"
```

> 同一个密钥对所有仓库通用，私钥只存在你本机和 GitHub Secrets，**不要入库**。

### 3. 加 DNS

`my.focus.beer` → A 记录指向 `47.102.218.59`。建议在阿里云 DNS 直接加一条泛解析 `*.focus.beer`，以后新应用就不用再动 DNS。

然后推 `main` 即可。

## 服务器布局

| 路径 | 内容 |
|---|---|
| `/srv/edge/traefik/` | Traefik 的 compose + `traefik.yml` + `dynamic/`（宿主服务的路由） |
| `/srv/edge/traefik/data/acme.json` | Let's Encrypt 证书账户与证书（**别删，删了会重新申请**） |
| `/srv/stack/<app>/compose.yml` | 由流水线渲染，**不要手改**，下次部署会被覆盖 |
| `/srv/stack/<app>/compose.prev.yml` | 上一个版本，回滚用 |

常用命令（用 `deploy` 用户）：

```bash
ssh deploy@47.102.218.59
docker ps                                    # 所有容器
docker logs -f <app>                         # 应用日志
cd /srv/stack/<app> && docker compose logs -f
docker exec traefik traefik healthcheck      # 边缘自检
```

## 回滚

部署健康检查失败会自动回滚到 `compose.prev.yml` 并让流水线失败（会给你发邮件）。
手动回滚：

```bash
cd /srv/stack/<app>
cp compose.prev.yml compose.yml
docker compose -p <app> up -d
```

## 排查清单

| 现象 | 先看什么 |
|---|---|
| 502 / Bad Gateway | 容器没起：`docker ps -a`、`docker logs <app>`；端口写错（`port` 输入要和容器内监听一致） |
| 证书不对 / 提示不安全 | Traefik 日志 `docker logs traefik \| grep -i acme`；确认 80 端口对外可达（HTTP-01 要用） |
| 一直 404 | 域名没匹配上：`docker exec traefik traefik show` 或看路由标签是否生效 |
| Actions 失败在 SSH 步骤 | `DEPLOY_SSH_KEY` 是不是完整的私钥、`DEPLOY_USER` 是否是 `deploy` |
| 镜像传到一半断 | 重跑 workflow 即可；`docker load` 是幂等的 |
