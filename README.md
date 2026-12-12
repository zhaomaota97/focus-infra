# focus-infra

Focus 所有应用的统一部署基础设施。**任何仓库推 `main` 就自动上线**，流程只有一份，改这里所有仓库一起生效。

## 架构

```
GitHub Actions（托管 runner）
   │  1. 构建镜像（静态站自动 npm build，基础镜像在 runner 上从 Docker Hub 拉）
   │  2. 推送镜像到阿里云 ACR（公网端点）
   │  3. SSH 到服务器：登录 ACR → 渲染 compose → 从 ACR VPC 内网拉取 → 起容器
   ▼
ECS 47.102.218.59（cn-shanghai）
   /srv/edge/traefik        Traefik：80/443、按域名路由、Let's Encrypt 自动签证书
   /srv/stack/<app>/        每个应用一个 compose + 自动生成的回滚点
   │
   └─► docker network `edge` ──► 应用容器（不占宿主端口，无公网暴露）
```

### 为什么用 ACR 而不是直接从 Docker Hub 拉

服务器上实测：`registry-1.docker.io` / `auth.docker.io` 全部 **超时**（大陆网络层面阻断），
而 ACR 的两个端点都是 **约 60 ms**：

| 端点 | 服务器可达性 |
|---|---|
| `crpi-5sbpw8dtxtotjjw4.cn-shanghai.personal.cr.aliyuncs.com`（公网） | 401（通，需鉴权） |
| `crpi-5sbpw8dtxtotjjw4-vpc.cn-shanghai.personal.cr.aliyuncs.com`（VPC 内网） | 401（通，约 60 ms） |

因此：**基础镜像在 GitHub runner 上拉**（那边 Docker Hub 正常），**应用镜像走 ACR**，
服务器永远不需要访问 Docker Hub。CI 用公网端点推、服务器用 VPC 端点拉，同区域不走公网流量。

### 其它关键取舍

- **不占宿主端口**：容器只在内网，公网入口只有 Traefik 的 80/443。
- **账账包保持原样**：仍在宿主机 nginx（`127.0.0.1:8080` + docker 网关），由 Traefik 的 file provider 路由，没有迁移。
- **证书全部交给 Traefik**：certbot 定时任务已停用，`/etc/letsencrypt` 里是历史遗留，不再续期。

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

> `@v1` 是**移动 tag**：流程改一次，所有仓库下次部署自动用新版。要冻结某个仓库就改成具体 commit SHA。

其它可选项（都有默认值，一般不用写）：

| 输入 | 默认 | 说明 |
|---|---|---|
| `type` | `static` | `static` 自动跑 `build_command`；`docker` 用仓库自带 Dockerfile；`image` 直接部署现成镜像 |
| `source_image` | 空 | `type: image` 时的上游镜像，如 `logto/logto:1.24`、`postgres:15` |
| `port` | `80` | 容器内监听端口 |
| `build_command` | `npm ci && npm run build` | 静态站构建命令 |
| `dist_dir` | `dist` | 静态产物目录 |
| `node_version` | `22` | 构建用 Node |
| `dockerfile` | `Dockerfile` | `type: docker` 时的路径 |
| `health_path` | `/` | 部署后健康检查路径 |
| `memory_limit` | `256m` | 容器内存上限（这台机只有 3.5 GB，别乱调大） |
| `transport` | `acr` | `acr` 推镜像仓库；**`ssh` 不走 ACR**，构建完 `docker save \| ssh \| docker load` 直接传服务器（新应用名不必先在 ACR 建仓库） |
| `use_env_file` | `false` | 把服务器 `/srv/stack/<app>/.env` 作为容器环境变量（compose `env_file`） |
| `data_network` | `false` | 额外接入共享 `data` 网络，用于连 `platform-postgres` |
| `domain` | 空 | 留空 = 内网服务：不建 Traefik 路由、跳过 HTTP 健康检查（数据库这类服务用） |

三种类型怎么选：

| 场景 | type | 例子 |
|---|---|---|
| 前端静态站（Vite/React…） | `static` | focus-website |
| 自己的后端（有 Dockerfile） | `docker` | caixin-web、llm-gateway |
| 第三方现成镜像（单容器） | `image` | `source_image: postgres:15` |
| 多容器栈（服务 + 数据库） | `compose` | focus-auth、focus-db |

> `type: image` 的意义：让 **CI 去 Docker Hub 拉镜像**，重打 tag 后推进 ACR，服务器再从 ACR 内网拉。
> 这样第三方服务也永远不需要服务器能访问 Docker Hub。

> `transport: ssh` 的意义：**新建的应用名在 ACR 里没有仓库时**（ACR 不会自动建），照样能部署。
> 代价是每次部署要把镜像经 SSH 传一遍（几百 MB 级别，约 30–60 s），所以老应用仍优先用 `acr`。

> `type: compose` 的意义：一个仓库里放 `docker-compose.yml`，流水线**在 runner 上把镜像拉齐**（`docker compose pull`），
> `docker save | ssh | docker load` 传到服务器后 `up -d`。这样多容器栈（Logto + Postgres）也不需要 ACR 建仓库。
> 服务器侧的密钥放 `/srv/stack/<app>/.env`（600），compose 里用 `${VAR}` 引用；**改完 .env 要重跑一次 workflow**。
> compose 里要自己写好 Traefik labels 和 `networks: edge: external: true`。

### Traefik 的两个坑（已在 focus-auth 里踩过）

1. **一个容器暴露多个端口时**，必须显式给每个 router 指定 service：
   `traefik.http.routers.<name>.service=<service>`，否则报 `cannot be linked automatically with multiple Services`。
2. **应用若靠 `X-Forwarded-Proto` 判断协议**，要确认它真的信任代理头（Logto 是 `TRUST_PROXY_HEADER`，不是旧版的 `TRUST_PROXY`），
   否则它生成的 OAuth/OIDC 端点会是 `http://`，客户端会直接坏掉。


### ⚠️ 新应用名必须先建 ACR 仓库

ACR 个人版**关闭了「推送时自动创建仓库」**（实测：推到不存在的仓库名会 `denied: requested access to the resource is denied`）。
所以每个**新的 `app` 名**，第一次部署前要在控制台建一次仓库：

> 阿里云控制台 → 容器镜像服务 → 个人实例 → 命名空间 `zhaomaota` → 创建镜像仓库 → 仓库名填 `app` 输入里那个名字（如 `logto`）

已存在仓库的应用不受影响。想彻底免掉这一步，要么在 ACR 控制台打开「自动创建仓库」，
要么给我一把 RAM AccessKey（含 `cr:*`），我用 API 建仓库。


### 2. 配 5 个 secret

```powershell
# 在仓库所在目录执行（gh 已登录）
.\scripts\onboard.ps1 -Repo zhaomaota97/my-app
```

或者手动：

```powershell
$repo = "zhaomaota97/my-app"
gh secret set DEPLOY_HOST    -R $repo -b "47.102.218.59"
gh secret set DEPLOY_USER    -R $repo -b "deploy"
gh secret set DEPLOY_SSH_KEY -R $repo -f "$env:USERPROFILE\.ssh\focus-deploy_20261213"
gh secret set ACR_USERNAME   -R $repo -b "<阿里云 ACR 用户名>"
gh secret set ACR_PASSWORD   -R $repo -b "<阿里云 ACR 固定密码>"
```

> `DEPLOY_SSH_KEY` 是所有仓库共用的部署私钥，只存在于你本机和 GitHub Secrets，**不要入库**。
> `ACR_*` 在阿里云控制台 → 容器镜像服务 → 访问凭证 里查看/重置。

### 3. 加 DNS

`my.focus.beer` → A 记录指向 `47.102.218.59`。建议加一条泛解析 `*.focus.beer`，以后新应用不用再动 DNS。

然后推 `main` 即可。

## 服务器布局

| 路径 | 内容 |
|---|---|
| `/srv/edge/traefik/` | Traefik 的 compose + `traefik.yml` + `dynamic/`（宿主服务的路由） |
| `/srv/edge/traefik/data/acme.json` | Let's Encrypt 证书（**别删，删了会重新申请**） |
| `/srv/stack/<app>/compose.yml` | 流水线渲染，**不要手改**，下次部署会覆盖 |
| `/srv/stack/<app>/compose.prev.yml` | 上一个版本，回滚用 |
| `/home/deploy/.docker/config.json` | ACR 登录凭据（600，仅 deploy 可读） |

常用命令：

```bash
ssh deploy@47.102.218.59
docker ps                                      # 所有容器
docker logs -f <app>                           # 应用日志
cd /srv/stack/<app> && docker compose logs -f
docker inspect traefik --format '{{.State.Status}}'   # 边缘进程状态
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: focus.beer' http://127.0.0.1:80/   # 应返回 301
```

## 回滚

部署健康检查失败会**自动**回滚到 `compose.prev.yml` 并让流水线失败（会发邮件）。
手动回滚：

```bash
cd /srv/stack/<app>
cp compose.prev.yml compose.yml
docker compose -p <app> up -d
```

镜像都在 ACR 里，任何历史 SHA 都能重新拉起来：
`docker compose -p <app> pull` 前把 `image:` 的 tag 改成目标 SHA 即可。

## 排查清单

| 现象 | 先看什么 |
|---|---|
| 502 / Bad Gateway | 容器没起：`docker ps -a`、`docker logs <app>`；`port` 输入要和容器内监听一致 |
| 证书不对 / 提示不安全 | `docker logs traefik \| grep -i acme`；确认 80 端口对外可达（HTTP-01 要用） |
| 一直 404 | 域名没匹配上：确认 compose 里 `rule=` 标签生效（`cat /srv/stack/<app>/compose.yml`） |
| ACR 拉取失败 | `docker login` 是否失效；`docker pull <镜像>` 手动试 |
| Actions 失败在 SSH 步骤 | `DEPLOY_SSH_KEY` 是否完整、`DEPLOY_USER` 是否是 `deploy` |
| image pull denied | ACR 里对应仓库不存在（个人版要先在控制台建仓库），或 ACR 凭据过期 |
