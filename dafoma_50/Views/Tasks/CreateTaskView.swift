//
//  CreateTaskView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct CreateTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var projectViewModel = ProjectViewModel()
    
    @State private var title = ""
    @State private var description = ""
    @State private var selectedPriority = TaskPriority.medium
    @State private var selectedProject: Project?
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Title field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Task Title")
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            TextField("Enter task title", text: $title)
                                .textFieldStyle(GlassTextFieldStyle())
                        }
                        
                        // Description field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            TextField("Enter task description", text: $description)
                                .textFieldStyle(GlassTextFieldStyle())
                                .lineLimit(6)
                        }
                        
                        // Priority selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Priority")
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            HStack(spacing: 12) {
                                ForEach(TaskPriority.allCases, id: \.self) { priority in
                                    Button(action: { selectedPriority = priority }) {
                                        HStack(spacing: 8) {
                                            Circle()
                                                .fill(Color(hex: priority.color))
                                                .frame(width: 12, height: 12)
                                            
                                            Text(priority.rawValue)
                                                .font(AppTheme.callout)
                                        }
                                        .foregroundColor(selectedPriority == priority ? AppTheme.white : AppTheme.primaryText)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                                                .fill(selectedPriority == priority ? Color(hex: priority.color) : AppTheme.glassBackground)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                                                        .stroke(selectedPriority == priority ? Color.clear : AppTheme.glassBorder, lineWidth: 1)
                                                )
                                        )
                                    }
                                }
                            }
                        }
                        
                        // Project selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Project (Optional)")
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            Menu {
                                Button("No Project") {
                                    selectedProject = nil
                                }
                                
                                ForEach(projectViewModel.projects) { project in
                                    Button(project.name) {
                                        selectedProject = project
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedProject?.name ?? "Select Project")
                                        .foregroundColor(selectedProject != nil ? AppTheme.primaryText : AppTheme.secondaryText)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(AppTheme.secondaryText)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                                        .fill(AppTheme.glassBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                                                .stroke(AppTheme.glassBorder, lineWidth: 1)
                                        )
                                )
                            }
                        }
                        
                        // Due date toggle and picker
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Due Date")
                                    .font(AppTheme.callout)
                                    .foregroundColor(AppTheme.primaryText)
                                
                                Spacer()
                                
                                Toggle("", isOn: $hasDueDate)
                                    .toggleStyle(SwitchToggleStyle(tint: AppTheme.yellow))
                            }
                            
                            if hasDueDate {
                                DatePicker("Select due date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                    .datePickerStyle(CompactDatePickerStyle())
                                    .accentColor(AppTheme.yellow)
                            }
                        }
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(AppTheme.secondaryText)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createTask()
                    }
                    .foregroundColor(AppTheme.yellow)
                    .disabled(title.isEmpty)
                }
            }
        }
        .onAppear {
            projectViewModel.loadProjects()
        }
    }
    
    private func createTask() {
        taskViewModel.createTask(
            title: title,
            description: description,
            projectId: selectedProject?.id,
            priority: selectedPriority,
            dueDate: hasDueDate ? dueDate : nil
        )
        
        presentationMode.wrappedValue.dismiss()
    }
}

#Preview {
    CreateTaskView()
}
