//
//  ViewExtensions.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

// MARK: - View Extensions
extension View {
    /// Custom corner radius modifier for message bubbles
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    /// Haptic feedback on tap
    func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) -> some View {
        self.onTapGesture {
            let impactFeedback = UIImpactFeedbackGenerator(style: style)
            impactFeedback.impactOccurred()
        }
    }
    
    /// Shake animation
    func shake() -> some View {
        self.modifier(ShakeEffect())
    }
    
    /// Pulse animation
    func pulse() -> some View {
        self.modifier(PulseEffect())
    }
    
    /// Slide in from edge animation
    func slideInFromEdge(_ edge: Edge, delay: Double = 0) -> some View {
        self.modifier(SlideInFromEdge(edge: edge, delay: delay))
    }
}

// MARK: - Custom Shape for Rounded Corners
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

// MARK: - Shake Effect
struct ShakeEffect: ViewModifier {
    @State private var isShaking = false
    
    func body(content: Content) -> some View {
        content
            .offset(x: isShaking ? -10 : 10)
            .animation(.easeInOut(duration: 0.1).repeatCount(6, autoreverses: true), value: isShaking)
            .onAppear {
                isShaking = true
            }
    }
}

// MARK: - Pulse Effect
struct PulseEffect: ViewModifier {
    @State private var isPulsing = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.1 : 1.0)
            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear {
                isPulsing = true
            }
    }
}

// MARK: - Slide In From Edge Effect
struct SlideInFromEdge: ViewModifier {
    let edge: Edge
    let delay: Double
    @State private var isVisible = false
    
    func body(content: Content) -> some View {
        content
            .offset(
                x: edge == .leading ? (isVisible ? 0 : -300) : edge == .trailing ? (isVisible ? 0 : 300) : 0,
                y: edge == .top ? (isVisible ? 0 : -300) : edge == .bottom ? (isVisible ? 0 : 300) : 0
            )
            .opacity(isVisible ? 1 : 0)
            .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(delay), value: isVisible)
            .onAppear {
                isVisible = true
            }
    }
}

