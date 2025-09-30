//
//  ContentView.swift
//  TaskSphere Kan
//
//  Created by TaskSphere Team on 9/30/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(AppTheme.yellow)
                
                Text("TaskSphere Kan")
                    .font(AppTheme.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.primaryText)
                
                Text("Loading...")
                    .font(AppTheme.callout)
                    .foregroundColor(AppTheme.secondaryText)
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.yellow))
                    .scaleEffect(1.5)
            }
        }
    }
}

#Preview {
    ContentView()
}
