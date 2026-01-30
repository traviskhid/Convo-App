//
//  PasswordField.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct PasswordField: View {
    @Binding var text: String
    @State private var isSecure: Bool = true
    
    var body: some View {
        HStack {
            Group {
                if isSecure {
                    SecureField("Password", text: $text)
                        .textContentType(.password)
                } else {
                    TextField("Password", text: $text)
                        .textContentType(.password)
                }
            }
            Button(action: { isSecure.toggle() }) {
                Image(systemName: isSecure ? "eye.slash" : "eye")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(AppConstants.Colors.surface)
        .cornerRadius(AppConstants.CornerRadius.md)
    }
}


