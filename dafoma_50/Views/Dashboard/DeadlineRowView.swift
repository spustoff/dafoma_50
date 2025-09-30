//
//  DeadlineRowView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct DeadlineRowView: View {
    let task: TaskItem
    
    var body: some View {
        HStack(spacing: 12) {
            // Priority indicator
            Circle()
                .fill(Color(hex: task.priority.color))
                .frame(width: 12, height: 12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(AppTheme.callout)
                    .foregroundColor(AppTheme.primaryText)
                    .lineLimit(1)
                
                if let dueDate = task.dueDate {
                    Text(timeUntilDue(dueDate))
                        .font(AppTheme.caption)
                        .foregroundColor(task.isOverdue ? AppTheme.errorRed : AppTheme.secondaryText)
                }
            }
            
            Spacer()
            
            // Status badge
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
    }
    
    private func timeUntilDue(_ dueDate: Date) -> String {
        let now = Date()
        let timeInterval = dueDate.timeIntervalSince(now)
        
        if timeInterval < 0 {
            return "Overdue"
        }
        
        let days = Int(timeInterval / (24 * 60 * 60))
        let hours = Int((timeInterval.truncatingRemainder(dividingBy: 24 * 60 * 60)) / (60 * 60))
        
        if days > 0 {
            return "\(days) day\(days == 1 ? "" : "s")"
        } else if hours > 0 {
            return "\(hours) hour\(hours == 1 ? "" : "s")"
        } else {
            return "Less than 1 hour"
        }
    }
}

#Preview {
    VStack {
        DeadlineRowView(
            task: {
                var task = TaskItem(title: "Complete project proposal", description: "", creatorId: UUID())
                task.dueDate = Date().addingTimeInterval(2 * 24 * 60 * 60) // 2 days from now
                task.priority = .high
                return task
            }()
        )
        
        DeadlineRowView(
            task: {
                var task = TaskItem(title: "Review design mockups", description: "", creatorId: UUID())
                task.dueDate = Date().addingTimeInterval(-1 * 24 * 60 * 60) // 1 day ago (overdue)
                task.priority = .urgent
                return task
            }()
        )
    }
    .padding()
    .background(AppTheme.backgroundGradient)
}
