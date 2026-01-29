//
//  CardView.swift
//  DF845b1
//

import SwiftUI

struct CardView<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color("AppSurface"))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color("AppStroke"), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}
