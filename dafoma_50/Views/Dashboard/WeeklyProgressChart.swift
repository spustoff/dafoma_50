//
//  WeeklyProgressChart.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct WeeklyProgressChart: View {
    let data: [DashboardViewModel.DailyProgress]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Chart
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(data, id: \.date) { dayData in
                    VStack(spacing: 8) {
                        // Bar
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.yellow, AppTheme.primaryRed],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(width: 24, height: max(4, CGFloat(dayData.tasksCompleted) * 8))
                            .animation(.easeInOut(duration: 0.5), value: dayData.tasksCompleted)
                        
                        // Day label
                        Text(dayData.date, formatter: dayFormatter)
                            .font(AppTheme.caption)
                            .foregroundColor(AppTheme.secondaryText)
                    }
                }
            }
            .frame(height: 100)
            
            // Legend
            HStack {
                // Tasks completed
                HStack(spacing: 6) {
                    Circle()
                        .fill(AppTheme.yellow)
                        .frame(width: 8, height: 8)
                    
                    Text("Tasks Completed")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
                
                Spacer()
                
                // Total this week
                Text("This week: \(totalTasksThisWeek)")
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.primaryText)
            }
        }
        .padding(16)
        .glassmorphism()
    }
    
    private var dayFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter
    }
    
    private var totalTasksThisWeek: Int {
        data.reduce(0) { $0 + $1.tasksCompleted }
    }
}

#Preview {
    WeeklyProgressChart(
        data: [
            DashboardViewModel.DailyProgress(date: Date().addingTimeInterval(-6*24*60*60), tasksCompleted: 3, pointsEarned: 30),
            DashboardViewModel.DailyProgress(date: Date().addingTimeInterval(-5*24*60*60), tasksCompleted: 5, pointsEarned: 50),
            DashboardViewModel.DailyProgress(date: Date().addingTimeInterval(-4*24*60*60), tasksCompleted: 2, pointsEarned: 20),
            DashboardViewModel.DailyProgress(date: Date().addingTimeInterval(-3*24*60*60), tasksCompleted: 7, pointsEarned: 70),
            DashboardViewModel.DailyProgress(date: Date().addingTimeInterval(-2*24*60*60), tasksCompleted: 4, pointsEarned: 40),
            DashboardViewModel.DailyProgress(date: Date().addingTimeInterval(-1*24*60*60), tasksCompleted: 6, pointsEarned: 60),
            DashboardViewModel.DailyProgress(date: Date(), tasksCompleted: 3, pointsEarned: 30)
        ]
    )
    .padding()
    .background(AppTheme.backgroundGradient)
}
