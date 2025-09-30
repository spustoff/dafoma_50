//
//  TaskFiltersView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct TaskFiltersView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var viewModel: TaskViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Status filter
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Status")
                                .font(AppTheme.headline)
                                .foregroundColor(AppTheme.primaryText)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                                ForEach(TaskStatus.allCases, id: \.self) { status in
                                    FilterChip(
                                        title: status.rawValue,
                                        isSelected: viewModel.selectedStatus == status,
                                        color: Color(hex: status.color)
                                    ) {
                                        viewModel.selectedStatus = viewModel.selectedStatus == status ? nil : status
                                    }
                                }
                            }
                        }
                        
                        // Priority filter
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Priority")
                                .font(AppTheme.headline)
                                .foregroundColor(AppTheme.primaryText)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                                ForEach(TaskPriority.allCases, id: \.self) { priority in
                                    FilterChip(
                                        title: priority.rawValue,
                                        isSelected: viewModel.selectedPriority == priority,
                                        color: Color(hex: priority.color)
                                    ) {
                                        viewModel.selectedPriority = viewModel.selectedPriority == priority ? nil : priority
                                    }
                                }
                            }
                        }
                        
                        // Sort options
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sort By")
                                .font(AppTheme.headline)
                                .foregroundColor(AppTheme.primaryText)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                                ForEach(TaskViewModel.TaskSortOption.allCases, id: \.self) { option in
                                    FilterChip(
                                        title: option.rawValue,
                                        isSelected: viewModel.sortOption == option,
                                        color: AppTheme.yellow
                                    ) {
                                        viewModel.sortOption = option
                                    }
                                }
                            }
                        }
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear All") {
                        viewModel.clearFilters()
                    }
                    .foregroundColor(AppTheme.secondaryText)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(AppTheme.yellow)
                }
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTheme.callout)
                .foregroundColor(isSelected ? AppTheme.white : AppTheme.primaryText)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                        .fill(isSelected ? color : AppTheme.glassBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                                .stroke(isSelected ? Color.clear : AppTheme.glassBorder, lineWidth: 1)
                        )
                )
        }
    }
}

#Preview {
    TaskFiltersView(viewModel: TaskViewModel())
}
