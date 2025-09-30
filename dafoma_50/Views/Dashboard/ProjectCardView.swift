//
//  ProjectCardView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct ProjectCardView: View {
    let project: Project
    @StateObject private var dataManager = DataManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Circle()
                    .fill(Color(hex: project.color))
                    .frame(width: 12, height: 12)
                
                Text(project.name)
                    .font(AppTheme.headline)
                    .foregroundColor(AppTheme.primaryText)
                    .lineLimit(1)
                
                Spacer()
                
                // Status
                Text(project.status.rawValue)
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(hex: project.status.color))
                    )
            }
            
            // Description
            Text(project.description)
                .font(AppTheme.caption)
                .foregroundColor(AppTheme.secondaryText)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            // Progress
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Progress")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                    
                    Spacer()
                    
                    Text("\(Int(projectCompletion))%")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.primaryText)
                }
                
                ProgressView(value: projectCompletion / 100)
                    .progressViewStyle(LinearProgressViewStyle(tint: AppTheme.yellow))
                    .scaleEffect(x: 1, y: 0.8, anchor: .center)
            }
            
            // Stats
            HStack {
                // Task count
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.successGreen)
                        .font(.caption)
                    
                    Text("\(completedTasks)/\(totalTasks)")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
                
                Spacer()
                
                // Team size
                HStack(spacing: 4) {
                    Image(systemName: "person.2.fill")
                        .foregroundColor(AppTheme.yellow)
                        .font(.caption)
                    
                    Text("\(project.members.count)")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
                
                // Due date
                if let dueDate = project.dueDate {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .foregroundColor(project.isOverdue ? AppTheme.errorRed : AppTheme.secondaryText)
                            .font(.caption)
                        
                        Text(dueDate, style: .date)
                            .font(AppTheme.caption)
                            .foregroundColor(project.isOverdue ? AppTheme.errorRed : AppTheme.secondaryText)
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 280)
        .glassmorphism()
    }
    
    private var projectTasks: [TaskItem] {
        dataManager.getTasks(for: project.id)
    }
    
    private var totalTasks: Int {
        projectTasks.count
    }
    
    private var completedTasks: Int {
        projectTasks.filter { $0.status == .completed }.count
    }
    
    private var projectCompletion: Double {
        guard totalTasks > 0 else { return 0.0 }
        return Double(completedTasks) / Double(totalTasks) * 100
    }
}

#Preview {
    ScrollView(.horizontal) {
        HStack {
            ProjectCardView(
                project: Project(
                    name: "TaskSphere Mobile App",
                    description: "iOS app for task management with beautiful UI",
                    ownerId: UUID()
                )
            )
            
            ProjectCardView(
                project: {
                    var project = Project(
                        name: "Website Redesign",
                        description: "Complete overhaul of company website",
                        ownerId: UUID()
                    )
                    project.status = .active
                    project.color = "#0a1a3b"
                    return project
                }()
            )
        }
        .padding()
    }
    .background(AppTheme.backgroundGradient)
}
