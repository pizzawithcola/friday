# 决策记录

轻量决策日志。每条记录「结论 + 原因」,不采用正式 ADR 模板。

## 2026-12-02 · 文档与 Agent 规则约定

**结论:**
- Agent 规则唯一真源为 `.github/copilot-instructions.md`(不建 AGENTS.md 等重复文件)。
- `README.md` 使用中英双语;`docs/` 使用中文。
- 代码注释一律英文,UI 文案英文,commit 正文中文。

**原因:**
- 当前工作流以 Copilot(在 VS Code 中)为核心,原生指令文件最贴合、无需多份漂移。
- Swift 生态(框架、官方文档、开源社区)全线英文,英文注释与标识符、UI 文案保持一致,便于将来开源或协作。
- 单人早期项目,先定规则、再规模化,避免注释语言扩散后高成本返工。

## 2026-07-09 · 递归 Task 替代 SubTask

**结论:** 移除独立的 `SubTask` 实体,改为 `Task` 递归自引用(`parentTask` / `subTasks`),并用 `accumulateStats` 统一统计。

**原因:** 任意深度的任务拆解用自引用更自然;统一累加逻辑避免各层级重复统计代码。

## 2026-07-09 · UI 卡片化与共享组件提取

**结论:** Workspace / Goal / Task 三层改为卡片布局 + 空状态;提取 `AppUtilities.swift` 共享 `ProgressBar` / `StatTag` / `PriorityBadge` / `Edit*Section`;新增 `MainTabView` 五标签导航。

**原因:** 减少三层的重复代码;编辑弹窗统一区块,降低维护成本。

## 2026-12-02 · 构建验证依赖 Xcode

**结论:** 构建、运行、测试一律通过 Xcode / `xcodebuild`;VS Code 仅用于编辑与 agent 协作。

**原因:** SwiftData + SwiftUI 工程无法用 `swiftc` 裸编译;手工编辑 `project.pbxproj` 易损坏工程。
