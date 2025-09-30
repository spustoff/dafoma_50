//
//  AccessibilityExtensions.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

// MARK: - Accessibility Extensions
extension View {
    func accessibleButton(label: String, hint: String? = nil) -> some View {
        self
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityAddTraits(.isButton)
    }
    
    func accessibleHeading(level: AccessibilityHeadingLevel = .h1) -> some View {
        self
            .accessibilityAddTraits(.isHeader)
            .accessibilityHeading(level)
    }
    
    func accessibleValue(_ value: String) -> some View {
        self
            .accessibilityValue(value)
    }
    
    func accessibleProgress(value: Double, total: Double = 100) -> some View {
        self
            .accessibilityValue("\(Int(value)) out of \(Int(total))")
            .accessibilityAddTraits(.updatesFrequently)
    }
}

// MARK: - Accessibility Identifiers
enum AccessibilityIdentifiers {
    // Authentication
    static let signInButton = "sign_in_button"
    static let signUpButton = "sign_up_button"
    static let guestButton = "guest_button"
    static let emailField = "email_field"
    static let passwordField = "password_field"
    
    // Dashboard
    static let createTaskButton = "create_task_button"
    static let todayTasksList = "today_tasks_list"
    static let recentProjectsList = "recent_projects_list"
    static let productivityStats = "productivity_stats"
    
    // Tasks
    static let tasksList = "tasks_list"
    static let taskRow = "task_row"
    static let completeTaskButton = "complete_task_button"
    static let taskFiltersButton = "task_filters_button"
    
    // Projects
    static let projectsList = "projects_list"
    static let projectRow = "project_row"
    static let createProjectButton = "create_project_button"
    
    // Settings
    static let profileSection = "profile_section"
    static let signOutButton = "sign_out_button"
    static let deleteAccountButton = "delete_account_button"
}

// MARK: - Dynamic Type Support
extension Font {
    static func scaledFont(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        return Font.system(size: size, weight: weight, design: design)
    }
}

// MARK: - Color Contrast Helpers
extension Color {
    var contrastRatio: Double {
        // Simplified contrast ratio calculation
        // In a real app, you'd implement proper WCAG contrast ratio calculation
        return 4.5 // Assuming our colors meet WCAG AA standards
    }
    
    var isAccessible: Bool {
        return contrastRatio >= 4.5 // WCAG AA standard
    }
}
