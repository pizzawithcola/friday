# Friday 项目 Agent 规则

本文件是 AI 编程助手(含 Copilot)在本仓库工作时的唯一事实来源,所有改动必须遵守。若与直觉冲突,以本文件为准。

## 1. 项目概述

- Friday 是一个 iOS 任务管理应用,用 SwiftUI + SwiftData 构建。
- 数据模型为三层结构:`Workspace → Goal → Task`,其中 Task 支持递归子任务。
- 部署目标 iOS 26.1,Swift 5.0,零第三方依赖。

## 2. 硬性约束(不可违反)

- **构建与运行**:必须通过 Xcode 或 `xcodebuild`,禁止用 `swiftc` 裸编译(SwiftData + SwiftUI 无法裸编)。
- **工程文件**:禁止手工编辑 `Friday.xcodeproj/project.pbxproj`;改工程配置(添加文件、调整 target 等)一律通过 Xcode 完成。
- **依赖**:保持零第三方依赖;如需引入任何外部包,必须先征得用户明确批准。
- **工具分工**:VS Code 用于编辑与 agent 协作;构建、运行、测试的验证在 Xcode / `xcodebuild` 中进行。

## 3. 代码规范

- 新代码放进对应目录:`App/`(入口)、`Models/`(数据模型)、`Views/`(界面)、`Utils/`(共享组件与工具函数)。
- 标识符使用英文、Swift API Design Guidelines 的命名风格。
- **代码注释一律使用英文**。
- UI 文案一律使用英文。
- 遵循现有分层:统计逻辑放在模型层(`accumulateStats` / `stats`),不要散落到 View 里重复计算。
- 编辑弹窗复用 `EditTitleSection` / `EditNotesSection` / `EditDetailsSection`,避免重复造轮子。

## 4. 提交规范

- 使用 Conventional Commits,格式:`<type>: <中文描述>`,例如 `feat: 新增日历视图`、`refactor: 提取共享组件`、`chore: 更新 .gitignore`。
- 常用 type:`feat`、`fix`、`refactor`、`chore`、`docs`、`test`。
- 提交信息正文可用中文,一行概括,必要时补充要点列表。

## 5. 测试要求

- 改动数据模型(`Models.swift`)或统计逻辑(`accumulateStats` / `stats`)时,必须补充单元测试。
- 新增可独立验证的纯逻辑(如统计聚合、日期格式化)优先写成可测试的纯函数。

## 6. 文档语言约定

- `README.md` 使用中英双语。
- `docs/` 下的文档使用中文。
- 代码注释英文、UI 文案英文、commit 正文中文。

## 7. 协作与交互规范

- 改动完成后**不要自行提交**,仅在用户明确指示「提交」时才提交。
- 用户说「分析」时,只做分析,**不改动任何文件**。
- 每次回复以「好的，老板」开头。
- 每次回复先简要概括核心结论,再补充必要细节;不为精简而牺牲关键信息。
