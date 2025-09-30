//
//  ProjectListView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct ProjectListView: View {
    @StateObject private var viewModel = ProjectViewModel()
    @State private var showingCreateProject = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                VStack {
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.5)
                            .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.yellow))
                        Spacer()
                    } else if viewModel.filteredProjects.isEmpty {
                        Spacer()
                        EmptyStateView(
                            icon: "folder",
                            title: "No projects yet",
                            subtitle: "Create your first project to get started"
                        )
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.filteredProjects) { project in
                                    ProjectListRowView(project: project)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                        }
                    }
                }
            }
            .navigationTitle("Projects")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(trailing:
                Button(action: { showingCreateProject = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppTheme.yellow)
                        .font(.title2)
                }
            )
        }
        .sheet(isPresented: $showingCreateProject) {
            CreateProjectView()
        }
        .onAppear {
            viewModel.loadProjects()
        }
    }
}

struct ProjectListRowView: View {
    let project: Project
    @StateObject private var dataManager = DataManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(Color(hex: project.color))
                    .frame(width: 16, height: 16)
                
                Text(project.name)
                    .font(AppTheme.headline)
                    .foregroundColor(AppTheme.primaryText)
                
                Spacer()
                
                Text(project.status.rawValue)
                    .font(AppTheme.caption)
                    .foregroundColor(AppTheme.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                            .fill(Color(hex: project.status.color))
                    )
            }
            
            Text(project.description)
                .font(AppTheme.callout)
                .foregroundColor(AppTheme.secondaryText)
                .lineLimit(2)
            
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.successGreen)
                        .font(.caption)
                    
                    Text("\(completedTasks)/\(totalTasks) tasks")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "person.2.fill")
                        .foregroundColor(AppTheme.yellow)
                        .font(.caption)
                    
                    Text("\(project.members.count) members")
                        .font(AppTheme.caption)
                        .foregroundColor(AppTheme.secondaryText)
                }
            }
        }
        .padding(16)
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
}

struct CreateProjectView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = ProjectViewModel()
    
    @State private var name = ""
    @State private var description = ""
    @State private var selectedColor = "#bd0e1b"
    
    private let colors = ["#bd0e1b", "#0a1a3b", "#ffbe00", "#00ff00", "#ff0000", "#0000ff"]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Project Name")
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            TextField("Enter project name", text: $name)
                                .textFieldStyle(GlassTextFieldStyle())
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            TextField("Enter project description", text: $description)
                                .textFieldStyle(GlassTextFieldStyle())
                                .lineLimit(6)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Color")
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            HStack(spacing: 12) {
                                ForEach(colors, id: \.self) { color in
                                    Button(action: { selectedColor = color }) {
                                        Circle()
                                            .fill(Color(hex: color))
                                            .frame(width: 32, height: 32)
                                            .overlay(
                                                Circle()
                                                    .stroke(AppTheme.white, lineWidth: selectedColor == color ? 3 : 0)
                                            )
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
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(AppTheme.secondaryText),
                
                trailing: Button("Create") {
                    viewModel.createProject(name: name, description: description, color: selectedColor)
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(AppTheme.yellow)
                .disabled(name.isEmpty)
            )
        }
    }
}

#Preview {
    ProjectListView()
}
