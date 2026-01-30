//
//  LoginView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: AuthViewModel
    @State private var showRegister = false
    @State private var showForgotPassword = false
    
    init(authService: AuthService) {
        _viewModel = StateObject(wrappedValue: AuthViewModel(authService: authService))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppConstants.Spacing.lg) {
                Text("Welcome to Convo")
                    .font(AppConstants.Typography.title)
                
                VStack(spacing: AppConstants.Spacing.md) {
                    TextField("Email", text: $viewModel.email)
                        .textInputAutocapitalization(.never)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .padding()
                        .background(AppConstants.Colors.surface)
                        .cornerRadius(AppConstants.CornerRadius.md)
                    PasswordField(text: $viewModel.password)
                }
                
                if let error = viewModel.error {
                    Text(error)
                        .foregroundColor(AppConstants.Colors.error)
                        .font(AppConstants.Typography.caption)
                }
                
                HStack {
                    Toggle(isOn: $authService.rememberMe) {
                        Text("Remember me").font(AppConstants.Typography.caption)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: AppConstants.Colors.primary))
                    Spacer()
                }
                
                Button(action: { viewModel.login() }) {
                    HStack {
                        if viewModel.isLoading { ProgressView().tint(.white) }
                        Text("Log In")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.canSubmit ? AppConstants.Colors.primary : AppConstants.Colors.secondaryText)
                    .foregroundColor(.white)
                    .cornerRadius(AppConstants.CornerRadius.md)
                }
                .disabled(!viewModel.canSubmit || viewModel.isLoading)
                
                VStack(spacing: AppConstants.Spacing.sm) {
                    Button {
                        authService.signInWithApple { _ in }
                    } label: {
                        HStack {
                            Image(systemName: "applelogo")
                            Text("Continue with Apple")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(AppConstants.CornerRadius.md)
                    }
                    Button {
                        authService.signInWithGoogle { _ in }
                    } label: {
                        HStack {
                            Image(systemName: "g.circle.fill")
                            Text("Continue with Google")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.black)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.md)
                                .stroke(Color.black.opacity(0.2))
                        )
                    }
                }
                
                VStack(spacing: 8) {
                    Button("Forgot Password?") { showForgotPassword = true }
                        .font(AppConstants.Typography.subheadline)
                        .foregroundColor(.blue)
                    
                    Button("Don't have an account? Register") { showRegister = true }
                        .font(AppConstants.Typography.subheadline)
                        .padding(.top, AppConstants.Spacing.sm)
                }
                .sheet(isPresented: $showRegister) {
                    RegisterView(authService: authService)
                        .environmentObject(authService)
                }
                .sheet(isPresented: $showForgotPassword) {
                    ForgotPasswordView()
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Login")
        }
    }
}


