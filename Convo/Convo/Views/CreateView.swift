//
//  CreateView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Create Content View with animations
struct CreateView: View {
    @State private var isAnimating = false
    @State private var showNewPostSheet = false
    @State private var showLive = false
    @StateObject private var viewModel = CreateViewModel()
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var notificationManager: NotificationManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppConstants.Spacing.xl) {
                Text("Create Content")
                    .font(AppConstants.Typography.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(AppConstants.Colors.primary)
                
                VStack(spacing: AppConstants.Spacing.lg) {
                    CreateButton(
                        title: "New Post",
                        icon: "square.and.pencil",
                        color: .blue,
                        action: { showNewPostSheet = true }
                    )
                    
                    CreateButton(
                        title: "Add Story",
                        icon: "camera.circle",
                        color: .purple,
                        action: { viewModel.addStory(dataService: dataService, notificationManager: notificationManager) }
                    )
                    
                    CreateButton(
                        title: "Go Live",
                        icon: "video.circle",
                        color: .red,
                        action: { showNewPostSheet = false; showLive = true; viewModel.goLive(notificationManager: notificationManager) }
                    )
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Create")
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1)) {
                    isAnimating = true
                }
            }
            .sheet(isPresented: $showNewPostSheet) {
                NavigationView {
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
                        Text("Compose New Post")
                            .font(AppConstants.Typography.title)
                        
                        TextEditor(text: $viewModel.postText)
                            .frame(minHeight: 120)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.md)
                                    .stroke(Color.secondary.opacity(0.3))
                            )
                        
                        HStack(spacing: AppConstants.Spacing.md) {
                            ForEach(["photo.fill", "video.fill", "camera.fill"], id: \.self) { symbol in
                                Button {
                                    viewModel.selectedImageSymbol = symbol
                                } label: {
                                    Image(systemName: symbol)
                                        .foregroundColor(viewModel.selectedImageSymbol == symbol ? AppConstants.Colors.primary : .secondary)
                                }
                            }
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .toolbar(content: {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showNewPostSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Post") {
                                viewModel.submitPost(dataService: dataService, notificationManager: notificationManager) {
                                    showNewPostSheet = false
                                }
                            }
                            .disabled(!viewModel.canSubmitPost)
                        }
                    })
                }
            }
            .sheet(isPresented: $showLive) {
                EnhancedLiveView()
            }
        }
    }
}

struct CreateButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            action()
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(AppConstants.Typography.headline)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .opacity(0.6)
            }
            .padding()
            .background(color.opacity(0.1))
            .foregroundColor(color)
            .cornerRadius(AppConstants.CornerRadius.lg)
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: AppConstants.AnimationDuration.fast), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}
