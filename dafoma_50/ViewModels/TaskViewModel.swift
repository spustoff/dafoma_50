//
//  TaskViewModel.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation
import Combine

class TaskViewModel: ObservableObject {
    @Published var tasks: [TaskItem] = []
    @Published var filteredTasks: [TaskItem] = []
    @Published var selectedTask: TaskItem?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedStatus: TaskStatus?
    @Published var selectedPriority: TaskPriority?
    @Published var sortOption: TaskSortOption = .dueDate
    
    private let dataManager = DataManager.shared
    private let achievementService = AchievementService.shared
    private var cancellables = Set<AnyCancellable>()
    
    enum TaskSortOption: String, CaseIterable {
        case dueDate = "Due Date"
        case priority = "Priority"
        case status = "Status"
        case title = "Title"
        case createdDate = "Created Date"
    }
    
    init() {
        setupBindings()
        loadTasks()
    }
    
    private func setupBindings() {
        // Listen to data manager changes
        dataManager.$tasks
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tasks in
                self?.tasks = tasks
                self?.applyFilters()
            }
            .store(in: &cancellables)
        
        // Listen to search and filter changes
        Publishers.CombineLatest4($searchText, $selectedStatus, $selectedPriority, $sortOption)
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _, _, _, _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    func loadTasks() {
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.tasks = self.dataManager.getAllTasks()
            self.applyFilters()
            self.isLoading = false
        }
    }
    
    func loadTasks(for projectId: UUID) {
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.tasks = self.dataManager.getTasks(for: projectId)
            self.applyFilters()
            self.isLoading = false
        }
    }
    
    // MARK: - Task Management
    func createTask(title: String, description: String, projectId: UUID? = nil, priority: TaskPriority = .medium, dueDate: Date? = nil) {
        var newTask = TaskItem(title: title, description: description, creatorId: UUID(), projectId: projectId)
        newTask.priority = priority
        newTask.dueDate = dueDate
        newTask.points = priority.points
        
        dataManager.addTask(newTask)
        
        // Check for achievements
        achievementService.checkAchievements()
    }
    
    func updateTask(_ task: TaskItem) {
        let oldStatus = task.status
        dataManager.updateTask(task)
        
        // If task was completed, check achievements
        if oldStatus != .completed && task.status == .completed {
            achievementService.checkAchievements()
        }
    }
    
    func deleteTask(_ task: TaskItem) {
        dataManager.deleteTask(task)
    }
    
    func completeTask(_ task: TaskItem) {
        var updatedTask = task
        updatedTask.complete()
        updateTask(updatedTask)
    }
    
    func assignTask(_ task: TaskItem, to userId: UUID) {
        var updatedTask = task
        updatedTask.assigneeId = userId
        updateTask(updatedTask)
    }
    
    func addComment(to task: TaskItem, content: String) {
        var updatedTask = task
        let comment = TaskComment(authorId: UUID(), content: content)
        updatedTask.addComment(comment)
        updateTask(updatedTask)
    }
    
    func addSubtask(to task: TaskItem, title: String) {
        var updatedTask = task
        let subtask = SubTask(title: title)
        updatedTask.addSubtask(subtask)
        updateTask(updatedTask)
    }
    
    func toggleSubtask(_ subtask: SubTask, in task: TaskItem) {
        var updatedTask = task
        if let index = updatedTask.subtasks.firstIndex(where: { $0.id == subtask.id }) {
            updatedTask.subtasks[index].toggle()
            updateTask(updatedTask)
        }
    }
    
    // MARK: - Filtering and Sorting
    private func applyFilters() {
        var filtered = tasks
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.description.localizedCaseInsensitiveContains(searchText) ||
                task.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply status filter
        if let status = selectedStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        // Apply priority filter
        if let priority = selectedPriority {
            filtered = filtered.filter { $0.priority == priority }
        }
        
        // Apply sorting
        filtered = sortTasks(filtered, by: sortOption)
        
        filteredTasks = filtered
    }
    
    private func sortTasks(_ tasks: [TaskItem], by option: TaskSortOption) -> [TaskItem] {
        switch option {
        case .dueDate:
            return tasks.sorted { task1, task2 in
                guard let date1 = task1.dueDate else { return false }
                guard let date2 = task2.dueDate else { return true }
                return date1 < date2
            }
        case .priority:
            return tasks.sorted { task1, task2 in
                let priority1 = TaskPriority.allCases.firstIndex(of: task1.priority) ?? 0
                let priority2 = TaskPriority.allCases.firstIndex(of: task2.priority) ?? 0
                return priority1 > priority2 // Higher priority first
            }
        case .status:
            return tasks.sorted { task1, task2 in
                let status1 = TaskStatus.allCases.firstIndex(of: task1.status) ?? 0
                let status2 = TaskStatus.allCases.firstIndex(of: task2.status) ?? 0
                return status1 < status2
            }
        case .title:
            return tasks.sorted { $0.title < $1.title }
        case .createdDate:
            return tasks.sorted { $0.createdDate > $1.createdDate }
        }
    }
    
    // MARK: - Utility Methods
    func clearFilters() {
        searchText = ""
        selectedStatus = nil
        selectedPriority = nil
        sortOption = .dueDate
    }
    
    func getTasksByStatus() -> [TaskStatus: [TaskItem]] {
        var tasksByStatus: [TaskStatus: [TaskItem]] = [:]
        
        for status in TaskStatus.allCases {
            tasksByStatus[status] = filteredTasks.filter { $0.status == status }
        }
        
        return tasksByStatus
    }
    
    func getOverdueTasks() -> [TaskItem] {
        return filteredTasks.filter { $0.isOverdue }
    }
    
    func getTasksForToday() -> [TaskItem] {
        let today = Date()
        let calendar = Calendar.current
        
        return filteredTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return calendar.isDate(dueDate, inSameDayAs: today)
        }
    }
    
    func getTasksForThisWeek() -> [TaskItem] {
        let today = Date()
        let calendar = Calendar.current
        let weekRange = calendar.dateInterval(of: .weekOfYear, for: today)
        
        return filteredTasks.filter { task in
            guard let dueDate = task.dueDate,
                  let weekRange = weekRange else { return false }
            return weekRange.contains(dueDate)
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}
