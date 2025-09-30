//
//  User.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation

struct User: Identifiable, Codable, Hashable {
    let id = UUID()
    var username: String
    var email: String
    var fullName: String
    var profileImageURL: String?
    var isGuest: Bool
    var joinDate: Date
    var totalPoints: Int
    var level: Int
    var completedTasks: Int
    var createdProjects: Int
    var teamMemberships: [String] // Team IDs
    
    init(username: String, email: String, fullName: String, isGuest: Bool = false) {
        self.username = username
        self.email = email
        self.fullName = fullName
        self.isGuest = isGuest
        self.joinDate = Date()
        self.totalPoints = 0
        self.level = 1
        self.completedTasks = 0
        self.createdProjects = 0
        self.teamMemberships = []
    }
    
    // Guest user factory method
    static func guestUser() -> User {
        return User(username: "Guest", email: "", fullName: "Guest User", isGuest: true)
    }
    
    // Calculate level based on points
    mutating func updateLevel() {
        self.level = max(1, totalPoints / 100 + 1)
    }
    
    // Add points and update level
    mutating func addPoints(_ points: Int) {
        self.totalPoints += points
        updateLevel()
    }
}

enum UserRole: String, CaseIterable, Codable {
    case owner = "Owner"
    case admin = "Admin"
    case member = "Member"
    case viewer = "Viewer"
    
    var permissions: [Permission] {
        switch self {
        case .owner:
            return Permission.allCases
        case .admin:
            return [.read, .write, .assign, .comment, .manageMembers]
        case .member:
            return [.read, .write, .assign, .comment]
        case .viewer:
            return [.read, .comment]
        }
    }
}

enum Permission: String, CaseIterable, Codable {
    case read = "Read"
    case write = "Write"
    case assign = "Assign"
    case comment = "Comment"
    case manageMembers = "Manage Members"
    case deleteProject = "Delete Project"
}
