
<p align="center">
  <img src="src/assets/logo.svg" width="128" height="128" alt="OpenClaw Logo" />
</p>

<h1 align="center">OpenClaw Windows本地一键部署</h1>

<p align="center">
  <strong>A localized and brand-customizable desktop client for OpenClaw AI Agents</strong><br>
  <sub>Forked from <a href="https://github.com/ValueCell-ai/ClawX">ClawX</a> (MIT License)</sub>
</p>

<p align="center">
  <a href="#whats-different">What's Different</a> •
  <a href="#features">Features</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#development">Development</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-MacOS%20%7C%20Windows%20%7C%20Linux-blue" alt="Platform" />
  <img src="https://img.shields.io/badge/electron-40+-47848F?logo=electron" alt="Electron" />
  <img src="https://img.shields.io/badge/react-19-61DAFB?logo=react" alt="React" />
  <img src="https://img.shields.io/badge/license-MIT-green" alt="License" />
</p>

<p align="center">
  English | <a href="README.zh-CN.md">简体中文</a>
</p>

---

## Overview

This project is a localized fork of [ClawX](https://github.com/ValueCell-ai/ClawX), the open-source desktop interface for [OpenClaw](https://github.com/OpenClaw) AI agents.

We've built on ClawX's excellent foundation to add full Chinese localization, configurable branding via environment variables, and enhanced provider compatibility—making it ready for enterprise deployment and white-label scenarios.

---

## What's Different

Changes from the upstream [ClawX](https://github.com/ValueCell-ai/ClawX):

| Area | Details |
|------|---------|
| **Branding** | Brand name, CDN URL, and contact links are configurable via `.env` files instead of hardcoded |
| **i18n** | Full Chinese (zh) and Japanese (ja) UI translations with brand name interpolation |
| **API Format** | Added `apiFormat` field for providers, supporting `openai-completions`, `anthropic-messages`, and `openai-responses` protocols |
| **Contact** | Integrated customer support channel (replacing GitHub Issues for end-user support) |

---

## Features

### 🎯 Zero Configuration Barrier
Complete the entire setup—from installation to your first AI interaction—through an intuitive graphical interface. No terminal commands, no YAML files, no environment variable hunting.

### 💬 Intelligent Chat Interface
Communicate with AI agents through a modern chat experience. Support for multiple conversation contexts, message history, and rich content rendering with Markdown.

### 📡 Multi-Channel Management
Configure and monitor multiple AI channels simultaneously. Each channel operates independently, allowing you to run specialized agents for different tasks.

### ⏰ Cron-Based Automation
Schedule AI tasks to run automatically. Define triggers, set intervals, and let your AI agents work around the clock without manual intervention.

### 🧩 Extensible Skill System
Extend your AI agents with pre-built skills. Browse, install, and manage skills through the integrated skill panel—no package managers required.

### 🔐 Secure Provider Integration
Connect to multiple AI providers (OpenAI, Anthropic, and more) with credentials stored securely in your system's native keychain. Choose from multiple API formats (`openai-completions`, `anthropic-messages`, `openai-responses`) per provider.

### 🌙 Adaptive Theming
Light mode, dark mode, or system-synchronized themes. Adapts to your preferences automatically.

---

## Getting Started

### System Requirements

- **Operating System**: macOS 11+, Windows 10+, or Linux (Ubuntu 20.04+)
- **Memory**: 4GB RAM minimum (8GB recommended)
- **Storage**: 1GB available disk space

### Build from Source

```bash
# Clone the repository
git clone https://github.com/cdluyi/onekey_claw.git
cd onekey_claw

# Initialize the project
pnpm run init

# Start in development mode
pnpm dev
```

### Environment Configuration

Copy the example env file and customize as needed:

```bash
cp .env.dev.example .env.dev
cp .env.prod.example .env.prod
```

Available variables:

| Variable | Description |
|----------|-------------|
| `VITE_BRAND_NAME` | Short brand name (used in HTTP headers) |
| `VITE_BRAND_FULL` | Full brand name (displayed in UI, window title, tray tooltip) |
| `VITE_CDN_URL` | CDN base URL for auto-update |
| `VITE_CONTACT_URL` | Customer support URL |
| `VITE_FEEDBACK_URL` | Bug report / feedback URL |

### First Launch

The **Setup Wizard** will guide you through:

1. **Language & Region** – Configure your preferred locale
2. **AI Provider** – Enter your API keys and select the API format
3. **Skill Bundles** – Select pre-configured skills for common use cases
4. **Verification** – Test your configuration before entering the main interface

---

## Architecture

A **dual-process architecture** separates UI concerns from AI runtime operations:

```
┌─────────────────────────────────────────────────────────────────┐
│                        Desktop App                               │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │              Electron Main Process                          │  │
│  │  • Window & application lifecycle management               │  │
│  │  • Gateway process supervision                              │  │
│  │  • System integration (tray, notifications, keychain)       │  │
│  │  • Auto-update orchestration                                │  │
│  └────────────────────────────────────────────────────────────┘  │
│                              │                                    │
│                              │ IPC                                │
│                              ▼                                    │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │              React Renderer Process                         │  │
│  │  • Modern component-based UI (React 19)                     │  │
│  │  • State management with Zustand                            │  │
│  │  • Real-time WebSocket communication                        │  │
│  │  • Rich Markdown rendering                                  │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────┬──────────────────────────────────┘
                               │
                               │ WebSocket (JSON-RPC)
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                     OpenClaw Gateway                             │
│                                                                  │
│  • AI agent runtime and orchestration                           │
│  • Message channel management                                    │
│  • Skill/plugin execution environment                           │
│  • Provider abstraction layer                                    │
└─────────────────────────────────────────────────────────────────┘
```

---

## Development

### Prerequisites

- **Node.js**: 22+ (LTS recommended)
- **Package Manager**: pnpm 9+

### Project Structure

```
clawX/
├── electron/              # Electron Main Process
│   ├── main/             # Application entry, window management
│   ├── gateway/          # OpenClaw Gateway process manager
│   ├── preload/          # Secure IPC bridge scripts
│   └── utils/            # Utilities (storage, auth, paths)
├── src/                   # React Renderer Process
│   ├── components/       # Reusable UI components
│   ├── pages/            # Application pages
│   ├── stores/           # Zustand state stores
│   ├── i18n/             # Internationalization (en, zh, ja)
│   ├── lib/              # Frontend utilities
│   └── types/            # TypeScript type definitions
├── resources/             # Static assets (icons, images)
├── scripts/               # Build & utility scripts
└── tests/                 # Test suites
```

### Available Commands

```bash
# Development
pnpm dev                  # Start with hot reload (dev env)

# Quality
pnpm lint                 # Run ESLint
pnpm typecheck            # TypeScript validation

# Testing
pnpm test                 # Run unit tests
pnpm test:e2e             # Run Playwright E2E tests

# Build & Package
pnpm build                # Full production build
pnpm package:mac          # Package for macOS
pnpm package:win          # Package for Windows
pnpm package:linux        # Package for Linux
```

### Tech Stack

| Layer | Technology |
|-------|------------|
| Runtime | Electron 40+ |
| UI Framework | React 19 + TypeScript |
| Styling | Tailwind CSS + shadcn/ui |
| State | Zustand |
| Build | Vite + electron-builder |
| Testing | Vitest + Playwright |
| Animation | Framer Motion |
| Icons | Lucide React |

---

## Acknowledgments

- [ClawX](https://github.com/ValueCell-ai/ClawX) – The upstream open-source project this fork is based on
- [OpenClaw](https://github.com/OpenClaw) – The AI agent runtime
- [Electron](https://www.electronjs.org/) – Cross-platform desktop framework
- [React](https://react.dev/) – UI component library
- [shadcn/ui](https://ui.shadcn.com/) – Beautifully designed components

---

## License

This project is released under the [MIT License](LICENSE), same as the upstream [ClawX](https://github.com/ValueCell-ai/ClawX).

Original work Copyright (c) ValueCell Team.
