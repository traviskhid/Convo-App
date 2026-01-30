//
//  CameraPreviewView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI
import AVFoundation

struct CameraPreviewView: UIViewRepresentable {
    let controller: CameraController
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        controller.configure(in: view)
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}


