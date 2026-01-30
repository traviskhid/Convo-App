//
//  AuthService.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

final class AuthService: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUserEmail: String? = nil
    @Published var rememberMe: Bool = false
    @Published var profile: UserProfile? = nil
    
    private let userDefaults = UserDefaults.standard
    private let rememberMeKey = "rememberMe"
    private let userEmailKey = "userEmail"
    private let userProfileKey = "userProfile"
    
    init() {
        loadPersistedData()
    }
    
    func login(email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if email.contains("@") && password.count >= 6 {
                self.currentUserEmail = email
                self.isAuthenticated = true
                if self.profile == nil {
                    self.profile = UserProfile(name: "", username: "", email: email)
                }
                self.persistUserData()
                completion(.success(()))
            } else {
                completion(.failure(NSError(domain: "Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid credentials"])) )
            }
        }
    }
    
    func register(email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if email.contains("@") && password.count >= 6 {
                self.currentUserEmail = email
                self.isAuthenticated = true
                self.profile = UserProfile(name: "", username: "", email: email)
                self.persistUserData()
                completion(.success(()))
            } else {
                completion(.failure(NSError(domain: "Auth", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid email or weak password"])) )
            }
        }
    }
    
    func logout() {
        currentUserEmail = nil
        isAuthenticated = false
        if !rememberMe { 
            profile = nil
            clearPersistedData()
        }
    }
    
    // MARK: - OAuth Stubs
    func signInWithApple(completion: @escaping (Result<Void, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.currentUserEmail = "apple_user@convo.app"
            self.isAuthenticated = true
            self.persistUserData()
            completion(.success(()))
        }
    }
    
    func signInWithGoogle(completion: @escaping (Result<Void, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.currentUserEmail = "google_user@convo.app"
            self.isAuthenticated = true
            self.persistUserData()
            completion(.success(()))
        }
    }
    
    // MARK: - Persistence Methods
    private func loadPersistedData() {
        rememberMe = userDefaults.bool(forKey: rememberMeKey)
        
        if rememberMe {
            if let email = userDefaults.string(forKey: userEmailKey) {
                currentUserEmail = email
                isAuthenticated = true
            }
            
            if let profileData = userDefaults.data(forKey: userProfileKey),
               let profile = try? JSONDecoder().decode(UserProfile.self, from: profileData) {
                self.profile = profile
            }
        }
    }
    
    private func persistUserData() {
        userDefaults.set(rememberMe, forKey: rememberMeKey)
        
        if rememberMe {
            if let email = currentUserEmail {
                userDefaults.set(email, forKey: userEmailKey)
            }
            
            if let profile = profile,
               let profileData = try? JSONEncoder().encode(profile) {
                userDefaults.set(profileData, forKey: userProfileKey)
            }
        }
    }
    
    private func clearPersistedData() {
        userDefaults.removeObject(forKey: rememberMeKey)
        userDefaults.removeObject(forKey: userEmailKey)
        userDefaults.removeObject(forKey: userProfileKey)
    }
    
    func updateRememberMe(_ remember: Bool) {
        rememberMe = remember
        persistUserData()
    }
}


