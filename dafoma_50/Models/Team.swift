//
//  Team.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import Foundation

struct Team: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var description: String
    var ownerId: UUID
    var members: [TeamMember]
    var projects: [UUID] // Project IDs
    var createdDate: Date
    var isPublic: Bool
    var inviteCode: String
    var maxMembers: Int
    
    init(name: String, description: String, ownerId: UUID, isPublic: Bool = false) {
        self.name = name
        self.description = description
        self.ownerId = ownerId
        self.members = [TeamMember(userId: ownerId, role: .owner)]
        self.projects = []
        self.createdDate = Date()
        self.isPublic = isPublic
        self.inviteCode = Team.generateInviteCode()
        self.maxMembers = 50
    }
    
    var memberCount: Int {
        return members.count
    }
    
    var activeProjects: Int {
        // This would be calculated based on actual projects in implementation
        return projects.count
    }
    
    mutating func addMember(_ member: TeamMember) {
        if !members.contains(where: { $0.userId == member.userId }) && members.count < maxMembers {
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
    
    mutating func regenerateInviteCode() {
        self.inviteCode = Team.generateInviteCode()
    }
    
    private static func generateInviteCode() -> String {
        let characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<8).map { _ in characters.randomElement()! })
    }
}

struct TeamMember: Identifiable, Codable, Hashable {
    let id = UUID()
    let userId: UUID
    var role: UserRole
    let joinedDate: Date
    var isActive: Bool
    
    init(userId: UUID, role: UserRole) {
        self.userId = userId
        self.role = role
        self.joinedDate = Date()
        self.isActive = true
    }
}
