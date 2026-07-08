//
//  AppUtilities.swift
//  Friday
//

import SwiftUI

// MARK: - Shared Styling

/// 根据完成率返回进度条颜色
func progressColor(rate: Double) -> Color {
    if rate >= 1.0 { return .green }
    if rate >= 0.6 { return .blue }
    if rate >= 0.3 { return .orange }
    return .red
}

/// 共享的日期格式化器（避免重复创建 DateFormatter）
private let dateFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "MM/dd"
    return f
}()

func shortDateString(_ date: Date?) -> String {
    guard let date else { return "-" }
    return dateFormatter.string(from: date)
}

/// 优先级角标信息
func priorityBadgeInfo(_ priority: TaskPriority) -> (color: Color, label: String) {
    switch priority {
    case .urgent: return (.red, "!!!")
    case .high:   return (.orange, "!!")
    case .medium: return (.blue, "!")
    case .low:    return (.gray, "")
    }
}

// MARK: - Shared View Components

/// 统一的迷你统计标签
struct StatTag: View {
    let icon: String
    let value: String
    let label: String
    var color: Color = .secondary

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9))
                .foregroundColor(color)
            Text(value)
                .font(.caption2)
                .fontWeight(.semibold)
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(.secondary.opacity(0.7))
        }
    }
}

/// 优先级角标 View
struct PriorityBadge: View {
    let priority: TaskPriority

    var body: some View {
        let info = priorityBadgeInfo(priority)
        Text(info.label)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(info.color)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(info.color.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

/// 进度条组件
struct ProgressBar: View {
    let completionRate: Double
    let completedText: String
    let totalText: String
    var height: CGFloat = 6

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(.systemGray5))
                        .frame(height: height)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(progressColor(rate: completionRate))
                        .frame(width: max(height, geo.size.width * completionRate), height: height)
                }
            }
            .frame(height: height)
            HStack {
                Text("\(Int(completionRate * 100))% completed")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(completedText)/\(totalText)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Edit Sheet Shared Sections

/// 通用标题输入 Section
struct EditTitleSection: View {
    @Binding var title: String

    var body: some View {
        Section("Title") {
            TextField("Title", text: $title)
        }
    }
}

/// 通用备注输入 Section
struct EditNotesSection: View {
    @Binding var notes: String?

    var body: some View {
        Section("Notes") {
            TextField("Notes", text: Binding(
                get: { notes ?? "" },
                set: { notes = $0.isEmpty ? nil : $0 }
            ), axis: .vertical)
            .lineLimit(3...6)
        }
    }
}

/// 通用详情 Section（Priority + DueDate）
struct EditDetailsSection: View {
    @Binding var priority: TaskPriority
    @Binding var dueDate: Date?

    var body: some View {
        Section("Details") {
            Picker("Priority", selection: $priority) {
                ForEach(TaskPriority.allCases, id: \.self) { p in
                    Text(p.displayName).tag(p)
                }
            }
            DatePicker("Due Date",
                       selection: Binding(
                        get: { dueDate ?? Date() },
                        set: { dueDate = $0 }
                       ),
                       displayedComponents: [.date, .hourAndMinute])
            if dueDate != nil {
                Button("Clear Due Date", role: .destructive) {
                    dueDate = nil
                }
            }
        }
    }
}
