//
//  MainTabView.swift
//  BrainstormApp
//
//  Tab bar navigation for Ideas and Meetings
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            TabView(selection: $selectedTab) {
                // Ideas Tab
                ContentView_Enhanced()
                    .tag(0)
                
                // Meetings Tab
                MeetingsView()
                    .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Custom Tab Bar with Integrated Record Button
            CustomTabBarWithRecord(selectedTab: $selectedTab)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar with Record Button

struct CustomTabBarWithRecord: View {
    @Binding var selectedTab: Int
    @Namespace private var animation
    
    var body: some View {
        ZStack {
            // Tab Bar Background
            HStack(spacing: 0) {
                // Ideas Tab Button
                TabBarButton(
                    icon: "lightbulb.fill",
                    title: "Ideas",
                    isSelected: selectedTab == 0,
                    namespace: animation
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 0
                    }
                }
                
                // Spacer for center button
                Spacer()
                    .frame(width: 80)
                
                // Meetings Tab Button
                TabBarButton(
                    icon: "mic.fill",
                    title: "Meetings",
                    isSelected: selectedTab == 1,
                    namespace: animation
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 1
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
            )
            
            // Center Record Button (overlaid)
            RecordButtonView(isIdeasTab: selectedTab == 0)
                .offset(y: -8)
        }
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let namespace: Namespace.ID
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                
                if isSelected {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .foregroundColor(isSelected ? .white : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .matchedGeometryEffect(id: "tab", in: namespace)
                    }
                }
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Record Button View

struct RecordButtonView: View {
    let isIdeasTab: Bool
    
    var body: some View {
        Button(action: {
            // This will be handled by the respective views
            // Just visual button here
        }) {
            ZStack {
                // White border ring
                Circle()
                    .fill(Color.white)
                    .frame(width: 64, height: 64)
                
                // Gradient button
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: isIdeasTab ? 
                                [.blue, .blue.opacity(0.8)] : 
                                [Color(red: 0.58, green: 0.2, blue: 0.92), Color(red: 0.49, green: 0.23, blue: 0.93)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                    .shadow(color: (isIdeasTab ? Color.blue : Color(red: 0.58, green: 0.2, blue: 0.92)).opacity(0.3), 
                           radius: 8, x: 0, y: 4)
                
                Image(systemName: "mic.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
