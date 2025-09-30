//
//  OnboardingView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("onboardingComplete") private var onboardingComplete = false
    @State private var currentPage = 0
    
    private let pages = OnboardingPage.allPages
    
    var body: some View {
        ZStack {
            // Background gradient
            AppTheme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page indicator
                HStack {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? AppTheme.yellow : AppTheme.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .scaleEffect(index == currentPage ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 0.3), value: currentPage)
                    }
                }
                .padding(.top, 50)
                .padding(.horizontal)
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Navigation buttons
                HStack {
                    // Skip button
                    if currentPage < pages.count - 1 {
                        Button("Skip") {
                            completeOnboarding()
                        }
                        .font(AppTheme.callout)
                        .foregroundColor(AppTheme.secondaryText)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                    } else {
                        Spacer()
                    }
                    
                    Spacer()
                    
                    // Next/Get Started button
                    Button(currentPage == pages.count - 1 ? "Get Started" : "Next") {
                        if currentPage < pages.count - 1 {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        } else {
                            completeOnboarding()
                        }
                    }
                    .font(AppTheme.headline)
                    .foregroundColor(AppTheme.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                            .fill(AppTheme.primaryGradient)
                    )
                    .shadow(
                        color: AppTheme.shadowColor,
                        radius: 8,
                        x: 0,
                        y: 4
                    )
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            // Auto-advance pages every 5 seconds if user doesn't interact
            startAutoAdvance()
        }
    }
    
    private func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.5)) {
            onboardingComplete = true
        }
    }
    
    private func startAutoAdvance() {
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { timer in
            if currentPage < pages.count - 1 {
                withAnimation(.easeInOut(duration: 0.5)) {
                    currentPage += 1
                }
            } else {
                timer.invalidate()
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            Image(systemName: page.iconName)
                .font(.system(size: 80, weight: .light))
                .foregroundColor(AppTheme.yellow)
                .shadow(
                    color: AppTheme.yellow.opacity(0.3),
                    radius: 20,
                    x: 0,
                    y: 10
                )
            
            VStack(spacing: 20) {
                // Title
                Text(page.title)
                    .font(AppTheme.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.primaryText)
                    .multilineTextAlignment(.center)
                
                // Description
                Text(page.description)
                    .font(AppTheme.body)
                    .foregroundColor(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 40)
            }
            
            // Features list
            if !page.features.isEmpty {
                VStack(spacing: 16) {
                    ForEach(page.features, id: \.self) { feature in
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(AppTheme.yellow)
                                .font(.title3)
                            
                            Text(feature)
                                .font(AppTheme.callout)
                                .foregroundColor(AppTheme.primaryText)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 40)
                    }
                }
                .padding(.top, 20)
            }
            
            Spacer()
        }
        .padding()
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let iconName: String
    let features: [String]
    
    static let allPages = [
        OnboardingPage(
            title: "Welcome to TaskSphere",
            description: "Your ultimate task and project management companion. Organize, collaborate, and achieve your goals with style.",
            iconName: "star.circle.fill",
            features: [
                "Beautiful, intuitive interface",
                "Powerful task management",
                "Real-time collaboration"
            ]
        ),
        OnboardingPage(
            title: "Manage Tasks Collaboratively",
            description: "Work together with your team in real-time. Assign tasks, track progress, and stay synchronized across all devices.",
            iconName: "person.3.fill",
            features: [
                "Real-time team collaboration",
                "Task assignment and tracking",
                "Progress synchronization"
            ]
        ),
        OnboardingPage(
            title: "Track Progress & Get Insights",
            description: "Monitor your productivity with detailed analytics. Earn points, unlock achievements, and level up your productivity game.",
            iconName: "chart.line.uptrend.xyaxis",
            features: [
                "Detailed productivity analytics",
                "Gamified progress tracking",
                "Achievement system"
            ]
        ),
        OnboardingPage(
            title: "Learn & Grow",
            description: "Access integrated learning modules and productivity tips. Improve your project management skills while getting things done.",
            iconName: "graduationcap.fill",
            features: [
                "Educational insights",
                "Productivity tips",
                "Skill development"
            ]
        ),
        OnboardingPage(
            title: "Ready to Get Started?",
            description: "Join thousands of productive users who have transformed their workflow with TaskSphere. Let's begin your journey!",
            iconName: "rocket.fill",
            features: []
        )
    ]
}

#Preview {
    OnboardingView()
}
