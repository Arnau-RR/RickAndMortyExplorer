//
//  GlassCard.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

struct GlassCard<Content: View>: View {
    private let content: Content
    private let cornerRadius: CGFloat

    init(
        cornerRadius: CGFloat = 28,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(.white.opacity(0.18), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.05),radius: 15,x: 0,y: 8)
    }
}
