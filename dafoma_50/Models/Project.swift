//
//  Project.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation

struct Project: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var description: String
    var ownerId: UUID
    var teamId: UUID?
    var createdDate: Date
    var dueDate: Date?
    var status: ProjectStatus
    var color: String
    var tasks: [UUID] // Task IDs
    var members: [ProjectMember]
    var tags: [String]
    var totalBudget: Double?
    var spentBudget: Double
    
    init(name: String, description: String, ownerId: UUID, teamId: UUID? = nil) {
        self.name = name
        self.description = description
        self.ownerId = ownerId
        self.teamId = teamId
        self.createdDate = Date()
        self.status = .planning
        self.color = "#bd0e1b"
        self.tasks = []
        self.members = []
        self.tags = []
        self.spentBudget = 0.0
    }
    
    var completionPercentage: Double {
        // This would be calculated based on tasks in the actual implementation
        return 0.0
    }
    
    var isOverdue: Bool {
        guard let dueDate = dueDate else { return false }
        return Date() > dueDate && status != .completed
    }
    
    mutating func addMember(_ member: ProjectMember) {
        if !members.contains(where: { $0.userId == member.userId }) {
            members.append(member)
        }
    }
    
    mutating func removeMember(userId: UUID) {
        members.removeAll { $0.userId == userId }
    }
    
    mutating func updateMemberRole(userId: UUID, newRole: UserRole) {
        if let index = members.firstIndex(where: { $0.userId == userId }) {
            members[index].role = newRole
        }
    }
}

enum ProjectStatus: String, CaseIterable, Codable {
    case planning = "Planning"
    case active = "Active"
    case onHold = "On Hold"
    case completed = "Completed"
    case cancelled = "Cancelled"
    
    var color: String {
        switch self {
        case .planning: return "#0a1a3b"
        case .active: return "#ffbe00"
        case .onHold: return "#bd0e1b"
        case .completed: return "#00ff00"
        case .cancelled: return "#ff0000"
        }
    }
}

struct ProjectMember: Identifiable, Codable, Hashable {
    let id = UUID()
    let userId: UUID
    var role: UserRole
    let joinedDate: Date
    
    init(userId: UUID, role: UserRole) {
        self.userId = userId
        self.role = role
        self.joinedDate = Date()
    }
}
