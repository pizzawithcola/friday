//
//  ContentView.swift
//  Friday
//
//  Created by Jamie on 12/27/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Workspace.createdDate, order: .reverse) private var workspaces: [Workspace]
    @State private var editingWorkspace: Workspace?

    private let columns = [
        GridItem(.adaptive(minimum: 320), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                if workspaces.isEmpty {
                    emptyStateView
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(workspaces) { workspace in
                            WorkspaceCardView(workspace: workspace)
                                .contextMenu {
                                    Button {
                                        editingWorkspace = workspace
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    Button(role: .destructive) {
                                        deleteWorkspace(workspace)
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
            .navigationTitle("Workspaces")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: addWorkspace) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $editingWorkspace) { workspace in
                WorkspaceEditSheet(workspace: workspace)
                    .presentationDetents([.medium])
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 48))
                .foregroundColor(.secondary.opacity(0.5))
            Text("No Workspaces")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            Text("Tap + to create your first workspace")
                .font(.subheadline)
                .foregroundColor(.secondary.opacity(0.7))
            Button(action: addWorkspace) {
                Label("Create Workspace", systemImage: "plus")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
    }

    private func addWorkspace() {
        withAnimation {
            let newWorkspace = Workspace(name: "New Workspace")
            modelContext.insert(newWorkspace)
        }
    }

    private func deleteWorkspace(_ workspace: Workspace) {
        withAnimation {
            modelContext.delete(workspace)
        }
    }
}

// MARK: - Workspace Card

struct WorkspaceCardView: View {
    var workspace: Workspace

    var body: some View {
        let stats = workspace.stats

        NavigationLink(destination: WorkspaceDetailView(workspace: workspace)) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(workspace.name)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        if let notes = workspace.notes, !notes.isEmpty {
                            Text(notes)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.5))
                }

                // Progress Bar
                if stats.totalTasks > 0 {
                    ProgressBar(
                        completionRate: stats.completionRate,
                        completedText: "\(stats.completedTasks)",
                        totalText: "\(stats.totalTasks)",
                        height: 8
                    )
                }

                // Stats Row
                HStack(spacing: 16) {
                    StatTag(icon: "target", value: "\(stats.goalsCount)", label: "Goals", color: .blue)
                    StatTag(icon: "checklist", value: "\(stats.totalTasks)", label: "Tasks", color: .indigo)
                    StatTag(icon: "clock", value: shortDateString(stats.nearestDueDate), label: "Due", color: .orange)
                }

                // Alerts
                if stats.overdueTasks > 0 || stats.highPriorityTasks > 0 || stats.nearestDueDate != nil {
                    Divider()
                    HStack(spacing: 12) {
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
                        Spacer()
                        if let due = stats.nearestDueDate {
                            Text(due, style: .date)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .padding(16)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Edit Sheet

struct WorkspaceEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var workspace: Workspace

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Name", text: $workspace.name)
                }
                EditNotesSection(notes: $workspace.notes)
            }
            .navigationTitle("Edit Workspace")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Workspace.self, Goal.self, Task.self], inMemory: true)
}
