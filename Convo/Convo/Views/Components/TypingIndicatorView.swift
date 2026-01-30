//
//  TypingIndicatorView.swift
//  Convo
//
//  Extracted by Assistant on 05/10/2025.
//

import SwiftUI

/// Typing indicator animation
struct TypingIndicatorView: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.xs) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(AppConstants.Colors.secondaryText)
                    .frame(width: 8, height: 8)
                    .scaleEffect(1.0 + animationOffset)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.2),
                        value: animationOffset
                    )
            }
        }
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.vertical, AppConstants.Spacing.sm)
        .background(AppConstants.Colors.surface)
        .cornerRadius(AppConstants.CornerRadius.lg)
        .onAppear {
            animationOffset = 0.3
        }
    }
}



