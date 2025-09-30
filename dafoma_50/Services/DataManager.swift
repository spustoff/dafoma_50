//
//  DataManager.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation
import Combine

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var tasks: [TaskItem] = []
    @Published var projects: [Project] = []
    @Published var teams: [Team] = []
    @Published var analytics: Analytics = Analytics()
    @Published var totalPoints: Int = 0
    @Published var currentLevel: Int = 1
    @Published var completedTasks: Int = 0
    
    private let userDefaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    // Keys for UserDefaults
    private enum Keys {
        static let tasks = "tasks"
        static let projects = "projects"
        static let teams = "teams"
        static let analytics = "analytics"
        static let totalPoints = "totalPoints"
        static let currentLevel = "currentLevel"
        static let completedTasks = "completedTasks"
    }
    
    private init() {
        loadData()
        setupSampleData()
    }
    
    // MARK: - Data Persistence
    private func loadData() {
        loadTasks()
        loadProjects()
        loadTeams()
        loadAnalytics()
        loadUserStats()
    }
    
    func saveData() {
        saveTasks()
        saveProjects()
        saveTeams()
        saveAnalytics()
        saveUserStats()
    }
    
    private func loadUserStats() {
        totalPoints = userDefaults.integer(forKey: Keys.totalPoints)
        currentLevel = userDefaults.integer(forKey: Keys.currentLevel)
        completedTasks = userDefaults.integer(forKey: Keys.completedTasks)
        
        // Set defaults if first time
        if currentLevel == 0 {
            currentLevel = 1
        }
    }
    
    private func saveUserStats() {
        userDefaults.set(totalPoints, forKey: Keys.totalPoints)
        userDefaults.set(currentLevel, forKey: Keys.currentLevel)
        userDefaults.set(completedTasks, forKey: Keys.completedTasks)
    }
    
    private func loadTasks() {
        if let data = userDefaults.data(forKey: Keys.tasks),
           let tasks = try? decoder.decode([TaskItem].self, from: data) {
            self.tasks = tasks
        }
    }
    
    private func saveTasks() {
        if let data = try? encoder.encode(tasks) {
            userDefaults.set(data, forKey: Keys.tasks)
        }
    }
    
    private func loadProjects() {
        if let data = userDefaults.data(forKey: Keys.projects),
           let projects = try? decoder.decode([Project].self, from: data) {
            self.projects = projects
        }
    }
    
    private func saveProjects() {
        if let data = try? encoder.encode(projects) {
            userDefaults.set(data, forKey: Keys.projects)
        }
    }
    
    private func loadTeams() {
        if let data = userDefaults.data(forKey: Keys.teams),
           let teams = try? decoder.decode([Team].self, from: data) {
            self.teams = teams
        }
    }
    
    private func saveTeams() {
        if let data = try? encoder.encode(teams) {
            userDefaults.set(data, forKey: Keys.teams)
        }
    }
    
    private func loadAnalytics() {
        if let data = userDefaults.data(forKey: Keys.analytics),
           let analytics = try? decoder.decode(Analytics.self, from: data) {
            self.analytics = analytics
        } else {
            self.analytics = Analytics()
        }
    }
    
    private func saveAnalytics() {
        if let data = try? encoder.encode(analytics) {
            userDefaults.set(data, forKey: Keys.analytics)
        }
    }
    
    // MARK: - User Stats Management
    func addPoints(_ points: Int) {
        totalPoints += points
        updateLevel()
        saveData()
    }
    
    private func updateLevel() {
        currentLevel = max(1, totalPoints / 100 + 1)
    }
    
    // MARK: - Task Management
    func addTask(_ task: TaskItem) {
        tasks.append(task)
        
        // Add task to project if specified
        if let projectId = task.projectId,
           let projectIndex = projects.firstIndex(where: { $0.id == projectId }) {
            projects[projectIndex].tasks.append(task.id)
        }
        
        saveData()
    }
    
    func updateTask(_ task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            let oldTask = tasks[index]
            tasks[index] = task
            
            // Update analytics if task was completed
            if oldTask.status != .completed && task.status == .completed {
                updateAnalyticsForTaskCompletion(task)
            }
            
            saveData()
        }
    }
    
    func deleteTask(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        
        // Remove from project
        if let projectId = task.projectId,
           let projectIndex = projects.firstIndex(where: { $0.id == projectId }) {
            projects[projectIndex].tasks.removeAll { $0 == task.id }
        }
        
        saveData()
    }
    
    func getTasks(for projectId: UUID) -> [TaskItem] {
        return tasks.filter { $0.projectId == projectId }
    }
    
    func getAllTasks() -> [TaskItem] {
        return tasks
    }
    
    // MARK: - Project Management
    func addProject(_ project: Project) {
        projects.append(project)
        saveData()
    }
    
    func updateProject(_ project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
            saveData()
        }
    }
    
    func deleteProject(_ project: Project) {
        // Delete all tasks in the project
        tasks.removeAll { $0.projectId == project.id }
        
        // Remove project from teams
        for teamIndex in teams.indices {
            teams[teamIndex].projects.removeAll { $0 == project.id }
        }
        
        projects.removeAll { $0.id == project.id }
        saveData()
    }
    
    func getAllProjects() -> [Project] {
        return projects
    }
    
    // MARK: - Team Management
    func addTeam(_ team: Team) {
        teams.append(team)
        saveData()
    }
    
    func updateTeam(_ team: Team) {
        if let index = teams.firstIndex(where: { $0.id == team.id }) {
            teams[index] = team
            saveData()
        }
    }
    
    func deleteTeam(_ team: Team) {
        teams.removeAll { $0.id == team.id }
        saveData()
    }
    
    func getAllTeams() -> [Team] {
        return teams
    }
    
    // MARK: - Analytics
    private func updateAnalyticsForTaskCompletion(_ task: TaskItem) {
        let today = Date()
        let calendar = Calendar.current
        
        // Update daily stats
        if let todayStatsIndex = analytics.dailyStats.firstIndex(where: { 
            calendar.isDate($0.date, inSameDayAs: today) 
        }) {
            analytics.dailyStats[todayStatsIndex].tasksCompleted += 1
            analytics.dailyStats[todayStatsIndex].pointsEarned += task.points
        } else {
            var newDayStats = DailyStats(date: today)
            newDayStats.tasksCompleted = 1
            newDayStats.pointsEarned = task.points
            analytics.dailyStats.append(newDayStats)
        }
        
        // Update user stats
        addPoints(task.points)
        completedTasks += 1
        
        saveData()
    }
    
    func getAnalytics() -> Analytics {
        return analytics
    }
    
    // MARK: - Sample Data
    private func setupSampleData() {
        guard tasks.isEmpty else { return }
        
        // Create sample team
        let sampleTeam = Team(name: "My Team", description: "Personal workspace", ownerId: UUID())
        addTeam(sampleTeam)
        
        // Create sample project
        let sampleProject = Project(name: "TaskSphere Mobile App", description: "iOS app for task management", ownerId: UUID(), teamId: sampleTeam.id)
        addProject(sampleProject)
        
        // Create sample tasks
        let task1 = TaskItem(title: "Design Dashboard", description: "Create a beautiful dashboard with glassmorphism design", creatorId: UUID(), projectId: sampleProject.id)
        let task2 = TaskItem(title: "Implement Task Management", description: "Add task creation and management functionality", creatorId: UUID(), projectId: sampleProject.id)
        
        addTask(task1)
        addTask(task2)
    }
}
