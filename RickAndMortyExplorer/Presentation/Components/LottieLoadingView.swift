//
//  LottieLoadingView.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI
import Lottie

struct LottieLoadingView: View {

    var body: some View {
        LottieView(
            animation: .named("InterdimensionalPortalLoading")
        )
        .playing(loopMode: .loop)
        .frame(width: 240, height: 240)
    }
}
