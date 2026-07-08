import SwiftUI
import SwiftData

struct WorkspaceDetailView: View {
    @Environment(\.modelContext) private var modelContext
    var workspace: Workspace
    @State private var editingGoal: Goal?

    var body: some View {
        ScrollView {
            if workspace.goals.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "target")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary.opacity(0.4))
                    Text("No Goals")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Text("Tap + to add a milestone goal")
                        .font(.subheadline)
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .frame(maxWidth: .infinity, minHeight: 300)
                .padding(.top, 100)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(workspace.goals) { goal in
                        GoalCardView(goal: goal)
                            .contextMenu {
                                Button {
                                    editingGoal = goal
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    deleteGoal(goal)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(workspace.name)
        .toolbar {
            ToolbarItem {
                Button(action: addGoal) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(item: $editingGoal) { goal in
            GoalEditSheet(goal: goal)
                .presentationDetents([.medium])
        }
    }

    private func addGoal() {
        withAnimation {
            let newGoal = Goal(title: "New Goal")
            workspace.goals.append(newGoal)
            modelContext.insert(newGoal)
        }
    }

    private func deleteGoal(_ goal: Goal) {
        withAnimation {
            workspace.goals.removeAll { $0.id == goal.id }
            modelContext.delete(goal)
        }
    }
}

// MARK: - Goal Card

struct GoalCardView: View {
    var goal: Goal

    var body: some View {
        let stats = goal.stats

        NavigationLink(destination: GoalDetailView(goal: goal)) {
            VStack(alignment: .leading, spacing: 10) {
                // Header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(goal.title)
                                .font(.headline)
                                .foregroundColor(.primary)
                            PriorityBadge(priority: goal.priority)
                        }
                        if let notes = goal.notes, !notes.isEmpty {
                            Text(notes)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.4))
                }

                // Progress
                if stats.totalTasks > 0 {
                    ProgressBar(
                        completionRate: stats.completionRate,
                        completedText: "\(stats.completedTasks)",
                        totalText: "\(stats.totalTasks)"
                    )
                } else {
                    Text("No tasks yet")
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.6))
                        .padding(.vertical, 2)
                }

                // Stats
                HStack(spacing: 16) {
                    StatTag(icon: "checklist", value: "\(stats.totalTasks)", label: "tasks")
                    if stats.totalTasks > 0 {
                        StatTag(icon: "checkmark.circle", value: "\(Int(stats.completionRate * 100))%", label: "done")
                    }
                    if let due = goal.dueDate {
                        StatTag(icon: "calendar", value: shortDateString(due), label: "due")
                    } else if let nearest = stats.nearestDueDate {
                        StatTag(icon: "calendar", value: shortDateString(nearest), label: "next")
                    }
                    Spacer()
                }

                // Alerts
                if stats.overdueTasks > 0 || stats.highPriorityTasks > 0 {
                    HStack(spacing: 8) {
                        if stats.overdueTasks > 0 {
                            Label("\(stats.overdueTasks) overdue", systemImage: "exclamationmark.triangle.fill")
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                        if stats.highPriorityTasks > 0 {
                            Label("\(stats.highPriorityTasks) urgent", systemImage: "flag.fill")
                                .font(.caption2)
                                .foregroundColor(.orange)
                        }
                    }
                }
            }
            .padding(14)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Task Card

struct TaskCardView: View {
    var task: Task

    var body: some View {
        NavigationLink(destination: TaskDetailView(task: task)) {
            HStack {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(task.isCompleted ? .green : .gray)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(task.title)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        PriorityBadge(priority: task.priority)
                    }
                    if let due = task.dueDate {
                        Text(due, style: .date)
                            .font(.caption2)
                            .foregroundColor(due < Date() && !task.isCompleted ? .red : .secondary)
                    }
                    if let notes = task.notes, !notes.isEmpty {
                        Text(notes)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer()
                if !task.subTasks.isEmpty {
                    HStack(spacing: 2) {
                        Text("\(task.subTasks.count)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundColor(.secondary.opacity(0.4))
                    }
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

struct GoalDetailView: View {
    @Environment(\.modelContext) private var modelContext
    var goal: Goal
    @State private var editingTask: Task?

    var body: some View {
        ScrollView {
            if goal.tasks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checklist")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary.opacity(0.4))
                    Text("No Tasks")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Text("Tap + to add your first task")
                        .font(.subheadline)
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .frame(maxWidth: .infinity, minHeight: 300)
                .padding(.top, 100)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(goal.tasks) { task in
                        TaskCardView(task: task)
                            .contextMenu {
                                Button {
                                    editingTask = task
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    deleteTask(task)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(goal.title)
        .toolbar {
            ToolbarItem {
                Button(action: addTask) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(item: $editingTask) { task in
            TaskEditSheet(task: task)
                .presentationDetents([.medium])
        }
    }

    private func addTask() {
        withAnimation {
            let newTask = Task(title: "New Task")
            goal.tasks.append(newTask)
            modelContext.insert(newTask)
        }
    }

    private func deleteTask(_ task: Task) {
        withAnimation {
            goal.tasks.removeAll { $0.id == task.id }
            modelContext.delete(task)
        }
    }
}

struct TaskDetailView: View {
    @Environment(\.modelContext) private var modelContext
    var task: Task
    @State private var editingTask: Task?

    var body: some View {
        ScrollView {
            if task.subTasks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checklist")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary.opacity(0.4))
                    Text("No Sub Tasks")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Text("Tap + to break it down further")
                        .font(.subheadline)
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .frame(maxWidth: .infinity, minHeight: 300)
                .padding(.top, 100)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(task.subTasks) { subTask in
                        TaskCardView(task: subTask)
                            .contextMenu {
                                Button {
                                    editingTask = subTask
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    deleteSubTask(subTask)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(task.title)
        .toolbar {
            ToolbarItem {
                Button(action: addSubTask) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(item: $editingTask) { subTask in
            TaskEditSheet(task: subTask)
                .presentationDetents([.medium])
        }
    }

    private func addSubTask() {
        withAnimation {
            let newSubTask = Task(title: "New SubTask")
            newSubTask.parentTask = task
            task.subTasks.append(newSubTask)
            modelContext.insert(newSubTask)
        }
    }

    private func deleteSubTask(_ subTask: Task) {
        withAnimation {
            task.subTasks.removeAll { $0.id == subTask.id }
            modelContext.delete(subTask)
        }
    }
}

// MARK: - Edit Sheets

struct GoalEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var goal: Goal

    var body: some View {
        NavigationStack {
            Form {
                EditTitleSection(title: $goal.title)
                EditNotesSection(notes: $goal.notes)
                EditDetailsSection(priority: $goal.priority, dueDate: $goal.dueDate)
            }
            .navigationTitle("Edit Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct TaskEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var task: Task

    var body: some View {
        NavigationStack {
            Form {
                EditTitleSection(title: $task.title)
                EditNotesSection(notes: $task.notes)
                Section("Status") {
                    Toggle("Completed", isOn: $task.isCompleted)
                }
                EditDetailsSection(priority: $task.priority, dueDate: $task.dueDate)
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}