//
//  AppUtilities.swift
//  Friday
//

import SwiftUI

// MARK: - Shared Styling

/// Returns the progress bar color for a completion rate.
func progressColor(rate: Double) -> Color {
    if rate >= 1.0 { return .green }
    if rate >= 0.6 { return .blue }
    if rate >= 0.3 { return .orange }
    return .red
}

/// Shared date formatter (avoids recreating DateFormatter).
private let dateFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "MM/dd"
    return f
}()

func shortDateString(_ date: Date?) -> String {
    guard let date else { return "-" }
    return dateFormatter.string(from: date)
}

/// Priority badge metadata.
func priorityBadgeInfo(_ priority: TaskPriority) -> (color: Color, label: String) {
    switch priority {
    case .urgent: return (.red, "!!!")
    case .high:   return (.orange, "!!")
    case .medium: return (.blue, "!")
    case .low:    return (.gray, "")
    }
}

// MARK: - Shared View Components

/// A compact, reusable stat label.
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

/// Priority badge view.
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

/// Progress bar component.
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

/// Reusable title input section.
struct EditTitleSection: View {
    @Binding var title: String

    var body: some View {
        Section("Title") {
            TextField("Title", text: $title)
        }
    }
}

/// Reusable notes input section.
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

/// Reusable details section (priority + due date).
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
