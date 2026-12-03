//
//  CharacterRowView.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

struct CharacterRowView: View {

    let character: RMCharacter

    var body: some View {
        HStack(spacing: 12) {

            AsyncImage(url: character.imageURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()

                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                case .failure:
                    Image(systemName: "person.crop.circle")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.secondary)

                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 75, height: 75)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 5) {
                Text(character.name)
                    .font(.headline)

                Text("\(character.species) · \(character.status)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(String(format: String(localized: "character.origin"), character.origin))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
            
        }
        .padding(.vertical, 5)
    }
}
