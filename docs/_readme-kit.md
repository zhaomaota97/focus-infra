# README 统一素材包（Focus 生态）

> 所有仓库的 README 都用这一套「首屏 + 生态位 + 页脚」，保证风格统一、关联性清晰。
> 使用方式：把下面标记为【全局块】的内容**原样**放进每个 README（`<repo>`、`<role>` 等占位符按仓库替换），
> 仓库专属章节（特性/架构/开发/部署）夹在中间。
>
> 同时请先读同目录的 [`ECOSYSTEM.md`](./ECOSYSTEM.md)，它是整套系统的唯一事实来源。

---

## 【全局块 A】首屏（放在 README 最上方）

```markdown
<p align="center">
  <img src="https://raw.githubusercontent.com/zhaomaota97/focus-infra/main/docs/assets/banner-<repo>.png" alt="<项目名>" width="100%" />
</p>

# <项目名>

<p align="center">
  <img src="<logo 路径或删掉>" width="88" alt="<项目名>" />
</p>

<p align="center">
  <b><一句话定位，12~24 字></b><br/>
  <sub><技术栈 3~5 个，用 · 分隔></sub>
</p>

<p align="center">
  <img alt="lang" src="https://img.shields.io/badge/<主语言>-<版本>-<色值>?logo=<logo>&logoColor=white" />
  <img alt="license" src="https://img.shields.io/badge/license-MIT-3da639" />
  <img alt="deploy" src="https://img.shields.io/badge/deploy-ACR%20%2B%20Traefik-informational" />
  <img alt="ecosystem" src="https://img.shields.io/badge/eco-Focus%20Suite-6f42c1" />
</p>

> **本仓库是 [Focus 生态](https://github.com/zhaomaota97/focus-infra/blob/main/docs/ECOSYSTEM.md) 的一部分**：
> 统一账号（focus-auth）· 统一部署（focus-infra）· 统一分发（OSS + CDN）· 统一 AI 能力（focus-llm）。
>
> 📚 生态总览 → [ECOSYSTEM.md](https://github.com/zhaomaota97/focus-infra/blob/main/docs/ECOSYSTEM.md)

---
```

> 色值参考：React `61dafb` / TypeScript `3178c6` / Python `3776ab` / Node `5fa04e` / PostgreSQL `4169e1` / Docker `2496ed` / Rust `dea584`。
> 若没有 logo 文件就删掉第一段 `<p>` 图片。
>
> **banner 已统一生成**（1280×340，深色渐变 + 技术标签），放在
> `focus-infra/docs/assets/banner-<repo>.png`，README 里用 raw 链接引用即可：
> `https://raw.githubusercontent.com/zhaomaota97/focus-infra/main/docs/assets/banner-<repo>.png`
> 可用 banner：`caixin-app` `caixin-web` `focus-auth` `focus-db` `focus-infra` `focus-updates`
> `focus-llm` `focus-website` `recall-api` `recall-web` `recall-app` `voucherledger` `ecosystem`

---

## 【全局块 B】生态位（放在「特性」之后、「技术栈」之前）

```markdown
## 🧭 生态位

整套系统长这样（本仓库用 **粗体** 标出）：

```mermaid
flowchart LR
    C["客户端<br/>App / Web"] --> T["Traefik<br/>focus-infra"]
    T --> S["<b>本服务</b>"]
    T --> A["focus-auth<br/>统一账号"]
    T --> U["focus-updates<br/>OTA"]
    T --> L["focus-llm<br/>AI 网关"]
    S --> D["focus-db<br/>PostgreSQL"]
    S --> O["OSS + CDN"]
```

| 仓库 | 职责 | 与本仓库的关系 |
|---|---|---|
| [focus-auth](https://github.com/zhaomaota97/focus-auth) | 统一账号（Logto + 短信桥） | <依赖 / 被依赖 / 无关> |
| [focus-db](https://github.com/zhaomaota97/focus-db) | 共享 PostgreSQL | <…> |
| [focus-infra](https://github.com/zhaomaota97/focus-infra) | Traefik 边缘 + 可复用部署流水线 | <…> |
| [focus-updates](https://github.com/zhaomaota97/focus-updates) | 自建 OTA 更新服务 | <…> |
| [focus-llm](https://github.com/zhaomaota97/focus-llm) | 统一 LLM 网关 + 积分计费 | <…> |
| [caixin-app](https://github.com/zhaomaota97/caixin-app) | 看财新 App 阅读器 | <…> |
| [caixin-web](https://github.com/zhaomaota97/caixin-web) | 看财新 Web 阅读器 + API | <…> |
| [recall-api](https://github.com/zhaomaota97/recall-api) | Recall 后端 | <…> |
| [recall-web](https://github.com/zhaomaota97/recall-web) | Recall 网页端 | <…> |
| [recall-app](https://github.com/zhaomaota97/recall-app) | Recall App | <…> |
| [voucherledger](https://github.com/zhaomaota97/voucherledger) | 账账包（代账工作台） | <…> |
| [focus-website](https://github.com/zhaomaota97/focus-website) | 官网 / 导航 / 下载页 | <…> |

> 完整架构图、四条主线（账号 / 部署 / 分发 / AI）见 [ECOSYSTEM.md](https://github.com/zhaomaota97/focus-infra/blob/main/docs/ECOSYSTEM.md)。

---
```

**关系列怎么写**：只写事实，例如
- `依赖其签发的 JWT`、`写入它的 <db> 库`、`用户数据来自它`、`它的构建产物由本仓库部署`、`本仓库的安装包由它分发`
- 确实无关的写 `无直接依赖`

---

## 【全局块 C】页脚（放在 README 最下方）

```markdown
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
```

---

## README 章节顺序（统一）

1. 首屏（块 A）
2. 目录（可选，长 README 才加）
3. 特性 Highlights
4. 生态位（块 B）
5. 架构图（本仓库自己的 mermaid，含上下游）
6. 技术栈
7. 目录结构（真实文件树）
8. 快速开始（本地开发，可直接复制的命令）
9. 环境变量（表格：名称 / 必填 / 说明 / 默认值）
10. 接口一览（有 API 的仓库写路由表 + 鉴权 + 错误码）
11. 部署（focus-infra 流水线 / ACR / 服务器目录）
12. 排障 FAQ（真实踩过的坑）
13. 许可与声明
14. 生态导航（块 C）

---

## 写作纪律

- **准确优先**：每条特性都能在代码里找到依据；没实现的不写，规划中的放「路线图」并标注未实现。
- **不泄密**：不写服务器 IP、内网口令、AccessKey、管理员密码、真实 `.env` 值；域名可用占位符。
- **看财新两个仓库的额外约束**：只描述「阅读器特性」，**不得出现** 财新周刊 / 财新新闻 / 爬虫 / 抓取 / 数据来源 / 文章库 / 新闻库 等字样，也不解释内容如何获得。
- **统一语气**：中文、技术向、少形容词、多事实与代码块。
- **长度**：250~450 行，超过就折叠进 `<details>` 而不删内容。
