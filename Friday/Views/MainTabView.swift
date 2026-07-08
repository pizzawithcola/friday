//
//  MainTabView.swift
//  Friday
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            // Tab 1: To-do
            PlaceholderView(
                title: "To-do",
                systemImage: "checklist",
                description: "All your tasks across workspaces will appear here."
            )
                .tabItem {
                    Label("To-do", systemImage: "checklist")
                }

            // Tab 2: Project
            ContentView()
                .tabItem {
                    Label("Project", systemImage: "folder.fill")
                }

            // Tab 3: Friday
            PlaceholderView(
                title: "Friday",
                systemImage: "sparkles",
                description: "Quick capture and today's focus will live here."
            )
                .tabItem {
                    Label("Friday", systemImage: "sparkles")
                }

            // Tab 4: Calendar
            PlaceholderView(
                title: "Calendar",
                systemImage: "calendar",
                description: "Your tasks arranged by date will appear here."
            )
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }

            // Tab 5: Statistics
            PlaceholderView(
                title: "Statistics",
                systemImage: "chart.bar.fill",
                description: "Progress charts and analytics will live here."
            )
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
        }
    }
}

// MARK: - Placeholder Views

struct PlaceholderView: View {
    let title: String
    let systemImage: String
    let description: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                title,
                systemImage: systemImage,
                description: Text(description)
            )
            .navigationTitle(title)
        }
    }
}
