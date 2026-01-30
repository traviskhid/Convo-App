//
//  EnhancedProfileView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct EnhancedProfileView: View {
    @EnvironmentObject var authService: AuthService
    @State private var showEditProfile = false
    @State private var showAvatarPicker = false
    @State private var showSocialHandles = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    ProfileHeaderView(
                        user: authService.profile,
                        onEditAvatar: {
                            showAvatarPicker = true
                        }
                    )
                    
                    // Profile Stats
                    ProfileStatsView()
                    
                    // Bio Section
                    BioSectionView()
                    
                    // Social Handles
                    // Note: username and url are let constants, cannot be modified here.
                    // In a real app, you'd create a new SocialHandle with updated values.
                    SocialHandlesView(
                        onEdit: {
                            showSocialHandles = true
                        }
                    )
                    
                    // Content Tabs
                    ProfileContentTabsView()
                }
                .padding()
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showEditProfile = true
                    }
                }
            }
        }
        // .sheet(isPresented: $showEditProfile) {
        //     EnhancedEditProfileView()
        //         .environmentObject(authService)
        // }
        .sheet(isPresented: $showAvatarPicker) {
            AvatarPickerView { selectedImage in
                // Update avatar
                if let image = selectedImage {
                    updateAvatar(image)
                }
            }
        }
        .sheet(isPresented: $showSocialHandles) {
            SocialHandlesEditView()
        }
    }
    
    private func updateAvatar(_ image: UIImage) {
        // In a real app, you would upload the image and update the profile
        print("Avatar updated with image")
    }
}

struct ProfileHeaderView: View {
    let user: UserProfile?
    let onEditAvatar: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Avatar
            ZStack {
                AsyncImage(url: URL(string: user?.profileImage ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(width: 120, height: 120)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.blue, lineWidth: 3)
                )
                
                // Edit Avatar Button
                Button(action: onEditAvatar) {
                    Image(systemName: "camera.fill")
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.blue)
                        .clipShape(Circle())
                }
                .offset(x: 40, y: 40)
            }
            
            // Name and Username
            VStack(spacing: 4) {
                Text(user?.name ?? "User Name")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("@\(user?.username ?? "username")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            // Follow/Message Buttons
            HStack(spacing: 12) {
                Button("Follow") {
                    // Handle follow
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                
                Button("Message") {
                    // Handle message
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
        }
    }
}

struct ProfileStatsView: View {
    var body: some View {
        HStack(spacing: 0) {
            StatItem(title: "Posts", count: 42)
            Divider()
            StatItem(title: "Followers", count: 1280)
            Divider()
            StatItem(title: "Following", count: 256)
        }
        .padding(.vertical)
    }
}

struct StatItem: View {
    let title: String
    let count: Int
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct BioSectionView: View {
    @State private var bio = "Digital creator, photographer, and travel enthusiast. 📸✈️"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bio")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(bio)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct SocialHandlesView: View {
    let onEdit: () -> Void
    
    @State private var socialHandles = [
        SocialHandle(platform: .instagram, username: "@johndoe", url: "https://instagram.com/johndoe"),
        SocialHandle(platform: .twitter, username: "@johndoe", url: "https://twitter.com/johndoe"),
        SocialHandle(platform: .tiktok, username: "@johndoe", url: "https://tiktok.com/@johndoe")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Social Links")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("Edit") {
                    onEdit()
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            ForEach(socialHandles) { handle in
                SocialHandleRow(handle: handle)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct SocialHandleRow: View {
    let handle: SocialHandle
    
    var body: some View {
        HStack {
            Image(systemName: handle.platform.icon)
                .foregroundColor(handle.platform.color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(handle.platform.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(handle.username)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                // Open social link
            }) {
                Image(systemName: "arrow.up.right")
                    .foregroundColor(.blue)
                    .font(.caption)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ProfileContentTabsView: View {
    @State private var selectedTab = 0
    
    private let tabs = ["Posts", "Stories", "Liked"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Tab Picker
            Picker("Content Type", selection: $selectedTab) {
                ForEach(0..<tabs.count, id: \.self) { index in
                    Text(tabs[index]).tag(index)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.bottom)
            
            // Content Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 2) {
                ForEach(0..<12) { index in
                    AsyncImage(url: URL(string: "https://via.placeholder.com/150")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(height: 120)
                    .clipShape(Rectangle())
                }
            }
        }
    }
}

// MARK: - Avatar Picker

struct AvatarPickerView: View {
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showCamera = false
    
    let onImageSelected: (UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Current Avatar Preview
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 200, height: 200)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.blue, lineWidth: 4)
                        )
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .overlay(
                            Image(systemName: "person.circle")
                                .font(.system(size: 80))
                                .foregroundColor(.gray)
                        )
                }
                
                Text("Choose your profile picture")
                    .font(.headline)
                
                // Action Buttons
                VStack(spacing: 16) {
                    Button(action: {
                        showCamera = true
                    }) {
                        HStack {
                            Image(systemName: "camera.fill")
                            Text("Take Photo")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        showImagePicker = true
                    }) {
                        HStack {
                            Image(systemName: "photo.on.rectangle")
                            Text("Choose from Library")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Profile Picture")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        onImageSelected(selectedImage)
                        dismiss()
                    }
                    .disabled(selectedImage == nil)
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraCaptureView { image in
                selectedImage = image
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
    }
}

// MARK: - Social Handles

struct SocialHandle: Identifiable {
    let id = UUID()
    let platform: SocialPlatform
    var username: String
    var url: String
}

enum SocialPlatform: String, CaseIterable {
    case instagram = "Instagram"
    case twitter = "Twitter"
    case tiktok = "TikTok"
    case youtube = "YouTube"
    case linkedin = "LinkedIn"
    case github = "GitHub"
    
    var icon: String {
        switch self {
        case .instagram:
            return "camera.fill"
        case .twitter:
            return "bird.fill"
        case .tiktok:
            return "music.note"
        case .youtube:
            return "play.rectangle.fill"
        case .linkedin:
            return "briefcase.fill"
        case .github:
            return "chevron.left.forwardslash.chevron.right"
        }
    }
    
    var color: Color {
        switch self {
        case .instagram:
            return .pink
        case .twitter:
            return .blue
        case .tiktok:
            return .black
        case .youtube:
            return .red
        case .linkedin:
            return .blue
        case .github:
            return .gray
        }
    }
}

struct SocialHandlesEditView: View {
    @State private var socialHandles: [SocialHandle] = []
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(socialHandles) { handle in
                    SocialHandleEditRow(handle: handle)
                }
                .onDelete(perform: deleteHandles)
                
                Section {
                    Button("Add Social Handle") {
                        addNewHandle()
                    }
                }
            }
            .navigationTitle("Social Links")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadSocialHandles()
        }
    }
    
    private func loadSocialHandles() {
        socialHandles = [
            SocialHandle(platform: .instagram, username: "@johndoe", url: "https://instagram.com/johndoe"),
            SocialHandle(platform: .twitter, username: "@johndoe", url: "https://twitter.com/johndoe")
        ]
    }
    
    private func addNewHandle() {
        let newHandle = SocialHandle(platform: .instagram, username: "", url: "")
        socialHandles.append(newHandle)
    }
    
    private func deleteHandles(offsets: IndexSet) {
        socialHandles.remove(atOffsets: offsets)
    }
}

struct SocialHandleEditRow: View {
    @State var handle: SocialHandle
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: handle.platform.icon)
                    .foregroundColor(handle.platform.color)
                    .frame(width: 24)
                
                Text(handle.platform.rawValue)
                    .font(.headline)
                
                Spacer()
            }
            
            TextField("Username", text: $handle.username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            TextField("URL", text: $handle.url)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Image Picker

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct EnhancedProfileView_Previews: PreviewProvider {
    static var previews: some View {
        EnhancedProfileView()
            .environmentObject(AuthService())
    }
}
