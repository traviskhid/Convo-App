//
//  ForgotPasswordViewModel.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

final class ForgotPasswordViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var isLoading: Bool = false
    @Published var isSuccess: Bool = false
    @Published var errorMessage: String? = nil
    
    func sendResetLink() {
        guard !email.isEmpty else {
            errorMessage = "Please enter your email address"
            return
        }
        
        guard email.contains("@") else {
            errorMessage = "Please enter a valid email address"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        // Simulate network request
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.isLoading = false
            self.isSuccess = true
            
            // In a real app, you would:
            // 1. Send the email to your backend
            // 2. Backend sends reset email
            // 3. Handle success/error responses
            
            print("Reset link sent to: \(self.email)")
        }
    }
    
    func reset() {
        email = ""
        isLoading = false
        isSuccess = false
        errorMessage = nil
    }
}
