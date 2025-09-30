//
//  Analytics.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation

struct Analytics: Codable {
    var dailyStats: [DailyStats]
    var weeklyStats: [WeeklyStats]
    var monthlyStats: [MonthlyStats]
    var achievements: [Achievement]
    var productivityScore: Double
    var streakDays: Int
    var totalWorkHours: Double
    
    init() {
        self.dailyStats = []
        self.weeklyStats = []
        self.monthlyStats = []
        self.achievements = []
        self.productivityScore = 0.0
        self.streakDays = 0
        self.totalWorkHours = 0.0
    }
    
    mutating func addDailyStats(_ stats: DailyStats) {
        dailyStats.append(stats)
        updateProductivityScore()
    }
    
    mutating func updateProductivityScore() {
        let recentStats = dailyStats.suffix(7) // Last 7 days
        let totalTasks = recentStats.reduce(0) { $0 + $1.tasksCompleted }
        let totalHours = recentStats.reduce(0) { $0 + $1.hoursWorked }
        
        productivityScore = Double(totalTasks) * 10 + totalHours * 5
    }
    
    mutating func addAchievement(_ achievement: Achievement) {
        if !achievements.contains(where: { $0.id == achievement.id }) {
            achievements.append(achievement)
        }
    }
}

struct DailyStats: Identifiable, Codable {
    let id = UUID()
    let date: Date
    var tasksCompleted: Int
    var tasksCreated: Int
    var hoursWorked: Double
    var pointsEarned: Int
    var projectsWorkedOn: Int
    
    init(date: Date) {
        self.date = date
        self.tasksCompleted = 0
        self.tasksCreated = 0
        self.hoursWorked = 0.0
        self.pointsEarned = 0
        self.projectsWorkedOn = 0
    }
}

struct WeeklyStats: Identifiable, Codable {
    let id = UUID()
    let weekStartDate: Date
    var totalTasksCompleted: Int
    var totalHoursWorked: Double
    var totalPointsEarned: Int
    var averageProductivityScore: Double
    var mostProductiveDay: Date?
    
    init(weekStartDate: Date) {
        self.weekStartDate = weekStartDate
        self.totalTasksCompleted = 0
        self.totalHoursWorked = 0.0
        self.totalPointsEarned = 0
        self.averageProductivityScore = 0.0
    }
}

struct MonthlyStats: Identifiable, Codable {
    let id = UUID()
    let month: Int
    let year: Int
    var totalTasksCompleted: Int
    var totalProjectsCompleted: Int
    var totalHoursWorked: Double
    var totalPointsEarned: Int
    var averageProductivityScore: Double
    var goalsAchieved: Int
    
    init(month: Int, year: Int) {
        self.month = month
        self.year = year
        self.totalTasksCompleted = 0
        self.totalProjectsCompleted = 0
        self.totalHoursWorked = 0.0
        self.totalPointsEarned = 0
        self.averageProductivityScore = 0.0
        self.goalsAchieved = 0
    }
}

struct Achievement: Identifiable, Codable, Hashable {
    let id = UUID()
    let title: String
    let description: String
    let iconName: String
    let pointsReward: Int
    let unlockedDate: Date?
    let category: AchievementCategory
    let requirement: AchievementRequirement
    
    init(title: String, description: String, iconName: String, pointsReward: Int, category: AchievementCategory, requirement: AchievementRequirement) {
        self.title = title
        self.description = description
        self.iconName = iconName
        self.pointsReward = pointsReward
        self.unlockedDate = nil
        self.category = category
        self.requirement = requirement
    }
    
    var isUnlocked: Bool {
        return unlockedDate != nil
    }
}

enum AchievementCategory: String, CaseIterable, Codable {
    case tasks = "Tasks"
    case projects = "Projects"
    case collaboration = "Collaboration"
    case productivity = "Productivity"
    case streaks = "Streaks"
    case learning = "Learning"
}

struct AchievementRequirement: Codable, Hashable {
    let type: RequirementType
    let value: Int
    
    enum RequirementType: String, Codable {
        case tasksCompleted = "tasks_completed"
        case projectsCompleted = "projects_completed"
        case streakDays = "streak_days"
        case hoursWorked = "hours_worked"
        case pointsEarned = "points_earned"
        case teamsJoined = "teams_joined"
    }
}
