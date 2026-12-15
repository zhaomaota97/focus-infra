<p align="center">
  <img src="https://raw.githubusercontent.com/zhaomaota97/focus-infra/main/docs/assets/banner-focus-infra.png" alt="focus-infra" width="100%" />
</p>

# focus-infra

<p align="center">
  <b>全生态唯一的部署入口与边缘网关</b><br/>
  <sub>GitHub Actions · Traefik · Docker Compose · 阿里云 ACR · PowerShell</sub>
</p>

<p align="center">
  <a href="https://github.com/zhaomaota97/focus-infra/commits/main"><img alt="last commit" src="https://img.shields.io/github/last-commit/zhaomaota97/focus-infra?color=3da639" /></a>
  <img alt="stack" src="https://img.shields.io/badge/stack-Traefik-1f3a5f" />
  <img alt="license" src="https://img.shields.io/badge/license-MIT-3da639" />
  <img alt="deploy" src="https://img.shields.io/badge/deploy-ACR%20%2B%20Traefik-2496ed" />
  <a href="https://github.com/zhaomaota97/focus-infra/blob/main/docs/ECOSYSTEM.md"><img alt="ecosystem" src="https://img.shields.io/badge/eco-Focus%20Suite-6f42c1" /></a>
  <a href="https://github.com/zhaomaota97/focus-infra/stargazers"><img alt="stars" src="https://img.shields.io/github/stars/zhaomaota97/focus-infra?style=social" /></a>
</p>

> **本仓库是 [Focus 生态](https://github.com/zhaomaota97/focus-infra/blob/main/docs/ECOSYSTEM.md) 的一部分**：
> 统一账号（focus-auth）· 统一部署（focus-infra）· 统一分发（OSS + CDN）· 统一 AI 能力（focus-llm）。
>
> 📚 生态总览 → [ECOSYSTEM.md](https://github.com/zhaomaota97/focus-infra/blob/main/docs/ECOSYSTEM.md)

---

## ✨ 特性

- **一份流水线，所有仓库复用**：`.github/workflows/deploy-app.yml@v2` 是可复用 workflow，业务仓库只写 5~20 行 `deploy.yml`；改这里，所有仓库下次部署一起生效。
- **四种构建类型**：`static`（自动 `npm build` + 内置 nginx 配置）/ `docker`（用仓库自带 Dockerfile）/ `image`（部署上游现成镜像）/ `compose`（多容器栈）。
- **三种传输方式**：`acr`（默认，走阿里云镜像服务）/ `ssh`（不经镜像仓库，`docker save | ssh | docker load`）/ `compose`（runner 拉齐镜像后整体传过去）。
- **ACR 内网拉取**：CI 用公网端点推、服务器用同区域 VPC 端点拉，**服务器永远不需要访问 Docker Hub**；宿主只留「当前 + 上一版」两个镜像，其余存档在 ACR。
- **零配置路由 + 自动回滚**：labels 由流水线渲染（域名 → HTTP-01 证书 → 反代全自动），部署后轮询健康检查 30 次（2s 一次），失败切回 `compose.prev.yml` 并让流水线红掉。
- **幂等接入**：`scripts/onboard.ps1` 一条命令写齐 5 个 secret，可重复执行。

## 🧭 生态位

整套系统长这样（本仓库用 **粗体** 标出）：

```mermaid
flowchart LR
    C["客户端<br/>App / Web"] --> T["<b>Traefik<br/>focus-infra</b>"]
    T --> S["业务服务<br/>caixin-web · recall-api<br/>voucherledger"]
    T --> A["focus-auth<br/>统一账号"]
    T --> U["focus-updates<br/>OTA"]
    T --> L["focus-llm<br/>AI 网关"]
    S --> D["focus-db<br/>PostgreSQL"]
    S --> O["OSS + CDN"]
    I["部署流水线<br/><b>focus-infra</b>"] -. 构建镜像 / 渲染 compose / 健康检查 .-> S
```

| 仓库 | 职责 | 与本仓库的关系 |
|---|---|---|
| [focus-auth](https://github.com/zhaomaota97/focus-auth) | 统一账号（Logto + 短信桥） | 由本仓库的 `type: compose` 流水线部署 |
| [focus-db](https://github.com/zhaomaota97/focus-db) | 共享 PostgreSQL | 由本仓库部署，`data` 网络由本仓库约定 |
| [focus-infra](https://github.com/zhaomaota97/focus-infra) | Traefik 边缘 + 可复用部署流水线 | 本仓库自身 |
| [focus-updates](https://github.com/zhaomaota97/focus-updates) | 自建 OTA 更新服务 | 它的容器与路由由本仓库部署 |
| [focus-llm](https://github.com/zhaomaota97/focus-llm) | 统一 LLM 网关 + 积分计费 | 它的容器与路由由本仓库部署 |
| [caixin-app](https://github.com/zhaomaota97/caixin-app) | 看财新 App 阅读器 | 安装包经本仓库的 edge 出口分发 |
| [caixin-web](https://github.com/zhaomaota97/caixin-web) | 看财新 Web 阅读器 + API | 直接用 `type: docker` 的流水线部署 |
| [recall-api](https://github.com/zhaomaota97/recall-api) | Recall 后端 | 直接用 `type: docker` 的流水线部署 |
| [recall-web](https://github.com/zhaomaota97/recall-web) | Recall 网页端 | 用 `type: static` 的流水线部署 |
| [recall-app](https://github.com/zhaomaota97/recall-app) | Recall App | 安装包经本仓库的 edge 出口分发 |
| [voucherledger](https://github.com/zhaomaota97/voucherledger) | 账账包（代账工作台） | 宿主机 nginx 承接，由本仓库的 Traefik file provider 路由 |
| [focus-website](https://github.com/zhaomaota97/focus-website) | 官网 / 导航 / 下载页 | 用 `type: static` + 挂载 download 目录部署 |

> 完整架构图、四条主线（账号 / 部署 / 分发 / AI）见 [ECOSYSTEM.md](https://github.com/zhaomaota97/focus-infra/blob/main/docs/ECOSYSTEM.md)。

---

## 🏗 架构

一次部署的完整链路：

```mermaid
flowchart TB
    P["git push origin main"] --> W["复用 deploy-app.yml@v2"]
    subgraph CI["GitHub Actions（托管 runner）"]
        W --> B1{"inputs.type"}
        B1 -->|static| B2["npm run build<br/>+ 生成 nginx 配置与 Dockerfile"]
        B1 -->|docker| B3["docker build -f <dockerfile>"]
        B1 -->|image| B4["docker pull <source_image>"]
        B1 -->|compose| B5["docker compose pull<br/>拉齐全部镜像"]
        B2 --> C1["docker push → ACR 公网端点"]
        B3 --> C1
        B4 --> C1
        B5 --> C2["docker save | gzip | ssh | docker load"]
    end
    C1 --> R["阿里云 ACR<br/>VPC 内网端点"] --> S1["服务器 docker pull"]
    C2 --> S2["服务器 docker load"]
    S1 --> UP["docker compose up -d<br/>/srv/stack/&lt;app&gt;"]
    S2 --> UP
    UP --> HC{"健康检查 30 次"}
    HC -->|2xx / 3xx| OK["部署完成 + 清理旧镜像"]
    HC -->|超时| RB["回滚并让流水线失败"]
```

边缘层拓扑：`公网 80/443 → traefik 容器`，traefik 只接 `edge` 网络；应用容器同样只接 `edge`（对外）与 `data`（连 `platform-postgres`，该服务不接 edge 就没有公网入口）；账账包仍在宿主机 nginx（`127.0.0.1:8080`），由 Traefik 的 file provider 路由；证书落在 `/srv/edge/traefik/data/acme.json`。

**三条硬约定**：① 容器不映射宿主端口，公网入口只有 Traefik 的 80/443；② `/srv/stack/<app>/compose.yml` 由流水线渲染，手改会被下次部署覆盖；③ 证书只由 Traefik 管（HTTP-01 需 80 可达），不再跑 certbot。

## 🧰 技术栈

| 层 | 选型 | 用途 |
|---|---|---|
| 编排入口 | GitHub Actions 可复用 workflow（`workflow_call`） | 业务仓库只声明输入，逻辑全在本仓库 |
| 边缘网关 | Traefik v3（docker provider + file provider） | 域名路由、TLS 自动签发、gzip、HTTP→HTTPS |
| 运行时 | Docker Engine + Docker Compose | 每应用一个 compose 项目（`-p <app>`） |
| 镜像仓库 | 阿里云容器镜像服务 ACR（个人版，cn-shanghai） | 公网推 / VPC 拉，绕过 Docker Hub 阻断 |
| 静态站 | nginx:1.27-alpine + 自动生成的 `nginx.deploy.conf` | SPA fallback、`/assets/` 长缓存、APK MIME |
| 运维脚本 | PowerShell 7 + `gh` CLI | `scripts/onboard.ps1` 批量写入 secrets |

## 📁 目录结构

```text
focus-infra/
├── .github/workflows/deploy-app.yml   # 唯一的一份部署流水线（被所有仓库引用）
├── docs/                              # ECOSYSTEM.md / _readme-kit.md / assets/banner-*.png
├── scripts/onboard.ps1                # 一键写 5 个部署 secret（幂等）
└── README.md
```

## 🚀 快速开始：从零落地一台服务器

**0. 前置**（全新机器；域名、IP、密钥一律是占位符）：Linux + Docker Engine 24 & Compose v2；一个只有部署权限的 `deploy` 用户（不要用 root 跑流水线）；一对 SSH 密钥（私钥只在本机与 GitHub Secrets）；ACR 个人版已建命名空间；`*.your-domain.tld` 泛解析指向服务器。

**1. 目录约定**（整个系统只依赖两个根目录）：

```bash
sudo mkdir -p /srv/edge/traefik/{dynamic,data}   # 边缘层
sudo mkdir -p /srv/stack                          # 应用层：一个应用一个子目录
sudo chown -R deploy:deploy /srv/edge /srv/stack
sudo chmod 700 /srv/edge/traefik/data             # 里面有证书私钥
```

| 路径 | 内容 | 谁写 |
|---|---|---|
| `/srv/edge/traefik/` | Traefik 的 compose、`dynamic/`（宿主服务路由） | 人手写一次 |
| `/srv/edge/traefik/data/acme.json` | Let's Encrypt 证书（**600，别删**） | Traefik 自动 |
| `/srv/stack/<app>/compose.yml` | 当次版本的 compose | 流水线，勿手改 |
| `/srv/stack/<app>/compose.prev.yml` | 上一个版本，回滚用 | 流水线 |
| `/srv/stack/<app>/.env` | 该应用环境变量（`600`） | 人手动放 |
| `/home/deploy/.docker/config.json` | ACR 登录凭据 | `docker login` |

**2. 两个共享网络**：`docker network create edge`（Traefik 与所有对外应用接入）、`docker network create data`（应用与 `platform-postgres` 互连，不接 edge 就没有公网入口）。

**3. 起 Traefik**（`/srv/edge/traefik/compose.yml`，结构示意）：

```yaml
services:
  traefik:
    image: traefik:v3
    command:
      - --providers.docker=true
      - --providers.docker.network=edge
      - --providers.docker.exposedbydefault=false
      - --entrypoints.web.address=:80
      - --entrypoints.websecure.address=:443
      - --entrypoints.web.http.redirections.entrypoint.to=websecure
      - --certificatesresolvers.le.acme.email=<ADMIN_EMAIL>
      - --certificatesresolvers.le.acme.storage=/data/acme.json
      - --certificatesresolvers.le.acme.httpchallenge.entrypoint=web
    ports: ["80:80", "443:443"]
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - ./data:/data
    networks: [edge]

networks:
  edge: { external: true }
```

```bash
cd /srv/edge/traefik && touch data/acme.json && chmod 600 data/acme.json
docker compose up -d && docker logs --tail=50 traefik
```

**4. ACR 凭据（服务器侧）**：服务器只做拉取，用固定密码登录一次 VPC 端点即可：

```bash
printf '%s' '<ACR_PASSWORD>' | docker login --username '<ACR_USERNAME>' --password-stdin <REGISTRY_VPC_HOST>
```

**5. 让 `deploy` 能操作 docker 并接入仓库**：`sudo usermod -aG docker deploy`，用 `ssh deploy@<SERVER_IP> 'docker ps'` 验证免 sudo 可用；然后按[接入一个新仓库](#-接入一个新仓库三步)配 workflow + secrets + DNS。首推 `main` 后观察 Actions 四段：构建镜像 → 配置 SSH → 渲染并上传 compose → 切换并健康检查。

## ⚙️ deploy-app.yml 输入一览

调用方式（业务仓库 `.github/workflows/deploy.yml`）：

```yaml
jobs:
  deploy:
    uses: zhaomaota97/focus-infra/.github/workflows/deploy-app.yml@v2
    with:
      app: my-app            # 必填
      domain: my.your-domain.tld
    secrets: inherit
```

### 输入参数（18 个，全部有默认值除 `app`）

| 输入 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `app` | string **必填** | — | 应用名 kebab-case。同时是**容器名 / 服务器目录名 / 镜像名 / compose 项目名**，改它等于换一个应用 |
| `domain` | string | `''` | 一个或多个域名，逗号分隔；第一个是证书主域（`tls.domains[0].main`），其余进 SAN。**留空 = 内网服务**：不建路由、跳过 HTTP 健康检查 |
| `port` | number | `80` | **容器内**监听端口，写进 `loadbalancer.server.port`；与服务实际监听不一致会 502 |
| `type` | string | `static` | `static` / `docker` / `image` / `compose`，见下方选择表 |
| `source_image` | string | `''` | `type: image` 时的上游镜像（如 `postgres:15`）；为空直接报错退出 |
| `compose_file` | string | `docker-compose.yml` | `type: compose` 时仓库里的 compose 路径 |
| `extra_files` | string | `''` | 额外上传到 `/srv/stack/<app>/` 的文件，逗号分隔，保留相对目录结构（挂进容器的脚本/配置） |
| `transport` | string | `acr` | `acr`（推镜像仓库）/ `ssh`（构建后直接传，仅 `type != compose`）/ `compose` 模式隐含不走 ACR |
| `use_env_file` | boolean | `false` | 渲染 `env_file: .env`，把服务器 `/srv/stack/<app>/.env` 注入容器；**`true` 时该文件必须事先存在** |
| `data_network` | boolean | `false` | 额外接入共享 `data` 网络（连 `platform-postgres` 等内网服务） |
| `volumes` | string | `''` | 额外挂载，空格分隔，形如 `/host/path:/container/path:ro`；**宿主目录必须事先存在** |
| `compress` | boolean | `false` | 启用 Traefik gzip 中间件；文本收益大，二进制已在 `excludedContentTypes` 排除 |
| `build_command` | string | `npm ci && npm run build` | `type: static` 的构建命令（在 runner 上执行） |
| `dist_dir` | string | `dist` | `type: static` 的产物目录，会被 `COPY` 进 nginx 镜像 |
| `node_version` | string | `22` | 构建用 Node 版本（`type: static` 才装） |
| `dockerfile` | string | `Dockerfile` | `type: docker` 时的 Dockerfile 路径 |
| `health_path` | string | `/` | 部署后健康检查路径，拼成 `https://<主域><health_path>` |
| `memory_limit` | string | `256m` | 容器内存上限（`mem_limit`），小机器别乱调大 |

### Secrets（5 个）

| Secret | 必填 | 说明 |
|---|---|---|
| `DEPLOY_HOST` | ✅ | 服务器地址，**只放 GitHub Secrets，不入库** |
| `DEPLOY_USER` | ✅ | 部署账号，应为 `deploy` 而不是 root |
| `DEPLOY_SSH_KEY` | ✅ | 部署私钥全文，所有仓库共用一份 |
| `ACR_USERNAME` | `type != compose` 时必填 | ACR 用户名 |
| `ACR_PASSWORD` | `type != compose` 时必填 | ACR 固定密码（`--password-stdin` 传入，不落日志） |

一次性写齐（幂等）：`.\scripts\onboard.ps1 -Repo zhaomaota97/my-app`，复查 `gh secret list -R zhaomaota97/my-app`。

### 四种 type 怎么选

| 场景 | `type` | 例子 | 用 ACR |
|---|---|---|---|
| 前端静态站（Vite / React / Next export） | `static` | focus-website、recall-web | ✅ |
| 自己的后端（仓库里有 Dockerfile） | `docker` | caixin-web、recall-api | ✅ |
| 第三方现成镜像（单容器） | `image` + `source_image` | `postgres:15`、`logto/logto:1.24` | ✅ |
| 多容器栈（服务 + 数据库） | `compose` + `compose_file` | focus-auth、focus-db | ❌ |

## 🚚 三种 transport

| | `acr`（默认） | `ssh` | `compose` 模式 |
|---|---|---|---|
| 镜像怎么到服务器 | 推 ACR 公网端点 → 服务器拉 VPC 端点 | runner 上 `docker save \| gzip -9 \| ssh \| docker load` | runner 先 `docker compose pull` 拉齐，再整体 `save \| load` |
| 需要 ACR 仓库 | ✅ 必须先建同名仓库 | ❌ | ❌ |
| 服务器能连 Docker Hub | ❌ 不需要 | ❌ 不需要 | ❌ 不需要 |
| `pull_policy` | `always` | `never` | 由仓库自己的 compose 决定 |
| 适用 | 常规单容器应用 | 新应用名 / 无 ACR 仓库 / 临时验证 | 多容器栈（Logto + Postgres 等） |
| 代价 | 首次要在控制台建仓 | 每次多传一份镜像 | 每次多传全部镜像；额外文件变化需 `--force-recreate` |

`acr` 模式渲染出的 compose（节选）：

```yaml
services:
  my-app:
    image: <REGISTRY_VPC_HOST>/<NAMESPACE>/my-app:<12位SHA>
    container_name: my-app
    pull_policy: always
    mem_limit: 256m
    env_file: .env                      # use_env_file=true 时才有
    volumes:                            # volumes 输入有值时才有
      - /srv/stack/my-app/conf:/app/conf:ro
    networks: [edge, data]              # data 是 data_network=true 时才有
    labels:                             # 路由/证书标签的完整清单见下一节
      - "traefik.enable=true"
      - "traefik.http.routers.my-app.rule=Host(`my.your-domain.tld`)"
      - "traefik.http.services.my-app.loadbalancer.server.port=80"
networks:
  edge: { external: true }
  data: { external: true }
```

`ssh` 模式只差两行：`image: my-app:<tag>` 与 `pull_policy: never`。`compose` 模式则**完全使用仓库里的 compose**（原样上传），Traefik 标签与 `networks: edge: external: true` 都要自己写；且额外文件变化不改变 compose 本身，因此上线用 `up -d --force-recreate` 强制重建（短暂停机）。

### ACR 内网拉取的原理

大陆网络的现实是 `registry-1.docker.io` / `auth.docker.io` 在服务器上**直接超时**，而 ACR 两个端点都通（约 60 ms）。于是链路被拆成两段：

```mermaid
flowchart LR
    R["GitHub runner（海外出口）<br/>pull 基础镜像 → build → push"] --> PUB["ACR 公网端点"]
    PUB --- VPC["ACR VPC 内网端点<br/>同区域 ~60ms"]
    VPC --> E["ECS（cn-shanghai）<br/>login → compose pull → 起容器"]
```

**基础镜像在 runner 上拉**（那边 Docker Hub 正常），构建完只把成品镜像推进 ACR；**服务器只认 ACR** 的 VPC 端点，同区域不产生公网流量。runner 推、服务器拉用同一套凭据。

> ⚠️ ACR 个人版**关闭了「推送时自动创建仓库」**，推到不存在的仓库名会 `denied: requested access to the resource is denied`。新 `app` 名首次部署前要么在控制台建同名仓库，要么先 `transport: ssh` 跑通再补建。

## 🌐 Traefik 自动路由与证书

流水线把 `domain` 翻译成这些标签：

| 标签 | 作用 |
|---|---|
| `traefik.http.routers.<app>.rule=Host(...) \|\| Host(...)` | 多域名拼成一条规则，命中即路由 |
| `traefik.http.routers.<app>.tls.certresolver=le` | Let's Encrypt 解析器（HTTP-01） |
| `.tls.domains[0].main` + `.sans` | 证书主域与附加域（SAN） |
| `.loadbalancer.server.port` | 容器内真实端口 |
| `.middlewares=<app>-compress` | `compress: true` 才挂 |

两个踩过的坑：① 一个容器暴露多端口时，必须显式给每个 router 指定 `...routers.<name>.service=<service>`，否则报 `cannot be linked automatically with multiple Services`；② 应用若靠 `X-Forwarded-Proto` 判断协议，要确认它信任代理头（Logto 是 `TRUST_PROXY_HEADER`，不是旧版 `TRUST_PROXY`），否则 OAuth/OIDC 端点会生成 `http://`。

`static` 类型自动生成的 nginx 配置里还有两个细节：

```nginx
server {
  listen 80;
  root /usr/share/nginx/html;
  absolute_redirect off;                     # 相对跳转，否则容器内会写成 http://，把 HTTPS 丢掉
  location /download/ {                      # 安装包：正确 MIME + 短缓存，且不压缩
    default_type application/vnd.android.package-archive;
    gzip off;
    add_header Cache-Control "public, max-age=300";
  }
  location /assets/ { expires 30d; add_header Cache-Control "public, immutable"; try_files $uri =404; }
  location / { try_files $uri $uri/ /index.html; }   # SPA fallback
}
```

> 压缩中间件排除二进制类型（`application/octet-stream`、`application/vnd.android.package-archive`、图片、音视频）：**压缩会丢 `Content-Length`**，安卓下载器因此拿不到总大小、进度条失效。

## ✅ 健康检查、回滚与镜像保留

部署脚本在服务器上 `up -d` 后立刻进入探测循环（30 次 × 2 s）：有域名走 `curl -fsSk https://$DOMAIN$HEALTH_PATH`，**2xx / 3xx 都算健康**（有的状态接口返回 204，有的根路径 302 到登录页）；无域名（内网服务）改为确认容器都在 `running`。失败则自动回滚并让流水线失败（会发 GitHub 通知）：部署前已把上一版存为 `compose.prev.yml` → 超时后 `mv compose.prev.yml compose.yml` → `docker compose up -d` → `exit 1`。手动回滚同理：

```bash
cd /srv/stack/<app> && cp compose.prev.yml compose.yml && docker compose -p <app> up -d
```

**镜像保留**：部署成功后 `docker image prune -f --filter "until=168h"` 清悬空镜像；再从当前与上一版 compose 里解析两个 tag，**只保留这两份 + `latest`**，其余 `docker rmi -f`。历史版本全在 ACR 里按 SHA 随时拉回：**本地只留「能立刻回滚的两份」，存档交给 ACR。**

---

## 🔌 接入一个新仓库（三步）

**1. 加 workflow**

```yaml
name: deploy
on:
  push: { branches: [main] }
  workflow_dispatch:
jobs:
  deploy:
    uses: zhaomaota97/focus-infra/.github/workflows/deploy-app.yml@v2
    with:
      app: my-app
      domain: my.your-domain.tld
    secrets: inherit
```

> `@v2` 是**移动 tag**：流程改一次，所有仓库下次部署自动用新版；要冻结某仓库就固定成具体 commit SHA。被引用的 tag **必须存在且包含 `deploy-app.yml`**，否则启动阶段直接 `startup_failure`。

**2. 配 5 个 secret**：`.\scripts\onboard.ps1 -Repo zhaomaota97/my-app`；或手动 `gh secret set DEPLOY_HOST|DEPLOY_USER|DEPLOY_SSH_KEY|ACR_USERNAME|ACR_PASSWORD -R <repo>`。

**3. 加 DNS 并推送**：`my.your-domain.tld` → A 记录指向服务器（建议泛解析，新应用不用再动 DNS），然后 `git push origin main`。

## 🩺 排障 FAQ

| 现象 | 先看什么 |
|---|---|
| 502 / Bad Gateway | 容器没起：`docker ps -a`、`docker logs <app>`；`port` 输入要与容器内监听一致 |
| 一直 404 | 域名没匹配上：`cat /srv/stack/<app>/compose.yml` 确认 `rule=` 标签生效 |
| 证书不对 / 提示不安全 | `docker logs traefik \| grep -i acme`；`80` 端口必须公网可达（HTTP-01 依赖它） |
| ACR 拉取失败 | `docker login` 是否失效；在服务器上手动 `docker pull` 试一次 |
| Actions 卡在 SSH 步骤 | `DEPLOY_SSH_KEY` 是否完整（含头尾行）、`DEPLOY_USER` 是否是 `deploy` |
| `image pull denied` | ACR 里不存在该仓库（个人版要先建仓），或凭据过期 |
| 部署成功但页面没变 | 浏览器/CDN 缓存；确认镜像 tag 是新 SHA |
<details>
<summary><b>真实故障 ①</b>：<code>username is empty</code>，ACR 登录失败</summary>

**现象**：`切换并健康检查` 阶段 `docker login` 报 `unauthorized: authentication required` 或 `username is empty`。

**原因**：仓库里 `ACR_USERNAME` / `ACR_PASSWORD` **压根没配**（或值为空）。`type: compose` 的仓库不需要 ACR，最容易漏；后来改回 `type: docker` 时就炸。`ACR_PASSWORD` 走 `--password-stdin`，值里混入换行/空格也会被当成空密码。

**修复**：`gh secret list -R <repo>` 先确认缺哪几个 → `.\scripts\onboard.ps1 -Repo <repo>` → 重跑 workflow。

</details>

<details>
<summary><b>真实故障 ②</b>：改了流水线不生效，Actions 直接 <code>startup_failure</code></summary>

**现象**：job 根本没跑，报 `startup_failure` 或 `Invalid workflow file`。

**原因**：`uses: .../deploy-app.yml@v2` 里的 **tag 没更新**——本仓库推了新提交，但 `v1` / `v2` 这两个移动 tag 还指在旧 commit；如果 tag 干脆不存在（新仓复制了 `@v2` 而远端只有 `v1`），Actions 解析阶段就找不到被调用文件。

**修复**：

```bash
git tag -f v2 && git push origin -f v2    # 在本仓库把移动 tag 推到最新提交
git ls-remote --tags origin | grep -E 'v1|v2'
```
排查顺序：tag 是否存在 → 该 tag 指向的 commit 里是否有 `deploy-app.yml` → 业务仓库 YAML 语法。**改 tag 后必须重新触发一次业务仓库**。

</details>

<details>
<summary><b>真实故障 ③</b>：compose 重建后环境变量丢了，manifest 指错地址</summary>

**现象**：`type: compose` 的应用（如 OTA 服务）重建后，客户端拿到的 `manifest` 里 `launchAsset` / `assets` 地址变成 `localhost` 或旧域名，更新直接失败。

**原因**：compose 模式**不使用** `use_env_file` 渲染，环境完全来自 `/srv/stack/<app>/.env`。以下任一情况都会让容器以默认值启动：`.env` 不存在（新机器、目录被清、只 `scp` 了 compose）；属主/权限不对导致 `deploy` 读不到；变量写在 GitHub Secrets 里但 compose 没有 `env_file: .env`；改完 `.env` 没重跑 workflow，容器还是旧进程。

**修复**：

```bash
ls -l /srv/stack/<app>/.env && grep -E 'BASE_URL|PUBLIC_URL' /srv/stack/<app>/.env
cd /srv/stack/<app> && docker compose -p <app> up -d --force-recreate
```

记住：**容器只认文件，不认「我刚在控制台改过」。**

</details>

## 📄 许可与声明

本仓库代码以 MIT 许可发布，可自由参考其中的流水线设计。文档里的域名、路径均为占位符；**服务器地址、密钥、口令不会出现在仓库中**，只存在于 GitHub Secrets 与服务器 `600` 权限的文件里。Traefik、Docker、GitHub Actions、阿里云 ACR 均为其各自所有者的商标，此处仅为使用示例。

---

## 🔗 生态导航

<table>
  <tr>
    <td align="center" width="25%"><b>账号</b><br/><a href="https://github.com/zhaomaota97/focus-auth">focus-auth</a></td>
    <td align="center" width="25%"><b>数据</b><br/><a href="https://github.com/zhaomaota97/focus-db">focus-db</a></td>
    <td align="center" width="25%"><b>部署</b><br/><a href="https://github.com/zhaomaota97/focus-infra">focus-infra</a></td>
    <td align="center" width="25%"><b>OTA</b><br/><a href="https://github.com/zhaomaota97/focus-updates">focus-updates</a></td>
  </tr>
  <tr>
    <td align="center"><b>AI 网关</b><br/><a href="https://github.com/zhaomaota97/focus-llm">focus-llm</a></td>
    <td align="center"><b>阅读器 App</b><br/><a href="https://github.com/zhaomaota97/caixin-app">caixin-app</a></td>
    <td align="center"><b>阅读器 Web</b><br/><a href="https://github.com/zhaomaota97/caixin-web">caixin-web</a></td>
    <td align="center"><b>官网</b><br/><a href="https://github.com/zhaomaota97/focus-website">focus-website</a></td>
  </tr>
  <tr>
    <td align="center"><b>Recall API</b><br/><a href="https://github.com/zhaomaota97/recall-api">recall-api</a></td>
    <td align="center"><b>Recall Web</b><br/><a href="https://github.com/zhaomaota97/recall-web">recall-web</a></td>
    <td align="center"><b>Recall App</b><br/><a href="https://github.com/zhaomaota97/recall-app">recall-app</a></td>
    <td align="center"><b>账账包</b><br/><a href="https://github.com/zhaomaota97/voucherledger">voucherledger</a></td>
  </tr>
</table>

<p align="center"><sub>Focus Suite · 自托管 · 统一账号 · 统一部署</sub></p>
