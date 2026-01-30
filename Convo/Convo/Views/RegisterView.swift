//
//  RegisterView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var username: String = ""
    
    init(authService: AuthService) {
        _viewModel = StateObject(wrappedValue: AuthViewModel(authService: authService))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppConstants.Spacing.lg) {
                Text("Create your account")
                    .font(AppConstants.Typography.title)
                
                VStack(spacing: AppConstants.Spacing.md) {
                    TextField("Full name", text: $name)
                        .textContentType(.name)
                        .padding()
                        .background(AppConstants.Colors.surface)
                        .cornerRadius(AppConstants.CornerRadius.md)
                    TextField("Username", text: $username)
                        .textInputAutocapitalization(.never)
                        .padding()
                        .background(AppConstants.Colors.surface)
                        .cornerRadius(AppConstants.CornerRadius.md)
                    TextField("Email", text: $viewModel.email)
                        .textInputAutocapitalization(.never)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .padding()
                        .background(AppConstants.Colors.surface)
                        .cornerRadius(AppConstants.CornerRadius.md)
                    SecureField("Password (min 6 chars)", text: $viewModel.password)
                        .textContentType(.newPassword)
                        .padding()
                        .background(AppConstants.Colors.surface)
                        .cornerRadius(AppConstants.CornerRadius.md)
                }
                
                if let error = viewModel.error {
                    Text(error)
                        .foregroundColor(AppConstants.Colors.error)
                        .font(AppConstants.Typography.caption)
                }
                
                Button(action: { viewModel.register() }) {
                    HStack {
                        if viewModel.isLoading { ProgressView().tint(.white) }
                        Text("Register")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.canSubmit ? AppConstants.Colors.primary : AppConstants.Colors.secondaryText)
                    .foregroundColor(.white)
                    .cornerRadius(AppConstants.CornerRadius.md)
                }
                .disabled(!viewModel.canSubmit || viewModel.isLoading)
                .onChange(of: authService.isAuthenticated) { authed in
                    if authed {
                        // Save profile details
                        authService.profile = UserProfile(name: name, username: username, email: viewModel.email)
                        dismiss()
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Register")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
            }
        }
    }
}


