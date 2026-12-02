# Friday

> 一个以「工作区 → 目标 → 任务」三层结构组织个人事务与项目的 iOS 应用。
> An iOS app that organizes personal tasks and projects in a three-level "Workspace → Goal → Task" hierarchy.

![Status](https://img.shields.io/badge/status-early%20prototype-orange)

## What is Friday?

Friday is a native SwiftUI app for managing workspaces (big projects), the goals inside them, and the tasks under each goal — including recursive sub-tasks. It uses SwiftData for persistence and ships with a card-based UI and a five-tab navigation skeleton.

## Friday 是什么?

Friday 是一个原生 SwiftUI 应用,用于管理工作区(大项目)、工作区内的目标,以及目标下的任务(支持递归子任务)。它使用 SwiftData 做持久化,采用卡片式界面和五标签导航骨架。

---

## Current Status / 当前状态

**Early prototype.** Only the "Project" tab is a real page; To-do, Friday, Calendar, and Statistics are placeholders. See [Roadmap](#roadmap--路线图).

**早期原型。** 目前只有「Project」标签是真实页面,To-do / Friday / Calendar / Statistics 均为占位。详见 [Roadmap](#roadmap--路线图)。

| 维度 / Aspect | 状态 / Status |
|---|---|
| 平台 / Platform | iOS 26.1+ |
| 语言 / Language | Swift 5.0 |
| UI 框架 | SwiftUI |
| 持久化 / Persistence | SwiftData |
| 第三方依赖 / Dependencies | 无 / None |
| 测试 / Tests | 无 / None |

## Data Model / 数据模型

```
Workspace ──┬── Goal ──┬── Task ──┬── Task (sub-task)
            │          │          └── Task (…)
            │          └── Task
            └── Goal …
```

- **Workspace** — 工作区(大项目),可包含多个 Goal。/ A large project containing multiple goals.
- **Goal** — 阶段性目标,可包含多个 Task。/ A milestone containing multiple tasks.
- **Task** — 任务,支持递归自引用以表达子任务。/ A task that self-references recursively to model sub-tasks.
- **Statistics** — 每个层级通过 `accumulateStats` 递归汇总完成数、高优先级数、逾期数与最近截止日。/ Each level aggregates totals, completed, high-priority, overdue, and nearest-due counts recursively.

## Requirements / 环境要求

- macOS with **Xcode 26 or later**(项目部署目标为 iOS 26.1)/ Xcode 26 及以上(部署目标 iOS 26.1)
- iOS Simulator or a physical device running iOS 26.1+ / iOS 26.1+ 的模拟器或真机

## Build & Run / 构建与运行

**Xcode (recommended):**

1. Open `Friday.xcodeproj`.
2. Select the `Friday` scheme and a simulator.
3. Press `⌘R`.

**Command line:**

```bash
xcodebuild -project Friday.xcodeproj -scheme Friday \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

> 注意:构建与运行必须通过 Xcode / `xcodebuild`,不要直接用 `swiftc` 裸编译(SwiftData + SwiftUI 无法裸编)。
> Note: Always build through Xcode / `xcodebuild`; never compile with raw `swiftc` (SwiftData + SwiftUI cannot be built standalone).

## Project Structure / 目录结构

```
Friday/
├── App/
│   └── FridayApp.swift        # 入口 + ModelContainer 配置
├── Models/
│   └── Models.swift           # Workspace / Goal / Task / 统计
├── Views/
│   ├── MainTabView.swift      # 五标签导航骨架
│   ├── ContentView.swift      # Workspace 列表(卡片网格)
│   └── WorkspaceViews.swift   # Goal/Task 详情、卡片与编辑弹窗
├── Utils/
│   └── AppUtilities.swift     # 共享组件(进度条/标签/徽章/编辑区块)
└── Assets.xcassets
```

## Roadmap / 路线图

- [x] Workspace → Goal → Task 三层数据模型 + 递归统计 / Three-level data model with recursive stats
- [x] Project 标签的完整 CRUD / Full CRUD on the Project tab
- [ ] To-do 标签(跨工作区任务聚合)/ To-do tab (cross-workspace task aggregation)
- [ ] Friday 标签(快速记录 / 今日焦点)/ Friday tab (quick capture / today's focus)
- [ ] Calendar 标签(按日期排布任务)/ Calendar tab (tasks arranged by date)
- [ ] Statistics 标签(进度图表 / 分析)/ Statistics tab (charts & analytics)
- [ ] 单元测试 / Unit tests

## Documentation / 文档

- 架构说明 / Architecture: [docs/architecture.md](docs/architecture.md)
- 决策记录 / Decisions: [docs/decisions.md](docs/decisions.md)
- Agent 规则 / Agent rules: [.github/copilot-instructions.md](.github/copilot-instructions.md)
