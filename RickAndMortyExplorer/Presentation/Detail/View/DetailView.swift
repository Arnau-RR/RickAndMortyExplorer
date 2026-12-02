//
//  DetailView.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

struct DetailView: View {

    @StateObject private var viewModel: DetailViewModel

    init(viewModel: DetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Cargando personaje...")

            } else if let errorMessage = viewModel.errorMessage {
                ContentUnavailableView(
                    "Error",
                    systemImage: "exclamationmark.triangle",
                    description: Text(errorMessage)
                )

            } else if let character = viewModel.character {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {

                        AsyncImage(url: character.imageURL) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        Text(character.name)
                            .font(.largeTitle.bold())

                        Group {
                            detailRow("Status", character.status)
                            detailRow("Species", character.species)
                            detailRow("Gender", character.gender)
                            detailRow("Origin", character.origin)
                            detailRow("Location", character.location)
                        }
                    }
                    .padding()
                }

            } else {
                ContentUnavailableView(
                    "Personaje no disponible",
                    systemImage: "person.crop.circle.badge.questionmark"
                )
            }
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.loadCharacter()
        }
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .fontWeight(.semibold)

            Spacer()

            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }
}
