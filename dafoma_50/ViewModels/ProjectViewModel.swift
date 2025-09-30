//
//  ProjectViewModel.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation
import Combine

class ProjectViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var filteredProjects: [Project] = []
    @Published var selectedProject: Project?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedStatus: ProjectStatus?
    @Published var sortOption: ProjectSortOption = .createdDate
    
    private let dataManager = DataManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    enum ProjectSortOption: String, CaseIterable {
        case createdDate = "Created Date"
        case dueDate = "Due Date"
        case name = "Name"
        case status = "Status"
        case completion = "Completion"
    }
    
    init() {
        setupBindings()
        loadProjects()
    }
    
    private func setupBindings() {
        // Listen to data manager changes
        dataManager.$projects
            .receive(on: DispatchQueue.main)
            .sink { [weak self] projects in
                self?.projects = projects
                self?.applyFilters()
            }
            .store(in: &cancellables)
        
        // Listen to search and filter changes
        Publishers.CombineLatest3($searchText, $selectedStatus, $sortOption)
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _, _, _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    func loadProjects() {
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.projects = self.dataManager.getAllProjects()
            self.applyFilters()
            self.isLoading = false
        }
    }
    
    // MARK: - Project Management
    func createProject(name: String, description: String, teamId: UUID? = nil, dueDate: Date? = nil, color: String = "#bd0e1b") {
        var newProject = Project(name: name, description: description, ownerId: UUID(), teamId: teamId)
        newProject.dueDate = dueDate
        newProject.color = color
        
        // Add creator as owner
        let ownerMember = ProjectMember(userId: UUID(), role: .owner)
        newProject.addMember(ownerMember)
        
        dataManager.addProject(newProject)
    }
    
    func updateProject(_ project: Project) {
        dataManager.updateProject(project)
    }
    
    func deleteProject(_ project: Project) {
        dataManager.deleteProject(project)
    }
    
    func addMember(to project: Project, userId: UUID, role: UserRole) {
        var updatedProject = project
        let newMember = ProjectMember(userId: userId, role: role)
        updatedProject.addMember(newMember)
        
        dataManager.updateProject(updatedProject)
    }
    
    func removeMember(from project: Project, userId: UUID) {
        var updatedProject = project
        updatedProject.removeMember(userId: userId)
        
        dataManager.updateProject(updatedProject)
    }
    
    func updateMemberRole(in project: Project, userId: UUID, newRole: UserRole) {
        var updatedProject = project
        updatedProject.updateMemberRole(userId: userId, newRole: newRole)
        
        dataManager.updateProject(updatedProject)
    }
    
    // MARK: - Project Analytics
    func getProjectCompletion(_ project: Project) -> Double {
        let projectTasks = dataManager.getTasks(for: project.id)
        guard !projectTasks.isEmpty else { return 0.0 }
        
        let completedTasks = projectTasks.filter { $0.status == .completed }.count
        return Double(completedTasks) / Double(projectTasks.count) * 100
    }
    
    func getProjectTaskCounts(_ project: Project) -> [TaskStatus: Int] {
        let projectTasks = dataManager.getTasks(for: project.id)
        var counts: [TaskStatus: Int] = [:]
        
        for status in TaskStatus.allCases {
            counts[status] = projectTasks.filter { $0.status == status }.count
        }
        
        return counts
    }
    
    func getProjectOverdueTasks(_ project: Project) -> [TaskItem] {
        let projectTasks = dataManager.getTasks(for: project.id)
        return projectTasks.filter { $0.isOverdue }
    }
    
    func getProjectUpcomingTasks(_ project: Project) -> [TaskItem] {
        let projectTasks = dataManager.getTasks(for: project.id)
        let nextWeek = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date()) ?? Date()
        
        return projectTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate <= nextWeek && dueDate >= Date()
        }
    }
    
    // MARK: - Filtering and Sorting
    private func applyFilters() {
        var filtered = projects
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { project in
                project.name.localizedCaseInsensitiveContains(searchText) ||
                project.description.localizedCaseInsensitiveContains(searchText) ||
                project.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply status filter
        if let status = selectedStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        // Apply sorting
        filtered = sortProjects(filtered, by: sortOption)
        
        filteredProjects = filtered
    }
    
    private func sortProjects(_ projects: [Project], by option: ProjectSortOption) -> [Project] {
        switch option {
        case .createdDate:
            return projects.sorted { $0.createdDate > $1.createdDate }
        case .dueDate:
            return projects.sorted { project1, project2 in
                guard let date1 = project1.dueDate else { return false }
                guard let date2 = project2.dueDate else { return true }
                return date1 < date2
            }
        case .name:
            return projects.sorted { $0.name < $1.name }
        case .status:
            return projects.sorted { project1, project2 in
                let status1 = ProjectStatus.allCases.firstIndex(of: project1.status) ?? 0
                let status2 = ProjectStatus.allCases.firstIndex(of: project2.status) ?? 0
                return status1 < status2
            }
        case .completion:
            return projects.sorted { project1, project2 in
                let completion1 = getProjectCompletion(project1)
                let completion2 = getProjectCompletion(project2)
                return completion1 > completion2
            }
        }
    }
    
    // MARK: - Utility Methods
    func clearFilters() {
        searchText = ""
        selectedStatus = nil
        sortOption = .createdDate
    }
    
    func getProjectsByStatus() -> [ProjectStatus: [Project]] {
        var projectsByStatus: [ProjectStatus: [Project]] = [:]
        
        for status in ProjectStatus.allCases {
            projectsByStatus[status] = filteredProjects.filter { $0.status == status }
        }
        
        return projectsByStatus
    }
    
    func getActiveProjects() -> [Project] {
        return filteredProjects.filter { $0.status == .active }
    }
    
    func getOverdueProjects() -> [Project] {
        return filteredProjects.filter { $0.isOverdue }
    }
    
    func getUserRole(in project: Project, userId: UUID) -> UserRole? {
        return project.members.first { $0.userId == userId }?.role
    }
    
    func canUserEdit(_ project: Project, userId: UUID) -> Bool {
        guard let role = getUserRole(in: project, userId: userId) else { return false }
        return role.permissions.contains(.write)
    }
    
    func canUserManageMembers(_ project: Project, userId: UUID) -> Bool {
        guard let role = getUserRole(in: project, userId: userId) else { return false }
        return role.permissions.contains(.manageMembers)
    }
    
    func clearError() {
        errorMessage = nil
    }
}
