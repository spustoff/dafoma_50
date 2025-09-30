//
//  TaskRowView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct TaskRowView: View {
    let task: TaskItem
    let onComplete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Completion button
            Button(action: onComplete) {
                Image(systemName: task.status == .completed ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.status == .completed ? AppTheme.successGreen : AppTheme.secondaryText)
                    .font(.title3)
            }
            .disabled(task.status == .completed)
            
            VStack(alignment: .leading, spacing: 4) {
                // Task title
                Text(task.title)
                    .font(AppTheme.callout)
                    .foregroundColor(task.status == .completed ? AppTheme.secondaryText : AppTheme.primaryText)
                    .strikethrough(task.status == .completed)
                
                // Task details
                HStack(spacing: 8) {
                    // Priority indicator
                    Circle()
                        .fill(Color(hex: task.priority.color))
                        .frame(width: 8, height: 8)
                    
                    Text(task.priority.rawValue)
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                    
                    if let dueDate = task.dueDate {
                        Text("•")
                            .foregroundColor(AppTheme.secondaryText)
                        
                        Text(dueDate, style: .date)
                            .font(AppTheme.caption)
                            .foregroundColor(task.isOverdue ? AppTheme.errorRed : AppTheme.secondaryText)
                    }
                    
                    Spacer()
                    
                    // Points
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(AppTheme.yellow)
                            .font(.caption2)
                        
                        Text("\(task.points)")
                            .font(AppTheme.caption)
                            .foregroundColor(AppTheme.secondaryText)
                    }
                }
            }
            
            Spacer()
            
            // Status indicator
            Text(task.status.rawValue)
                .font(AppTheme.caption)
                .foregroundColor(AppTheme.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                        .fill(Color(hex: task.status.color))
                )
        }
        .padding(12)
        .glassmorphism()
        .opacity(task.status == .completed ? 0.7 : 1.0)
    }
}

#Preview {
    VStack {
        TaskRowView(
            task: TaskItem(title: "Design Login Screen", description: "Create a beautiful login screen", creatorId: UUID()),
            onComplete: {}
        )
        
        TaskRowView(
            task: {
                var task = TaskItem(title: "Completed Task", description: "This task is done", creatorId: UUID())
                task.status = .completed
                return task
            }(),
            onComplete: {}
        )
    }
    .padding()
    .background(AppTheme.backgroundGradient)
}
