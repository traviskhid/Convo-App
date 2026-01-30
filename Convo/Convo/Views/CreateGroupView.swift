//
//  CreateGroupView.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import SwiftUI

struct CreateGroupView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var groupService = GroupChatService.shared
    
    @State private var groupName = ""
    @State private var selectedParticipants: Set<String> = []
    @State private var searchText = ""
    
    // Mock contacts for selection
    let contacts = [
        UserProfile(id: UUID(), name: "Alice Smith", username: "alice", email: "alice@example.com", profileImage: "person.circle.fill"),
        UserProfile(id: UUID(), name: "Bob Jones", username: "bob", email: "bob@example.com", profileImage: "person.fill"),
        UserProfile(id: UUID(), name: "Charlie Brown", username: "charlie", email: "charlie@example.com", profileImage: "person.crop.circle"),
        UserProfile(id: UUID(), name: "Diana Prince", username: "diana", email: "diana@example.com", profileImage: "person.crop.circle.fill"),
        UserProfile(id: UUID(), name: "Evan Wright", username: "evan", email: "evan@example.com", profileImage: "person.circle")
    ]
    
    var filteredContacts: [UserProfile] {
        if searchText.isEmpty {
            return contacts
        } else {
            return contacts.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Group Info
                HStack {
                    Button(action: {
                        // Add group icon
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "camera.fill")
                                .font(.title)
                                .foregroundColor(.blue)
                        }
                    }
                    
                    TextField("Group Name", text: $groupName)
                        .textFieldStyle(.roundedBorder)
                        .padding(.leading)
                }
                .padding()
                
                // Search
                TextField("Search people", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                
                // Contact List
                List {
                    Section("Participants: \(selectedParticipants.count)") {
                        ForEach(filteredContacts) { contact in
                            HStack {
                                Image(systemName: contact.profileImage ?? "person.circle")
                                    .resizable()
                                    .frame(width: 40, height: 40)
                                    .foregroundColor(.gray)
                                
                                Text(contact.name)
                                    .font(.headline)
                                
                                Spacer()
                                
                                Button(action: {
                                    toggleSelection(contact)
                                }) {
                                    Image(systemName: selectedParticipants.contains(contact.id.uuidString) ? "checkmark.circle.fill" : "circle")
                                        .font(.title2)
                                        .foregroundColor(selectedParticipants.contains(contact.id.uuidString) ? .blue : .gray)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                toggleSelection(contact)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("New Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createGroup()
                    }
                    .disabled(groupName.isEmpty || selectedParticipants.isEmpty)
                }
            }
        }
    }
    
    private func toggleSelection(_ contact: UserProfile) {
        let id = contact.id.uuidString
        if selectedParticipants.contains(id) {
            selectedParticipants.remove(id)
        } else {
            selectedParticipants.insert(id)
        }
    }
    
    private func createGroup() {
        let participants = contacts.filter { selectedParticipants.contains($0.id.uuidString) }
        _ = groupService.createGroupChat(
            name: groupName,
            participants: participants,
            createdBy: "You"
        )
        dismiss()
    }
}
