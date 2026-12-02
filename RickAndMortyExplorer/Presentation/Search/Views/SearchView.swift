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
            Group {
                if viewModel.isLoading {
                    LoadingView(
                            title: "Explorando el multiverso...",
                            subtitle: "Buscando personajes"
                        )
                } else if let errorMessage = viewModel.errorMessage {
                    errorView(errorMessage)
                } else if viewModel.characters.isEmpty && viewModel.hasSearched {
                    ContentUnavailableView(
                        "Personaje no encontrado",
                        systemImage: "person.crop.circle.badge.questionmark",
                        description: Text("No hemos encontrado personajes con ese nombre. Prueba otra búsqueda.")
                    )
                } else if viewModel.characters.isEmpty {
                    ContentUnavailableView(
                        "Busca personajes",
                        systemImage: "magnifyingglass",
                        description: Text("Escribe un nombre para comenzar.")
                    )
                
                } else {
                    List(viewModel.characters) { character in
                        NavigationLink {
                            DetailView(
                                viewModel: viewModel.makeDetailViewModel(for: character)
                            )
                        } label: {
                            CharacterRowView(character: character)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Rick and Morty")
            .searchable(
                text: $viewModel.query,
                prompt: "Busca un personaje..."
            )
            .onSubmit(of: .search) {
                viewModel.search()
            }
            .onChange(of: viewModel.query) { _, newValue in
                if newValue.isEmpty {
                    viewModel.cancelSearch()
                    viewModel.clearResults()
                }
            }
        }
    }

    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Algo ha salido mal", systemImage: "wifi.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button("Reintentar") {
                viewModel.search()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
