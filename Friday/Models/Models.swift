import Foundation
import SwiftData

// Priority levels
enum TaskPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"

    var displayName: String {
        switch self {
        case .low:    return "Low"
        case .medium: return "Medium"
        case .high:   return "High"
        case .urgent: return "Urgent"
        }
    }
}

// Task - supports recursive sub-tasks
@Model
final class Task {
    var id: UUID = UUID()
    var title: String
    var notes: String?
    var isCompleted: Bool = false
    var createdDate: Date = Date()
    var dueDate: Date?
    var priority: TaskPriority = TaskPriority.medium

    @Relationship(deleteRule: .cascade, inverse: \Task.parentTask)
    var subTasks: [Task] = []
    var parentTask: Task?

    init(title: String, notes: String? = nil, dueDate: Date? = nil, priority: TaskPriority = .medium) {
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.priority = priority
    }
}

extension Task {
    /// Recursively accumulates statistics from this task and all sub-tasks.
    func accumulateStats(total: inout Int, completed: inout Int,
                         highPriority: inout Int, overdue: inout Int,
                         nearestDue: inout Date?, now: Date = Date()) {
        total += 1
        if isCompleted { completed += 1 }
        if priority == .high || priority == .urgent { highPriority += 1 }
        if let due = dueDate, due < now, !isCompleted { overdue += 1 }
        if let due = dueDate, nearestDue == nil || due < nearestDue! {
            nearestDue = due
        }
        for sub in subTasks {
            sub.accumulateStats(total: &total, completed: &completed,
                                highPriority: &highPriority, overdue: &overdue,
                                nearestDue: &nearestDue, now: now)
        }
    }
}

// Goal - a milestone
@Model
final class Goal {
    var id: UUID = UUID()
    var title: String
    var notes: String?
    var createdDate: Date = Date()
    var dueDate: Date?
    var priority: TaskPriority = TaskPriority.medium
    @Relationship(deleteRule: .cascade) var tasks: [Task] = []

    init(title: String, notes: String? = nil, dueDate: Date? = nil, priority: TaskPriority = .medium) {
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.priority = priority
    }
}

// Workspace - a large project
@Model
final class Workspace {
    var id: UUID = UUID()
    var name: String
    var notes: String?
    var createdDate: Date = Date()
    @Relationship(deleteRule: .cascade) var goals: [Goal] = []

    init(name: String, notes: String? = nil) {
        self.name = name
        self.notes = notes
    }
}

// Aggregated statistics for a Workspace
struct WorkspaceStats {
    var goalsCount: Int = 0
    var totalTasks: Int = 0
    var completedTasks: Int = 0
    var highPriorityTasks: Int = 0
    var overdueTasks: Int = 0
    var nearestDueDate: Date?
    var completionRate: Double {
        totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) : 0
    }
}

extension Workspace {
    /// Recursively aggregates stats across all Goals → Tasks (including nested sub-tasks).
    var stats: WorkspaceStats {
        var result = WorkspaceStats(goalsCount: goals.count)
        for goal in goals {
            for task in goal.tasks {
                task.accumulateStats(
                    total: &result.totalTasks, completed: &result.completedTasks,
                    highPriority: &result.highPriorityTasks, overdue: &result.overdueTasks,
                    nearestDue: &result.nearestDueDate)
            }
        }
        return result
    }
}

// Aggregated statistics for a Goal
struct GoalStats {
    var totalTasks: Int = 0
    var completedTasks: Int = 0
    var highPriorityTasks: Int = 0
    var overdueTasks: Int = 0
    var nearestDueDate: Date?
    var completionRate: Double {
        totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) : 0
    }
}

extension Goal {
    /// Recursively aggregates stats across all Tasks (including nested sub-tasks).
    var stats: GoalStats {
        var result = GoalStats()
        for task in tasks {
            task.accumulateStats(
                total: &result.totalTasks, completed: &result.completedTasks,
                highPriority: &result.highPriorityTasks, overdue: &result.overdueTasks,
                nearestDue: &result.nearestDueDate)
        }
        return result
    }
}