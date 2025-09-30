//
//  DashboardView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @StateObject private var dataManager = DataManager.shared
    @StateObject private var achievementService = AchievementService.shared
    @State private var showingCreateTask = false
    @State private var showingAchievements = false
    @State private var quickTaskTitle = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        // Header
                        headerSection
                        
                        // Quick stats
                        quickStatsSection
                        
                        // Today's tasks
                        todayTasksSection
                        
                        // Recent projects
                        recentProjectsSection
                        
                        // Upcoming deadlines
                        upcomingDeadlinesSection
                        
                        // Weekly progress
                        weeklyProgressSection
                        
                        // Recent achievements
                        if !viewModel.recentAchievements.isEmpty {
                            recentAchievementsSection
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
                .refreshable {
                    viewModel.refreshData()
                }
                
                // Loading overlay
                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.yellow))
                }
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateTask = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(AppTheme.yellow)
                            .font(.title2)
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingAchievements = true }) {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(AppTheme.yellow)
                            .font(.title2)
                    }
                }
            }
        }
        .sheet(isPresented: $showingCreateTask) {
            CreateTaskView()
        }
        .sheet(isPresented: $showingAchievements) {
            AchievementsView()
        }
        .alert("New Achievement!", isPresented: .constant(!achievementService.newlyUnlockedAchievements.isEmpty)) {
            Button("Awesome!") {
                achievementService.clearNewlyUnlockedAchievements()
            }
        } message: {
            if let achievement = achievementService.newlyUnlockedAchievements.first {
                Text("You've unlocked: \(achievement.title)!")
            }
        }
        .onAppear {
            viewModel.refreshData()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greetingText)
                        .font(AppTheme.title2)
                        .foregroundColor(AppTheme.primaryText)
                    
                    Text("TaskSphere User")
                        .font(AppTheme.headline)
                        .foregroundColor(AppTheme.yellow)
                }
                
                Spacer()
                
                // User level and points
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(AppTheme.yellow)
                            .font(.caption)
                        
                        Text("Level \(dataManager.currentLevel)")
                            .font(AppTheme.callout)
                            .foregroundColor(AppTheme.primaryText)
                    }
                    
                    Text("\(dataManager.totalPoints) pts")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
            }
            
        }
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
            StatCard(
                title: "Today's Tasks",
                value: "\(viewModel.productivityStats.tasksCompletedToday)",
                icon: "checkmark.circle.fill",
                color: AppTheme.successGreen
            )
            
            StatCard(
                title: "This Week",
                value: "\(viewModel.productivityStats.tasksCompletedThisWeek)",
                icon: "calendar.circle.fill",
                color: AppTheme.yellow
            )
            
            StatCard(
                title: "Active Projects",
                value: "\(viewModel.productivityStats.activeProjects)",
                icon: "folder.fill",
                color: AppTheme.primaryRed
            )
            
            StatCard(
                title: "Streak Days",
                value: "\(viewModel.productivityStats.streakDays)",
                icon: "flame.fill",
                color: AppTheme.warningOrange
            )
        }
    }
    
    // MARK: - Today's Tasks Section
    private var todayTasksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Today's Tasks", count: viewModel.todayTasks.count)
            
            if viewModel.todayTasks.isEmpty {
                EmptyStateView(
                    icon: "checkmark.circle",
                    title: "No tasks for today",
                    subtitle: "Create a task to get started"
                )
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.todayTasks) { task in
                        TaskRowView(task: task) {
                            viewModel.completeTask(task)
                        }
                    }
                }
            }
            
            // Quick add task
            HStack {
                TextField("Quick add task...", text: $quickTaskTitle)
                    .textFieldStyle(GlassTextFieldStyle())
                
                Button("Add") {
                    if !quickTaskTitle.isEmpty {
                        viewModel.createQuickTask(title: quickTaskTitle)
                        quickTaskTitle = ""
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(quickTaskTitle.isEmpty)
            }
        }
    }
    
    // MARK: - Recent Projects Section
    private var recentProjectsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Recent Projects", count: viewModel.recentProjects.count)
            
            if viewModel.recentProjects.isEmpty {
                EmptyStateView(
                    icon: "folder",
                    title: "No projects yet",
                    subtitle: "Create your first project"
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 16) {
                        ForEach(viewModel.recentProjects) { project in
                            ProjectCardView(project: project)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.horizontal, -20)
            }
        }
    }
    
    // MARK: - Upcoming Deadlines Section
    private var upcomingDeadlinesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Upcoming Deadlines", count: viewModel.upcomingDeadlines.count)
            
            if viewModel.upcomingDeadlines.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No upcoming deadlines",
                    subtitle: "You're all caught up!"
                )
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.upcomingDeadlines.prefix(5)) { task in
                        DeadlineRowView(task: task)
                    }
                }
            }
        }
    }
    
    // MARK: - Weekly Progress Section
    private var weeklyProgressSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Weekly Progress", count: nil)
            
            WeeklyProgressChart(data: viewModel.getWeeklyProgress())
        }
    }
    
    // MARK: - Recent Achievements Section
    private var recentAchievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Recent Achievements", count: viewModel.recentAchievements.count)
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(viewModel.recentAchievements) { achievement in
                        AchievementCardView(achievement: achievement)
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.horizontal, -20)
        }
    }
    
    // MARK: - Helper Properties
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        default:
            return "Good Evening"
        }
    }
}

// MARK: - Supporting Views
struct SectionHeader: View {
    let title: String
    let count: Int?
    
    var body: some View {
        HStack {
            Text(title)
                .font(AppTheme.title3)
                .foregroundColor(AppTheme.primaryText)
            
            if let count = count {
                Text("(\(count))")
                    .font(AppTheme.callout)
                    .foregroundColor(AppTheme.secondaryText)
            }
            
            Spacer()
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(AppTheme.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.primaryText)
                
                Text(title)
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.secondaryText)
            }
        }
        .padding(16)
        .glassmorphism()
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(AppTheme.secondaryText)
            
            Text(title)
                .font(AppTheme.callout)
                .foregroundColor(AppTheme.primaryText)
            
            Text(subtitle)
                .font(AppTheme.caption)
                .foregroundColor(AppTheme.secondaryText)
        }
        .padding(40)
        .glassmorphism()
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.callout)
            .foregroundColor(AppTheme.yellow)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                    .stroke(AppTheme.yellow, lineWidth: 1)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                            .fill(AppTheme.yellow.opacity(0.1))
                    )
                    .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    DashboardView()
}
