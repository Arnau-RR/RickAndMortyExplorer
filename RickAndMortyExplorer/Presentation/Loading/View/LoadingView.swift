//
//  LoadingView.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

struct LoadingView: View {

    var title: String = String(localized: "loading.exploring_multiverse")
    var subtitle: String = String(localized: "loading.searching_characters")

    var body: some View {
        ZStack {
            backgroundView

            VStack(spacing: 20) {

                LottieLoadingView()

                VStack(spacing: 8) {
                    Text(title)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)

                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(30)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var backgroundView: some View {
        ZStack {
            Color(.systemBackground)

            Circle()
                .fill(.green.opacity(0.13))
                .frame(width: 250)
                .blur(radius: 90)
                .offset(x: 120, y: -200)

            Circle()
                .fill(.cyan.opacity(0.10))
                .frame(width: 250)
                .blur(radius: 90)
                .offset(x: -120, y: 200)
        }
        .ignoresSafeArea()
    }
}
