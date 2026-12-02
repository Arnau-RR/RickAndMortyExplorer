//
//  SearchView.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

struct SearchView: View {

    @StateObject private var viewModel: SearchViewModel

    init(viewModel: SearchViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            VStack {
                // Buscador
                HStack {
                    TextField("Busca un personaje...", text: $viewModel.query)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.search)
                        .onSubmit {
                            viewModel.search()
                        }

                    Button {
                        viewModel.search()
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()

                // Indicador de carga
                if viewModel.isLoading {
                    ProgressView("Buscando personajes...")
                        .padding()
                }

                // Mensaje de error
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .padding()
                }

                // Resultados
                List(viewModel.characters) { character in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(character.name)
                            .font(.headline)

                        Text("\(character.species) · \(character.status)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Rick and Morty")
        }
    }
}

//#Preview {
//    SearchView()
//}
