//
//  AuthViewModel.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

final class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    
    private let authService: AuthService
    
    init(authService: AuthService) {
        self.authService = authService
    }
    
    var canSubmit: Bool {
        !email.isEmpty && !password.isEmpty
    }
    
    func login() {
        guard canSubmit else { return }
        isLoading = true
        error = nil
        authService.login(email: email, password: password) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                if case .failure(let err) = result { self.error = err.localizedDescription }
            }
        }
    }
    
    func register() {
        guard canSubmit else { return }
        isLoading = true
        error = nil
        authService.register(email: email, password: password) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                if case .failure(let err) = result { self.error = err.localizedDescription }
            }
        }
    }
}


