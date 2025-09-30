//
//  DashboardViewModel.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation
import Combine

class DashboardViewModel: ObservableObject {
    @Published var todayTasks: [TaskItem] = []
    @Published var recentProjects: [Project] = []
    @Published var upcomingDeadlines: [TaskItem] = []
    @Published var productivityStats: ProductivityStats = ProductivityStats()
    @Published var recentAchievements: [Achievement] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let dataManager = DataManager.shared
    private let achievementService = AchievementService.shared
    private var cancellables = Set<AnyCancellable>()
    
    struct ProductivityStats {
        var tasksCompletedToday: Int = 0
        var tasksCompletedThisWeek: Int = 0
        var totalPoints: Int = 0
        var currentLevel: Int = 1
        var streakDays: Int = 0
        var hoursWorkedToday: Double = 0.0
        var completionRate: Double = 0.0
        var activeProjects: Int = 0
    }
    
    init() {
        setupBindings()
        loadDashboardData()
    }
    
    private func setupBindings() {
        // Listen to data changes
        dataManager.$totalPoints
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.loadDashboardData()
            }
            .store(in: &cancellables)
        
        // Listen to data manager changes
        Publishers.CombineLatest3(dataManager.$tasks, dataManager.$projects, dataManager.$analytics)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _, _, _ in
                self?.loadDashboardData()
            }
            .store(in: &cancellables)
        
        // Listen to achievement service changes
        achievementService.$newlyUnlockedAchievements
            .receive(on: DispatchQueue.main)
            .sink { [weak self] achievements in
                if !achievements.isEmpty {
                    self?.loadRecentAchievements()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    func loadDashboardData() {
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.loadTodayTasks()
            self.loadRecentProjects()
            self.loadUpcomingDeadlines()
            self.loadProductivityStats()
            self.loadRecentAchievements()
            self.isLoading = false
        }
    }
    
    private func loadTodayTasks() {
        let allTasks = dataManager.getAllTasks()
        let today = Date()
        let calendar = Calendar.current
        
        todayTasks = allTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return calendar.isDate(dueDate, inSameDayAs: today)
        }.sorted { $0.priority.points > $1.priority.points }
    }
    
    private func loadRecentProjects() {
        let allProjects = dataManager.getAllProjects()
        recentProjects = allProjects
            .filter { $0.status == .active || $0.status == .planning }
            .sorted { $0.createdDate > $1.createdDate }
        
        recentProjects = Array(recentProjects.prefix(5))
    }
    
    private func loadUpcomingDeadlines() {
        let allTasks = dataManager.getAllTasks()
        let nextWeek = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date()) ?? Date()
        
        upcomingDeadlines = allTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate <= nextWeek && dueDate >= Date() && task.status != .completed
        }.sorted { task1, task2 in
            guard let date1 = task1.dueDate, let date2 = task2.dueDate else { return false }
            return date1 < date2
        }
        
        upcomingDeadlines = Array(upcomingDeadlines.prefix(10))
    }
    
    private func loadProductivityStats() {
        let allTasks = dataManager.getAllTasks()
        let allProjects = dataManager.getAllProjects()
        let analytics = dataManager.getAnalytics()
        
        let today = Date()
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        
        // Tasks completed today
        let tasksCompletedToday = allTasks.filter { task in
            guard let completedDate = task.completedDate else { return false }
            return calendar.isDate(completedDate, inSameDayAs: today)
        }.count
        
        // Tasks completed this week
        let tasksCompletedThisWeek = allTasks.filter { task in
            guard let completedDate = task.completedDate else { return false }
            return completedDate >= weekStart
        }.count
        
        // Active projects
        let activeProjects = allProjects.filter { $0.status == .active }.count
        
        // Completion rate
        let totalTasks = allTasks.count
        let completedTasks = allTasks.filter { $0.status == .completed }.count
        let completionRate = totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) * 100 : 0.0
        
        // Hours worked today
        let hoursWorkedToday = analytics.dailyStats.first { 
            calendar.isDate($0.date, inSameDayAs: today) 
        }?.hoursWorked ?? 0.0
        
        productivityStats = ProductivityStats(
            tasksCompletedToday: tasksCompletedToday,
            tasksCompletedThisWeek: tasksCompletedThisWeek,
            totalPoints: dataManager.totalPoints,
            currentLevel: dataManager.currentLevel,
            streakDays: analytics.streakDays,
            hoursWorkedToday: hoursWorkedToday,
            completionRate: completionRate,
            activeProjects: activeProjects
        )
    }
    
    private func loadRecentAchievements() {
        let unlockedAchievements = achievementService.getUnlockedAchievements()
        recentAchievements = Array(unlockedAchievements.suffix(3))
    }
    
    // MARK: - Quick Actions
    func createQuickTask(title: String) {
        let task = TaskItem(title: title, description: "", creatorId: UUID())
        dataManager.addTask(task)
        
        // Refresh today's tasks
        loadTodayTasks()
        
        // Check for achievements
        achievementService.checkAchievements()
    }
    
    func completeTask(_ task: TaskItem) {
        var updatedTask = task
        updatedTask.complete()
        dataManager.updateTask(updatedTask)
        
        // Refresh dashboard data
        loadDashboardData()
        
        // Check for achievements
        achievementService.checkAchievements()
    }
    
    func markTaskInProgress(_ task: TaskItem) {
        var updatedTask = task
        updatedTask.status = .inProgress
        dataManager.updateTask(updatedTask)
        
        // Refresh today's tasks
        loadTodayTasks()
    }
    
    // MARK: - Analytics Helpers
    func getWeeklyProgress() -> [DailyProgress] {
        let calendar = Calendar.current
        let today = Date()
        var weeklyProgress: [DailyProgress] = []
        
        for i in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            
            let dayTasks = dataManager.getAllTasks().filter { task in
                guard let completedDate = task.completedDate else { return false }
                return calendar.isDate(completedDate, inSameDayAs: date)
            }
            
            let progress = DailyProgress(
                date: date,
                tasksCompleted: dayTasks.count,
                pointsEarned: dayTasks.reduce(0) { $0 + $1.points }
            )
            
            weeklyProgress.append(progress)
        }
        
        return weeklyProgress.reversed()
    }
    
    func getProjectProgress() -> [ProjectProgress] {
        let allProjects = dataManager.getAllProjects()
        
        return allProjects.map { project in
            let projectTasks = dataManager.getTasks(for: project.id)
            let completedTasks = projectTasks.filter { $0.status == .completed }.count
            let totalTasks = projectTasks.count
            let progress = totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) * 100 : 0.0
            
            return ProjectProgress(
                project: project,
                progress: progress,
                totalTasks: totalTasks,
                completedTasks: completedTasks
            )
        }
    }
    
    // MARK: - Utility Methods
    func refreshData() {
        loadDashboardData()
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Helper Structs
    struct DailyProgress {
        let date: Date
        let tasksCompleted: Int
        let pointsEarned: Int
    }
    
    struct ProjectProgress {
        let project: Project
        let progress: Double
        let totalTasks: Int
        let completedTasks: Int
    }
}
