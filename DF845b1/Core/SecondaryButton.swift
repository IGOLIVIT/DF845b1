//
//  SecondaryButton.swift
//  DF845b1
//

import SwiftUI

struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(Color("AppTextPrimary"))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color("AppSurface"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color("AppStroke"), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .scaleEffect(pressed ? 0.98 : 1)
        .animation(.easeInOut(duration: 0.15), value: pressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded { _ in pressed = false }
        )
    }
}
