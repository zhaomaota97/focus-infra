# Focus 生态总览

> 一整套自托管的应用集合：统一账号、统一网关、统一部署、统一数据层。
> 每个仓库单独可用，但组合起来是一套完整的产品矩阵。
>
> 本文是**所有仓库 README 的公共参考**——各仓库 README 里的「生态位」章节都会链接回这里。

---

## 1. 一张图看懂

```mermaid
flowchart TB
    subgraph Clients["客户端"]
        A1["看财新 App<br/>React Native"]
        A2["看财新 Web<br/>React + Vite"]
        R1["Recall App"]
        R2["Recall Web"]
        V1["账账包 Web<br/>voucherledger"]
        W1["官网 / 导航<br/>focus-website"]
    end

    subgraph Edge["边缘层（focus-infra）"]
        T["Traefik<br/>路由 · TLS · 压缩"]
    end

    subgraph Platform["平台服务"]
        AU["focus-auth<br/>Logto + 短信桥"]
        UPD["focus-updates<br/>OTA 更新服务"]
        LLM["focus-llm<br/>LLM 网关 + 计费"]
        DB["focus-db<br/>共享 PostgreSQL"]
    end

    subgraph Business["业务服务"]
        CW["caixin-web API"]
        RA["recall-api"]
        VL["voucherledger API"]
    end

    subgraph Storage["存储与分发"]
        OSS["OSS"]
        CDN["CDN<br/>APK / OTA / 静态资源"]
    end

    A1 --> T
    A2 --> T
    R1 --> T
    R2 --> T
    V1 --> T
    W1 --> T

    T --> CW
    T --> RA
    T --> VL
    T --> AU
    T --> UPD
    T --> LLM

    CW --> DB
    RA --> DB
    VL --> DB
    LLM --> DB

    A1 -. 登录/刷新令牌 .-> AU
    A2 -. 登录/刷新令牌 .-> AU
    R1 -. 登录/刷新令牌 .-> AU
    R2 -. 登录/刷新令牌 .-> AU
    V1 -. 登录 .-> AU

    A1 -. 检查更新 .-> UPD
    A1 -. AI 能力 .-> LLM
    R1 -. AI 能力 .-> LLM
    R2 -. AI 能力 .-> LLM

    UPD --> CDN
    A2 --> CDN
    W1 --> CDN
    OSS --> CDN
```

**读法**：所有流量先从客户端到 Traefik；Traefik 之后是平台服务（账号/更新/模型/数据库）和业务服务；
静态资源与安装包走 OSS + CDN，不压源站带宽。

---

## 2. 仓库清单与职责

| 仓库 | 角色 | 技术栈 | 对外地址（示例） | 依赖 |
|---|---|---|---|---|
| [focus-auth](https://github.com/zhaomaota97/focus-auth) | **统一账号中心**：Logto 自托管 + 阿里云短信桥，OIDC/OAuth2、PKCE、M2M | Python · Docker · Logto | `auth.focus.beer` / `admin.auth.focus.beer` | focus-db |
| [focus-db](https://github.com/zhaomaota97/focus-db) | **共享数据库**：一个 PostgreSQL 实例，每应用独立库 + 独立账号 | Shell · PostgreSQL 16 | 内网 `5432` | — |
| [focus-infra](https://github.com/zhaomaota97/focus-infra) | **部署与边缘**：Traefik 网关、可复用 GitHub Actions、ACR 镜像流水线、回滚 | PowerShell · GitHub Actions · Traefik | 边缘 `80/443` | — |
| [focus-updates](https://github.com/zhaomaota97/focus-updates) | **OTA 更新服务**：自建 Expo Updates 协议（protocol 1 multipart / protocol 0 JSON），多应用 | Python · FastAPI | `updates.focus.beer` | OSS/CDN |
| [focus-llm](https://github.com/zhaomaota97/focus-llm) | **统一 LLM 网关**：OpenAI 兼容透传、按用户计积分、峰谷定价 | Python · FastAPI | `llm.focus.beer` | focus-db |
| [caixin-app](https://github.com/zhaomaota97/caixin-app) | **看财新 App**：Android 阅读器（RN/Expo，OTA 热更新） | React Native · Expo · Hermes | APK 下载 | focus-auth · focus-updates · focus-llm · caixin-web |
| [caixin-web](https://github.com/zhaomaota97/caixin-web) | **看财新 Web**：阅读器网页端 + 后端 API（鉴权、访问控制、限流） | React · Vite · FastAPI | `caixin.focus.beer` | focus-auth · focus-db · focus-llm |
| [recall-api](https://github.com/zhaomaota97/recall-api) | **Recall 后端**：剪藏/稍后读 API | Node.js | `recall-api.focus.beer` | focus-auth · focus-db · focus-llm |
| [recall-web](https://github.com/zhaomaota97/recall-web) | **Recall Web**：剪藏网页端 | React · Vite | `recall.focus.beer` | recall-api · focus-auth |
| [recall-app](https://github.com/zhaomaota97/recall-app) | **Recall App**：Android 剪藏客户端 | React Native · Expo | APK 下载 | recall-api · focus-auth |
| [voucherledger](https://github.com/zhaomaota97/voucherledger) | **账账包**：代账工作台（凭证、分录、报表） | TypeScript · Node · Python 运行时 | `zzb.focus.beer` | focus-auth · focus-db |
| [focus-website](https://github.com/zhaomaota97/focus-website) | **官网 / 导航**：项目入口、下载页、状态说明 | React · Vite | `focus.beer` | focus-infra |
| [focus-study](https://github.com/zhaomaota97/focus-study) | **实验项目**：学习/原型验证 | TypeScript | — | — |
| [focus-word](https://github.com/zhaomaota97/focus-word) | **实验项目**：独立 H5 客户端与本地兼容后端 | TypeScript | — | — |
| [caixin-reader](https://github.com/zhaomaota97/caixin-reader) | **实验项目**：Chrome MV3 阅读模式扩展（正文快照 / 主题重建） | JavaScript · Chrome Extension | — | — |

---

## 3. 四条贯穿全生态的主线

### 3.1 一条账号（Single Sign-On）

```
浏览器 / App
   │  PKCE 授权码流程
   ▼
focus-auth (Logto)  ──►  ID Token（身份） +  Access Token（资源访问）
   │
   ├─► caixin-web API      校验 JWT（JWKS），再查访问名单 / 有效期
   ├─► recall-api          校验 JWT，绑定用户数据
   └─► voucherledger       校验 JWT，注入用户上下文
```

- 所有客户端都是**公共客户端 + PKCE**（无 secret）
- 每个后端只验签 JWT（`iss` / `aud` / `exp`），业务权限由各自的访问控制层决定
- 手机号在库里统一存 `86` + 11 位；登录必须带 `prompt=consent` 才发 refresh token

### 3.2 一条部署（One Pipeline）

```
push → GitHub Actions
        │ 复用 focus-infra/.github/workflows/deploy-app.yml
        ├─ 构建镜像 → 推阿里云 ACR
        ├─ 服务器从 ACR 内网端点拉取（不碰 Docker Hub）
        ├─ 生成 compose + Traefik 标签 → 重建容器
        └─ 健康检查失败自动回滚
```

- 输入统一：`app` / `domain` / `type` / `port` / `health_path` / `data_network` / `use_env_file` / `volumes`
- 镜像走 ACR，静态资源走 OSS + CDN，数据库走内网 `data` 网络
- 每台机器只保留最近两个镜像，其余在 ACR 里随时可拉

### 3.3 一条分发（One CDN）

```
GitHub Actions ──► 源站（下载目录 / OTA 目录）
       │                    │
       └──► OSS ◄───────────┘
              │
              ▼
        CDN（APK / OTA / 前端静态资源）
```

- 安装包与 OTA 包**文件名带版本号**、先写 `.tmp` 再原子改名，避免下载到半截文件
- OTA 的 `manifest` 里 `launchAsset` / `assets` 全部指向 CDN
- 前端静态资源（带 hash）长缓存，`index.html` 短缓存

### 3.4 一条 AI 能力（One Gateway）

```
任一应用 ──► focus-llm（OpenAI 兼容 /v1/chat/completions）
                 │  按项目/用户鉴权 → 冻结额度 → 转发上游 → 结算
                 ▼
            llm.usage / llm.ledger（记账）
```

- 应用只拿网关 key，不接触上游凭证
- 计费以「积分」呈现（1 积分 = 0.01 元），四维定价（缓存命中/未命中 × 输入/输出 × 峰谷）

---

## 4. 一次请求的完整链路（以看财新 Web 为例）

```mermaid
sequenceDiagram
    participant U as 浏览器
    participant T as Traefik
    participant W as caixin-web
    participant A as focus-auth
    participant D as PostgreSQL
    participant L as focus-llm

    U->>T: 打开页面（静态资源走 CDN）
    U->>A: PKCE 登录
    A-->>U: ID Token + Access Token
    U->>T: GET /api/xxx (Bearer Token)
    T->>W: 转发
    W->>W: JWKS 验签 → 查访问名单/有效期 → 设备数校验 → 限流
    W->>D: 查询数据
    D-->>W: 结果
    W-->>U: JSON
    U->>T: 请求 AI 辅助（可选）
    T->>L: /v1/chat/completions
    L-->>U: 流式响应（按积分计费）
```

---

## 5. 本地跑起来的最短路径

```bash
# 1) 数据层
git clone https://github.com/zhaomaota97/focus-db && cd focus-db
docker compose up -d                      # 起 PostgreSQL，执行 init 脚本建库建账号

# 2) 账号层
git clone https://github.com/zhaomaota97/focus-auth && cd focus-auth
docker compose up -d                      # Logto + 短信桥；首次需在管理台建应用与资源

# 3) 业务服务（任选）
git clone https://github.com/zhaomaota97/caixin-web && cd caixin-web
cp .env.example .env  # 填 DATABASE_URL 与 LOGTO_*
npm ci && npm run build                   # 前端
uvicorn server.main:app --port 8080       # 后端

# 4) 客户端
git clone https://github.com/zhaomaota97/caixin-app && cd caixin-app
npm ci && npx expo run:android
```

> 各仓库 README 的「快速开始」章节有该仓库的独立步骤；上面是整套系统的最小闭环。

---

## 6. 约定与规范（全生态通用）

| 主题 | 约定 |
|---|---|
| 提交信息 | Conventional Commits：`feat(app): ...` / `fix(web): ...` / `ci: ...` / `docs: ...` |
| 分支 | 服务类仓库 `main`，移动端仓库 `master` |
| 部署 | 一律调用 `focus-infra` 的可复用流水线，禁止在业务仓库里手写 `docker save/scp` |
| 密钥 | 只放服务器 `.env`（600）或 GitHub Secrets；仓库里只允许 `.env.example` |
| 数据库 | 每应用独立库 + 独立账号；应用之间不跨库直连 |
| 文档 | 每个仓库 README 首屏必须包含「生态位」表格，链接回本文 |

---

## 7. 相关链接

- 本页：`focus-infra/docs/ECOSYSTEM.md`（唯一事实来源）
- 部署规范：`focus-infra/README.md`
- 账号接入：`focus-auth/README.md`
- OTA 协议：`focus-updates/README.md`
- 计费模型：`focus-llm/README.md`
