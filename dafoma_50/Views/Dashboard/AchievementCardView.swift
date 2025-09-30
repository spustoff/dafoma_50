//
//  AchievementCardView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct AchievementCardView: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon
            Image(systemName: achievement.iconName)
                .font(.system(size: 32))
                .foregroundColor(AppTheme.yellow)
                .shadow(
                    color: AppTheme.yellow.opacity(0.3),
                    radius: 8,
                    x: 0,
                    y: 4
                )
            
            // Title
            Text(achievement.title)
                .font(AppTheme.callout)
                .fontWeight(.semibold)
                .foregroundColor(AppTheme.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            // Points reward
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(AppTheme.yellow)
                    .font(.caption)
                
                Text("+\(achievement.pointsReward)")
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.secondaryText)
            }
            
            // Category badge
            Text(achievement.category.rawValue)
                .font(AppTheme.caption)
                .foregroundColor(AppTheme.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                        .fill(AppTheme.primaryRed)
                )
        }
        .padding(16)
        .frame(width: 140, height: 160)
        .glassmorphism()
    }
}

struct AchievementsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var achievementService = AchievementService.shared
    @State private var selectedCategory: AchievementCategory?
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        // Category filter
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                FilterChip(
                                    title: "All",
                                    isSelected: selectedCategory == nil,
                                    color: AppTheme.yellow
                                ) {
                                    selectedCategory = nil
                                }
                                
                                ForEach(AchievementCategory.allCases, id: \.self) { category in
                                    FilterChip(
                                        title: category.rawValue,
                                        isSelected: selectedCategory == category,
                                        color: AppTheme.yellow
                                    ) {
                                        selectedCategory = selectedCategory == category ? nil : category
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Unlocked achievements
                        if !unlockedAchievements.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Text("Unlocked")
                                        .font(AppTheme.title3)
                                        .foregroundColor(AppTheme.primaryText)
                                    
                                    Spacer()
                                    
                                    Text("(\(unlockedAchievements.count))")
                                        .font(AppTheme.callout)
                                        .foregroundColor(AppTheme.secondaryText)
                                }
                                .padding(.horizontal, 20)
                                
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                                    ForEach(unlockedAchievements) { achievement in
                                        AchievementCardView(achievement: achievement)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        
                        // Locked achievements
                        if !lockedAchievements.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Text("Locked")
                                        .font(AppTheme.title3)
                                        .foregroundColor(AppTheme.primaryText)
                                    
                                    Spacer()
                                    
                                    Text("(\(lockedAchievements.count))")
                                        .font(AppTheme.callout)
                                        .foregroundColor(AppTheme.secondaryText)
                                }
                                .padding(.horizontal, 20)
                                
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                                    ForEach(lockedAchievements) { achievement in
                                        LockedAchievementCardView(achievement: achievement)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(AppTheme.yellow)
                }
            }
        }
    }
    
    private var unlockedAchievements: [Achievement] {
        let unlocked = achievementService.getUnlockedAchievements()
        
        if let category = selectedCategory {
            return unlocked.filter { $0.category == category }
        }
        return unlocked
    }
    
    private var lockedAchievements: [Achievement] {
        let locked = achievementService.getLockedAchievements()
        
        if let category = selectedCategory {
            return locked.filter { $0.category == category }
        }
        return locked
    }
}

struct LockedAchievementCardView: View {
    let achievement: Achievement
    @StateObject private var achievementService = AchievementService.shared
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon (grayed out)
            Image(systemName: achievement.iconName)
                .font(.system(size: 32))
                .foregroundColor(AppTheme.secondaryText.opacity(0.5))
            
            // Title
            Text(achievement.title)
                .font(AppTheme.callout)
                .fontWeight(.semibold)
                .foregroundColor(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            // Progress bar
            let progress = achievementService.getAchievementProgress(achievement: achievement)
            
            VStack(spacing: 4) {
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: AppTheme.yellow))
                    .scaleEffect(x: 1, y: 0.8, anchor: .center)
                
                Text("\(Int(progress * 100))%")
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.secondaryText)
            }
            
            // Points reward
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(AppTheme.secondaryText.opacity(0.5))
                    .font(.caption)
                
                Text("+\(achievement.pointsReward)")
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.secondaryText)
            }
        }
        .padding(16)
        .frame(width: 140, height: 160)
        .glassmorphism()
        .opacity(0.7)
    }
}

#Preview {
    AchievementCardView(
        achievement: Achievement(
            title: "First Steps",
            description: "Complete your first task",
            iconName: "checkmark.circle.fill",
            pointsReward: 50,
            category: .tasks,
            requirement: AchievementRequirement(type: .tasksCompleted, value: 1)
        )
    )
    .padding()
    .background(AppTheme.backgroundGradient)
}
