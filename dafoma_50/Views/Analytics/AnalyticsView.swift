//
//  AnalyticsView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct AnalyticsView: View {
    @StateObject private var dashboardViewModel = DashboardViewModel()
    @StateObject private var dataManager = DataManager.shared
    @StateObject private var achievementService = AchievementService.shared
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        // Productivity Score
                        productivityScoreSection
                        
                        // Weekly Progress
                        WeeklyProgressChart(data: dashboardViewModel.getWeeklyProgress())
                        
                        // Achievement Progress
                        achievementProgressSection
                        
                        // Statistics Grid
                        statisticsGrid
                        
                        // Level Progress
                        levelProgressSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            dashboardViewModel.refreshData()
        }
    }
    
    private var productivityScoreSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Productivity Score")
                    .font(AppTheme.title3)
                    .foregroundColor(AppTheme.primaryText)
                
                Spacer()
                
                Text("\(Int(dashboardViewModel.productivityStats.completionRate))%")
                    .font(AppTheme.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.yellow)
            }
            
            ProgressView(value: dashboardViewModel.productivityStats.completionRate / 100)
                .progressViewStyle(LinearProgressViewStyle(tint: AppTheme.yellow))
                .scaleEffect(x: 1, y: 2, anchor: .center)
            
            Text("Based on task completion rate and consistency")
                .font(AppTheme.caption)
                .foregroundColor(AppTheme.secondaryText)
        }
        .padding(16)
        .glassmorphism()
    }
    
    private var achievementProgressSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Achievement Progress")
                .font(AppTheme.title3)
                .foregroundColor(AppTheme.primaryText)
            
            let lockedAchievements = achievementService.getLockedAchievements()
            
            ForEach(Array(lockedAchievements.prefix(3))) { achievement in
                AchievementProgressRow(
                    achievement: achievement,
                    progress: achievementService.getAchievementProgress(achievement: achievement)
                )
            }
        }
        .padding(16)
        .glassmorphism()
    }
    
    private var statisticsGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
            StatCard(
                title: "Total Points",
                value: "\(dashboardViewModel.productivityStats.totalPoints)",
                icon: "star.fill",
                color: AppTheme.yellow
            )
            
            StatCard(
                title: "Current Level",
                value: "\(dashboardViewModel.productivityStats.currentLevel)",
                icon: "crown.fill",
                color: AppTheme.primaryRed
            )
            
            StatCard(
                title: "Streak Days",
                value: "\(dashboardViewModel.productivityStats.streakDays)",
                icon: "flame.fill",
                color: AppTheme.warningOrange
            )
            
            StatCard(
                title: "Hours Today",
                value: String(format: "%.1f", dashboardViewModel.productivityStats.hoursWorkedToday),
                icon: "clock.fill",
                color: AppTheme.primaryBlue
            )
        }
    }
    
    private var levelProgressSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Level Progress")
                .font(AppTheme.title3)
                .foregroundColor(AppTheme.primaryText)
            
            let currentLevelPoints = (dataManager.currentLevel - 1) * 100
            let nextLevelPoints = dataManager.currentLevel * 100
            let progress = Double(dataManager.totalPoints - currentLevelPoints) / Double(nextLevelPoints - currentLevelPoints)
            
            VStack(spacing: 8) {
                HStack {
                    Text("Level \(dataManager.currentLevel)")
                        .font(AppTheme.callout)
                        .foregroundColor(AppTheme.primaryText)
                    
                    Spacer()
                    
                    Text("Level \(dataManager.currentLevel + 1)")
                        .font(AppTheme.callout)
                        .foregroundColor(AppTheme.secondaryText)
                }
                
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: AppTheme.yellow))
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                
                Text("\(dataManager.totalPoints - currentLevelPoints)/\(nextLevelPoints - currentLevelPoints) points to next level")
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.secondaryText)
            }
        }
        .padding(16)
        .glassmorphism()
    }
}

struct AchievementProgressRow: View {
    let achievement: Achievement
    let progress: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: achievement.iconName)
                    .foregroundColor(AppTheme.yellow)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(achievement.title)
                        .font(AppTheme.callout)
                        .foregroundColor(AppTheme.primaryText)
                    
                    Text(achievement.description)
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.primaryText)
            }
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: AppTheme.yellow))
                .scaleEffect(x: 1, y: 0.8, anchor: .center)
        }
    }
}

#Preview {
    AnalyticsView()
}
