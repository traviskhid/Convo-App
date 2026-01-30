//
//  EditProfileView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct EditProfileView: View {
    @EnvironmentObject var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var username: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Profile")) {
                    TextField("Full name", text: $name)
                    TextField("Username", text: $username)
                }
                Section(footer: Text("Email can't be changed")) {
                    Text(authService.profile?.email ?? "")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Edit Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() } }
            }
            .onAppear {
                name = authService.profile?.name ?? ""
                username = authService.profile?.username ?? ""
            }
        }
    }
    
    private func save() {
        guard var profile = authService.profile else { return }
        profile.name = name
        profile.username = username
        authService.profile = profile
        dismiss()
    }
}


