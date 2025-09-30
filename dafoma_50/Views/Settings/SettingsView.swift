//
//  SettingsView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        // Stats Section
                        statsSection
                        
                        // App Settings
//                        appSettingsSection
                        
                        // Data Actions
                        dataActionsSection
                        
                        // About Section
                        aboutSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Clear All Data", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Clear", role: .destructive) {
                clearAllData()
            }
        } message: {
            Text("Are you sure you want to clear all data? This action cannot be undone.")
        }
    }
    
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // App icon placeholder
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "star.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppTheme.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("TaskSphere Kan")
                        .font(AppTheme.headline)
                        .foregroundColor(AppTheme.primaryText)
                    
                    Text("Personal Workspace")
                        .font(AppTheme.callout)
                        .foregroundColor(AppTheme.secondaryText)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(AppTheme.yellow)
                            .font(.caption)
                        
                        Text("Level \(dataManager.currentLevel) • \(dataManager.totalPoints) points")
                            .font(AppTheme.caption)
                            .foregroundColor(AppTheme.secondaryText)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(dataManager.completedTasks)")
                        .font(AppTheme.title3)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.yellow)
                    
                    Text("Tasks Done")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
            }
        }
        .padding(16)
        .glassmorphism()
    }
    
    private var appSettingsSection: some View {
        VStack(spacing: 0) {
            SettingsRow(
                icon: "bell.fill",
                title: "Notifications",
                subtitle: "Manage your notification preferences"
            ) {
                // Handle notifications settings
            }
            
            Divider()
                .background(AppTheme.glassBorder)
            
            SettingsRow(
                icon: "paintbrush.fill",
                title: "Theme",
                subtitle: "Customize app appearance"
            ) {
                // Handle theme settings
            }
            
            Divider()
                .background(AppTheme.glassBorder)
            
            SettingsRow(
                icon: "icloud.fill",
                title: "Data & Sync",
                subtitle: "Manage your data synchronization"
            ) {
                // Handle data sync settings
            }
        }
        .glassmorphism()
    }
    
    private var dataActionsSection: some View {
        VStack(spacing: 0) {
            SettingsRow(
                icon: "arrow.clockwise.circle.fill",
                title: "Reset Statistics",
                subtitle: "Reset points and achievements"
            ) {
                resetStatistics()
            }
            
            Divider()
                .background(AppTheme.glassBorder)
            
            SettingsRow(
                icon: "trash.fill",
                title: "Clear All Data",
                subtitle: "Delete all tasks, projects and data",
                isDestructive: true
            ) {
                showingDeleteConfirmation = true
            }
        }
        .glassmorphism()
    }
    
    private var aboutSection: some View {
        VStack(spacing: 0) {
            SettingsRow(
                icon: "info.circle.fill",
                title: "About TaskSphere",
                subtitle: "Version 1.0.0"
            ) {
                // Handle about
            }
        }
        .glassmorphism()
    }
    
    // MARK: - Helper Methods
    private func resetStatistics() {
        dataManager.totalPoints = 0
        dataManager.currentLevel = 1
        dataManager.completedTasks = 0
        dataManager.analytics = Analytics()
        dataManager.saveData()
    }
    
    private func clearAllData() {
        // Clear all data
        UserDefaults.standard.removeObject(forKey: "tasks")
        UserDefaults.standard.removeObject(forKey: "projects")
        UserDefaults.standard.removeObject(forKey: "teams")
        UserDefaults.standard.removeObject(forKey: "analytics")
        UserDefaults.standard.removeObject(forKey: "totalPoints")
        UserDefaults.standard.removeObject(forKey: "currentLevel")
        UserDefaults.standard.removeObject(forKey: "completedTasks")
        
        // Reset DataManager
        dataManager.tasks.removeAll()
        dataManager.projects.removeAll()
        dataManager.teams.removeAll()
        dataManager.analytics = Analytics()
        dataManager.totalPoints = 0
        dataManager.currentLevel = 1
        dataManager.completedTasks = 0
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let isDestructive: Bool
    let action: () -> Void
    
    init(icon: String, title: String, subtitle: String, isDestructive: Bool = false, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.isDestructive = isDestructive
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .foregroundColor(isDestructive ? AppTheme.errorRed : AppTheme.yellow)
                    .font(.title3)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppTheme.callout)
                        .foregroundColor(isDestructive ? AppTheme.errorRed : AppTheme.primaryText)
                    
                    Text(subtitle)
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(AppTheme.secondaryText)
                    .font(.caption)
            }
            .padding(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SettingsView()
}
