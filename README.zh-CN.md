
<p align="center">
  <img src="src/assets/logo.svg" width="128" height="128" alt="OpenClaw Logo" />
</p>

<h1 align="center">OpenClaw Windows本地一键部署</h1>

<p align="center">
  <strong>基于 ClawX 开源项目的本地化、可定制品牌的 OpenClaw AI 智能体桌面客户端</strong><br>
  <sub>Fork 自 <a href="https://github.com/ValueCell-ai/ClawX">ClawX</a>（MIT 许可证）</sub>
</p>

<p align="center">
  <a href="#改动说明">改动说明</a> •
  <a href="#功能特性">功能特性</a> •
  <a href="#快速上手">快速上手</a> •
  <a href="#系统架构">系统架构</a> •
  <a href="#开发指南">开发指南</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-MacOS%20%7C%20Windows%20%7C%20Linux-blue" alt="Platform" />
  <img src="https://img.shields.io/badge/electron-40+-47848F?logo=electron" alt="Electron" />
  <img src="https://img.shields.io/badge/react-19-61DAFB?logo=react" alt="React" />
  <img src="https://img.shields.io/badge/license-MIT-green" alt="License" />
</p>

<p align="center">
  <a href="README.md">English</a> | 简体中文
</p>

---

## 概述

本项目是 [ClawX](https://github.com/ValueCell-ai/ClawX) 的本地化 Fork 版本，ClawX 是 [OpenClaw](https://github.com/OpenClaw) AI 智能体的开源桌面客户端。

我们在 ClawX 的基础上增加了完整的中文本地化、通过环境变量实现可配置的品牌信息，以及增强的供应商兼容性——使其适用于企业部署和品牌定制场景。

---

## 改动说明

相比上游 [ClawX](https://github.com/ValueCell-ai/ClawX) 的主要改动：

| 改动领域 | 具体说明 |
|----------|---------|
| **品牌化** | 品牌名称、CDN 地址、客服链接等通过 `.env` 文件配置，不再硬编码 |
| **国际化** | 完整的中文（zh）和日文（ja）UI 翻译，品牌名支持插值替换 |
| **API 格式** | 为供应商新增 `apiFormat` 字段，支持 `openai-completions`、`anthropic-messages`、`openai-responses` 三种协议 |
| **客服接入** | 集成客服支持渠道（替代 GitHub Issues 作为终端用户反馈入口） |

---

## 功能特性

### 🎯 零配置门槛
从安装到第一次 AI 对话，全程通过直观的图形界面完成。无需终端命令，无需 YAML 文件，无需到处寻找环境变量。

### 💬 智能聊天界面
通过现代化的聊天体验与 AI 智能体交互。支持多会话上下文、消息历史记录以及 Markdown 富文本渲染。

### 📡 多频道管理
同时配置和监控多个 AI 频道。每个频道独立运行，允许你为不同任务运行专门的智能体。

### ⏰ 定时任务自动化
调度 AI 任务自动执行。定义触发器、设置时间间隔，让 AI 智能体 7×24 小时不间断工作。

### 🧩 可扩展技能系统
通过预构建的技能扩展 AI 智能体的能力。在集成的技能面板中浏览、安装和管理技能——无需包管理器。

### 🔐 安全的供应商集成
连接多个 AI 供应商（OpenAI、Anthropic 等），凭证安全存储在系统原生密钥链中。每个供应商可选择不同的 API 格式（`openai-completions`、`anthropic-messages`、`openai-responses`）。

### 🌙 自适应主题
支持浅色模式、深色模式或跟随系统主题，自动适应你的偏好设置。

---

## 快速上手

### 系统要求

- **操作系统**：macOS 11+、Windows 10+ 或 Linux（Ubuntu 20.04+）
- **内存**：最低 4GB RAM（推荐 8GB）
- **存储空间**：1GB 可用磁盘空间

### 从源码构建

```bash
# 克隆仓库
git clone https://github.com/cdluyi/onekey_claw.git
cd onekey_claw

# 初始化项目
pnpm run init

# 以开发模式启动
pnpm dev
```

### 环境变量配置

复制示例文件并按需修改：

```bash
cp .env.dev.example .env.dev
cp .env.prod.example .env.prod
```

可用变量：

| 变量名 | 说明 |
|--------|------|
| `VITE_BRAND_NAME` | 短品牌名（用于 HTTP 请求头） |
| `VITE_BRAND_FULL` | 完整品牌名（显示在 UI、窗口标题、托盘提示中） |
| `VITE_CDN_URL` | 自动更新的 CDN 基础地址 |
| `VITE_CONTACT_URL` | 客服链接 |
| `VITE_FEEDBACK_URL` | Bug 反馈 / 问题报告链接 |

### 首次启动

**设置向导** 将引导你完成以下步骤：

1. **语言与区域** – 配置你的首选语言和地区
2. **AI 供应商** – 输入 API 密钥并选择 API 格式
3. **技能包** – 选择适用于常见场景的预配置技能
4. **验证** – 在进入主界面前测试你的配置

---

## 系统架构

采用 **双进程架构**，将 UI 层与 AI 运行时操作分离：

```
┌─────────────────────────────────────────────────────────────────┐
│                          桌面应用                                 │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │              Electron 主进程                                 │  │
│  │  • 窗口与应用生命周期管理                                      │  │
│  │  • 网关进程监控                                               │  │
│  │  • 系统集成（托盘、通知、密钥链）                                │  │
│  │  • 自动更新编排                                               │  │
│  └────────────────────────────────────────────────────────────┘  │
│                              │                                    │
│                              │ IPC                                │
│                              ▼                                    │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │              React 渲染进程                                   │  │
│  │  • 现代组件化 UI（React 19）                                   │  │
│  │  • Zustand 状态管理                                           │  │
│  │  • WebSocket 实时通信                                         │  │
│  │  • Markdown 富文本渲染                                        │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────┬──────────────────────────────────┘
                               │
                               │ WebSocket (JSON-RPC)
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                     OpenClaw 网关                                 │
│                                                                  │
│  • AI 智能体运行时与编排                                          │
│  • 消息频道管理                                                   │
│  • 技能/插件执行环境                                              │
│  • 供应商抽象层                                                   │
└─────────────────────────────────────────────────────────────────┘
```

---

## 开发指南

### 前置要求

- **Node.js**：22+（推荐 LTS 版本）
- **包管理器**：pnpm 9+

### 项目结构

```
clawX/
├── electron/              # Electron 主进程
│   ├── main/             # 应用入口、窗口管理
│   ├── gateway/          # OpenClaw 网关进程管理
│   ├── preload/          # 安全 IPC 桥接脚本
│   └── utils/            # 工具模块（存储、认证、路径）
├── src/                   # React 渲染进程
│   ├── components/       # 可复用 UI 组件
│   ├── pages/            # 应用页面
│   ├── stores/           # Zustand 状态仓库
│   ├── i18n/             # 国际化（en、zh、ja）
│   ├── lib/              # 前端工具库
│   └── types/            # TypeScript 类型定义
├── resources/             # 静态资源（图标、图片）
├── scripts/               # 构建与工具脚本
└── tests/                 # 测试套件
```

### 常用命令

```bash
# 开发
pnpm dev                  # 以热重载模式启动（dev 环境）

# 代码质量
pnpm lint                 # 运行 ESLint 检查
pnpm typecheck            # TypeScript 类型检查

# 测试
pnpm test                 # 运行单元测试
pnpm test:e2e             # 运行 Playwright E2E 测试

# 构建与打包
pnpm build                # 完整生产构建
pnpm package:mac          # 为 macOS 打包
pnpm package:win          # 为 Windows 打包
pnpm package:linux        # 为 Linux 打包
```

### 技术栈

| 层级 | 技术 |
|------|------|
| 运行时 | Electron 40+ |
| UI 框架 | React 19 + TypeScript |
| 样式 | Tailwind CSS + shadcn/ui |
| 状态管理 | Zustand |
| 构建工具 | Vite + electron-builder |
| 测试 | Vitest + Playwright |
| 动画 | Framer Motion |
| 图标 | Lucide React |

---

## 致谢

- [ClawX](https://github.com/ValueCell-ai/ClawX) – 本项目 Fork 自的上游开源项目
- [OpenClaw](https://github.com/OpenClaw) – AI 智能体运行时
- [Electron](https://www.electronjs.org/) – 跨平台桌面框架
- [React](https://react.dev/) – UI 组件库
- [shadcn/ui](https://ui.shadcn.com/) – 精美设计的组件库

---

## 许可证

本项目基于 [MIT 许可证](LICENSE) 发布，与上游 [ClawX](https://github.com/ValueCell-ai/ClawX) 保持一致。

Original work Copyright (c) ValueCell Team.
