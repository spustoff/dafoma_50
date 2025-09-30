//
//  Task.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation

struct TaskItem: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var description: String
    var status: TaskStatus
    var priority: TaskPriority
    var assigneeId: UUID?
    var creatorId: UUID
    var projectId: UUID?
    var dueDate: Date?
    var createdDate: Date
    var completedDate: Date?
    var estimatedHours: Double?
    var actualHours: Double?
    var tags: [String]
    var comments: [TaskComment]
    var attachments: [TaskAttachment]
    var subtasks: [SubTask]
    var points: Int // Gamification points for completing this task
    
    init(title: String, description: String, creatorId: UUID, projectId: UUID? = nil) {
        self.title = title
        self.description = description
        self.status = .todo
        self.priority = .medium
        self.creatorId = creatorId
        self.projectId = projectId
        self.createdDate = Date()
        self.tags = []
        self.comments = []
        self.attachments = []
        self.subtasks = []
        self.points = 10 // Default points
    }
    
    var isOverdue: Bool {
        guard let dueDate = dueDate else { return false }
        return Date() > dueDate && status != .completed
    }
    
    var completionPercentage: Double {
        guard !subtasks.isEmpty else { return status == .completed ? 100 : 0 }
        let completedSubtasks = subtasks.filter { $0.isCompleted }.count
        return Double(completedSubtasks) / Double(subtasks.count) * 100
    }
    
    mutating func complete() {
        status = .completed
        completedDate = Date()
    }
    
    mutating func addComment(_ comment: TaskComment) {
        comments.append(comment)
    }
    
    mutating func addSubtask(_ subtask: SubTask) {
        subtasks.append(subtask)
    }
}

enum TaskStatus: String, CaseIterable, Codable {
    case todo = "To Do"
    case inProgress = "In Progress"
    case review = "Review"
    case completed = "Completed"
    case blocked = "Blocked"
    
    var color: String {
        switch self {
        case .todo: return "#0a1a3b"
        case .inProgress: return "#ffbe00"
        case .review: return "#bd0e1b"
        case .completed: return "#00ff00"
        case .blocked: return "#ff0000"
        }
    }
}

enum TaskPriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var color: String {
        switch self {
        case .low: return "#00ff00"
        case .medium: return "#ffbe00"
        case .high: return "#bd0e1b"
        case .urgent: return "#ff0000"
        }
    }
    
    var points: Int {
        switch self {
        case .low: return 5
        case .medium: return 10
        case .high: return 20
        case .urgent: return 30
        }
    }
}

struct TaskComment: Identifiable, Codable, Hashable {
    let id = UUID()
    let authorId: UUID
    let content: String
    let createdDate: Date
    
    init(authorId: UUID, content: String) {
        self.authorId = authorId
        self.content = content
        self.createdDate = Date()
    }
}

struct TaskAttachment: Identifiable, Codable, Hashable {
    let id = UUID()
    let fileName: String
    let fileURL: String
    let fileSize: Int64
    let uploadedBy: UUID
    let uploadedDate: Date
    
    init(fileName: String, fileURL: String, fileSize: Int64, uploadedBy: UUID) {
        self.fileName = fileName
        self.fileURL = fileURL
        self.fileSize = fileSize
        self.uploadedBy = uploadedBy
        self.uploadedDate = Date()
    }
}

struct SubTask: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var isCompleted: Bool
    var createdDate: Date
    var completedDate: Date?
    
    init(title: String) {
        self.title = title
        self.isCompleted = false
        self.createdDate = Date()
    }
    
    mutating func toggle() {
        isCompleted.toggle()
        completedDate = isCompleted ? Date() : nil
    }
}
