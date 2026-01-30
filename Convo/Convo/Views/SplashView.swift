//
//  SplashView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct SplashView: View {
    @Binding var isActive: Bool
    @State private var animateLogo = false
    @State private var shimmerPhase: CGFloat = 0
    @State private var rotate = false
    
    var body: some View {
        ZStack {
            // Animated gradient background
            AngularGradient(
                gradient: Gradient(colors: [
                    AppConstants.Colors.primary,
                    AppConstants.Colors.accent,
                    .pink,
                    .orange
                ]),
                center: .center
            )
            .ignoresSafeArea()
            .hueRotation(.degrees(rotate ? 360 : 0))
            .animation(.linear(duration: 6).repeatForever(autoreverses: false), value: rotate)
            
            VStack(spacing: AppConstants.Spacing.lg) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 180, height: 180)
                        .scaleEffect(animateLogo ? 1.1 : 0.9)
                        .blur(radius: animateLogo ? 10 : 20)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: animateLogo)
                    
                    Image(systemName: "text.bubble.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 96, height: 96)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 6)
                        .scaleEffect(animateLogo ? 1.0 : 0.6)
                        .rotationEffect(.degrees(animateLogo ? 0 : -10))
                        .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3), value: animateLogo)
                        .overlay(
                            // Shimmer highlight
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    .white.opacity(0.0), .white.opacity(0.6), .white.opacity(0.0)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .blendMode(.screen)
                            .mask(
                                Rectangle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.black, .black]),
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .offset(x: shimmerPhase)
                            )
                        )
                }
                
                VStack(spacing: AppConstants.Spacing.sm) {
                    Text("Convo")
                        .font(.system(size: 40, weight: .black))
                        .foregroundColor(.white)
                        .kerning(1)
                        .transition(.opacity)
                    Text("Conversations, stories, and moments — all in one place")
                        .font(AppConstants.Typography.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.white)
                    .scaleEffect(1.2)
                    .padding(.top, AppConstants.Spacing.md)
            }
            .padding()
        }
        .onAppear {
            rotate = true
            animateLogo = true
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                shimmerPhase = 240
            }
            // Transition after a short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                withAnimation(.easeInOut(duration: 0.7)) {
                    isActive = false
                }
            }
        }
    }
}


