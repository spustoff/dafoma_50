//
//  AchievementService.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation
import Combine

class AchievementService: ObservableObject {
    static let shared = AchievementService()
    
    @Published var availableAchievements: [Achievement] = []
    @Published var newlyUnlockedAchievements: [Achievement] = []
    
    private let dataManager = DataManager.shared
    
    private init() {
        setupAchievements()
    }
    
    // MARK: - Achievement Setup
    private func setupAchievements() {
        availableAchievements = [
            // Task Achievements
            Achievement(
                title: "First Steps",
                description: "Complete your first task",
                iconName: "checkmark.circle.fill",
                pointsReward: 50,
                category: .tasks,
                requirement: AchievementRequirement(type: .tasksCompleted, value: 1)
            ),
            Achievement(
                title: "Task Master",
                description: "Complete 10 tasks",
                iconName: "star.fill",
                pointsReward: 100,
                category: .tasks,
                requirement: AchievementRequirement(type: .tasksCompleted, value: 10)
            ),
            Achievement(
                title: "Productivity Champion",
                description: "Complete 50 tasks",
                iconName: "crown.fill",
                pointsReward: 250,
                category: .tasks,
                requirement: AchievementRequirement(type: .tasksCompleted, value: 50)
            ),
            Achievement(
                title: "Task Legend",
                description: "Complete 100 tasks",
                iconName: "trophy.fill",
                pointsReward: 500,
                category: .tasks,
                requirement: AchievementRequirement(type: .tasksCompleted, value: 100)
            ),
            
            // Project Achievements
            Achievement(
                title: "Project Starter",
                description: "Complete your first project",
                iconName: "folder.fill",
                pointsReward: 100,
                category: .projects,
                requirement: AchievementRequirement(type: .projectsCompleted, value: 1)
            ),
            Achievement(
                title: "Project Manager",
                description: "Complete 5 projects",
                iconName: "briefcase.fill",
                pointsReward: 200,
                category: .projects,
                requirement: AchievementRequirement(type: .projectsCompleted, value: 5)
            ),
            Achievement(
                title: "Project Expert",
                description: "Complete 10 projects",
                iconName: "building.2.fill",
                pointsReward: 400,
                category: .projects,
                requirement: AchievementRequirement(type: .projectsCompleted, value: 10)
            ),
            
            // Streak Achievements
            Achievement(
                title: "Consistent Worker",
                description: "Maintain a 7-day streak",
                iconName: "flame.fill",
                pointsReward: 150,
                category: .streaks,
                requirement: AchievementRequirement(type: .streakDays, value: 7)
            ),
            Achievement(
                title: "Dedication Master",
                description: "Maintain a 30-day streak",
                iconName: "bolt.fill",
                pointsReward: 300,
                category: .streaks,
                requirement: AchievementRequirement(type: .streakDays, value: 30)
            ),
            Achievement(
                title: "Unstoppable Force",
                description: "Maintain a 100-day streak",
                iconName: "infinity",
                pointsReward: 1000,
                category: .streaks,
                requirement: AchievementRequirement(type: .streakDays, value: 100)
            ),
            
            // Productivity Achievements
            Achievement(
                title: "Hard Worker",
                description: "Work for 40 hours total",
                iconName: "clock.fill",
                pointsReward: 200,
                category: .productivity,
                requirement: AchievementRequirement(type: .hoursWorked, value: 40)
            ),
            Achievement(
                title: "Workaholic",
                description: "Work for 100 hours total",
                iconName: "desktopcomputer",
                pointsReward: 400,
                category: .productivity,
                requirement: AchievementRequirement(type: .hoursWorked, value: 100)
            ),
            
            // Collaboration Achievements
            Achievement(
                title: "Team Player",
                description: "Join your first team",
                iconName: "person.3.fill",
                pointsReward: 75,
                category: .collaboration,
                requirement: AchievementRequirement(type: .teamsJoined, value: 1)
            ),
            Achievement(
                title: "Social Butterfly",
                description: "Join 3 teams",
                iconName: "heart.fill",
                pointsReward: 150,
                category: .collaboration,
                requirement: AchievementRequirement(type: .teamsJoined, value: 3)
            ),
            
            // Points Achievements
            Achievement(
                title: "Point Collector",
                description: "Earn 1000 points",
                iconName: "dollarsign.circle.fill",
                pointsReward: 100,
                category: .productivity,
                requirement: AchievementRequirement(type: .pointsEarned, value: 1000)
            ),
            Achievement(
                title: "Point Master",
                description: "Earn 5000 points",
                iconName: "banknote.fill",
                pointsReward: 250,
                category: .productivity,
                requirement: AchievementRequirement(type: .pointsEarned, value: 5000)
            ),
            Achievement(
                title: "Point Legend",
                description: "Earn 10000 points",
                iconName: "diamond.fill",
                pointsReward: 500,
                category: .productivity,
                requirement: AchievementRequirement(type: .pointsEarned, value: 10000)
            )
        ]
    }
    
    // MARK: - Achievement Checking
    func checkAchievements() {
        let analytics = dataManager.getAnalytics()
        
        newlyUnlockedAchievements.removeAll()
        
        for achievement in availableAchievements {
            // Skip if already unlocked
            if achievement.isUnlocked { continue }
            
            let isUnlocked = checkRequirement(achievement.requirement, analytics: analytics)
            
            if isUnlocked {
                unlockAchievement(achievement)
            }
        }
    }
    
    private func checkRequirement(_ requirement: AchievementRequirement, analytics: Analytics) -> Bool {
        switch requirement.type {
        case .tasksCompleted:
            return dataManager.completedTasks >= requirement.value
        case .projectsCompleted:
            return dataManager.getAllProjects().filter { $0.status == .completed }.count >= requirement.value
        case .streakDays:
            return analytics.streakDays >= requirement.value
        case .hoursWorked:
            return Int(analytics.totalWorkHours) >= requirement.value
        case .pointsEarned:
            return dataManager.totalPoints >= requirement.value
        case .teamsJoined:
            return dataManager.getAllTeams().count >= requirement.value
        }
    }
    
    private func unlockAchievement(_ achievement: Achievement) {
        // Update achievement with unlock date
        var unlockedAchievement = achievement
        unlockedAchievement = Achievement(
            title: achievement.title,
            description: achievement.description,
            iconName: achievement.iconName,
            pointsReward: achievement.pointsReward,
            category: achievement.category,
            requirement: achievement.requirement
        )
        
        // Update in available achievements
        if let index = availableAchievements.firstIndex(where: { $0.id == achievement.id }) {
            availableAchievements[index] = unlockedAchievement
        }
        
        // Add to analytics
        dataManager.analytics.addAchievement(unlockedAchievement)
        
        // Award points
        dataManager.addPoints(achievement.pointsReward)
        
        // Add to newly unlocked for UI notification
        newlyUnlockedAchievements.append(unlockedAchievement)
        
        dataManager.saveData()
    }
    
    // MARK: - Achievement Queries
    func getUnlockedAchievements() -> [Achievement] {
        let analytics = dataManager.getAnalytics()
        return analytics.achievements
    }
    
    func getLockedAchievements() -> [Achievement] {
        let unlockedIds = getUnlockedAchievements().map { $0.id }
        return availableAchievements.filter { !unlockedIds.contains($0.id) }
    }
    
    func getAchievementProgress(achievement: Achievement) -> Double {
        let analytics = dataManager.getAnalytics()
        
        let currentValue: Int
        
        switch achievement.requirement.type {
        case .tasksCompleted:
            currentValue = dataManager.completedTasks
        case .projectsCompleted:
            currentValue = dataManager.getAllProjects().filter { $0.status == .completed }.count
        case .streakDays:
            currentValue = analytics.streakDays
        case .hoursWorked:
            currentValue = Int(analytics.totalWorkHours)
        case .pointsEarned:
            currentValue = dataManager.totalPoints
        case .teamsJoined:
            currentValue = dataManager.getAllTeams().count
        }
        
        return min(Double(currentValue) / Double(achievement.requirement.value), 1.0)
    }
    
    func clearNewlyUnlockedAchievements() {
        newlyUnlockedAchievements.removeAll()
    }
}
