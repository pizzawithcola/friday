# Friday 架构说明

## 概述

Friday 是一个本地优先的 iOS 任务管理应用,用 SwiftUI 构建界面、SwiftData 做持久化,零第三方依赖。核心设计是把事务组织为三层结构:**Workspace(工作区)→ Goal(目标)→ Task(任务)**,其中 Task 可以递归自引用以表达任意深度的子任务。

## 技术栈

| 层 | 技术 |
|---|---|
| UI | SwiftUI |
| 持久化 | SwiftData(`@Model` + `ModelContainer`) |
| 语言 | Swift 5.0 |
| 部署目标 | iOS 26.1 |
| 依赖 | 无 |

## 数据模型

全部定义在 [Friday/Models/Models.swift](../Friday/Models/Models.swift)。

### 实体关系

```
Workspace ──(1:N)── Goal ──(1:N)── Task ──(递归 1:N)── Task
```

- `Workspace`:大项目,持有 `goals`。
- `Goal`:阶段性目标,持有 `tasks`。
- `Task`:任务,通过 `parentTask` + `subTasks` 自引用形成树;删除规则为 `.cascade`。

### 优先级枚举

`TaskPriority`(`low / medium / high / urgent`),WorkSpace、Goal、Task 三层共用。

### 统计逻辑

- 每个层级定义独立的统计结构体:`WorkspaceStats`、`GoalStats`(含 `completionRate` 计算)。
- `Task.accumulateStats` 递归累加 `total / completed / highPriority / overdue / nearestDue`。
- `Workspace.stats` 与 `Goal.stats` 分别遍历其子实体并调用 `accumulateStats`,保证统计口径统一、不在 View 层重复计算。

## 视图层

### 导航骨架

[MainTabView](../Friday/Views/MainTabView.swift) 提供 5 个标签:

| 标签 | 状态 | 实现 |
|---|---|---|
| To-do | 占位 | `PlaceholderView` |
| Project | ✅ 已实现 | `ContentView` |
| Friday | 占位 | `PlaceholderView` |
| Calendar | 占位 | `PlaceholderView` |
| Statistics | 占位 | `PlaceholderView` |

### Project 分支

[ContentView](../Friday/Views/ContentView.swift) 以自适应网格(`LazyVGrid`)展示 Workspace 卡片,通过 `@Query` 读取 SwiftData。

[WorkspaceViews](../Friday/Views/WorkspaceViews.swift) 承担三级详情与编辑:

- `WorkspaceDetailView` → `GoalCardView` → `GoalDetailView` → `TaskCardView` → `TaskDetailView`(子任务)
- 编辑弹窗:`WorkspaceEditSheet` / `GoalEditSheet` / `TaskEditSheet`,均使用 `.presentationDetents([.medium])`。

### 共享组件

[AppUtilities](../Friday/Utils/AppUtilities.swift) 提供:

- `ProgressBar`、`StatTag`、`PriorityBadge`(卡片通用组件)
- `EditTitleSection`、`EditNotesSection`、`EditDetailsSection`(编辑弹窗通用区块)
- `progressColor`、`shortDateString`、`priorityBadgeInfo`(工具函数)

## 目录结构

```
Friday/
├── App/FridayApp.swift        # @main 入口,构造 ModelContainer(Schema: Workspace/Goal/Task)
├── Models/Models.swift        # 数据模型 + 统计逻辑
├── Views/
│   ├── MainTabView.swift      # TabView 骨架 + PlaceholderView
│   ├── ContentView.swift      # Workspace 网格列表
│   └── WorkspaceViews.swift   # Goal/Task 详情、卡片、编辑弹窗
└── Utils/AppUtilities.swift   # 共享组件与工具函数
```

## 数据流

1. `FridayApp` 创建 `ModelContainer` 并注入 `WindowGroup`。
2. 各 View 通过 `@Environment(\.modelContext)` 获取上下文,用 `@Query` 读取数据。
3. 新增:`modelContext.insert(...)`;删除:`modelContext.delete(...)`(级联删除依赖关系)。
4. 卡片展示统计时调用模型层的 `stats` 计算属性,而非在 View 内临时计算。

## 已知问题与风险

- **部署目标 iOS 26.1 超前**:仅能在最新 Xcode/SDK 下编译,兼容面窄。
- **递归关系的 SwiftData 行为未验证**:级联删除、深嵌套的性能与正确性尚无测试覆盖。
- **无自动化测试**:统计逻辑是核心逻辑,建议优先补 `accumulateStats` 的单元测试。
- **WorkspaceViews.swift 体量较大(400+ 行)**:详情、卡片、编辑弹窗集中在一个文件,后续可按职责拆分。
