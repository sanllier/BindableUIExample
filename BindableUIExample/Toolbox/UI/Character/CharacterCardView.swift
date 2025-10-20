import SwiftUI

struct CharacterCardView: View {
    let character: Character
    let onTap: (() -> Void)?
    
    init(character: Character, onTap: (() -> Void)? = nil) {
        self.character = character
        self.onTap = onTap
    }

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(
                url: URL(string: character.image),
                placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            ProgressView()
                        )
                },
                image: { uiImage in
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                }
            )
            .frame(width: 80, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(character.name)
                    .font(.headline)
                    .lineLimit(1)

                HStack {
                    StatusIndicator(status: character.status)
                    Text(character.status.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Text(character.species)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                if !character.type.isEmpty {
                    Text(character.type)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Text("Локация: \(character.location.name)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .onTapGesture {
            onTap?()
        }
    }
}

struct StatusIndicator: View {
    let status: CharacterStatus

    var body: some View {
        Circle()
            .fill(statusColor)
            .frame(width: 8, height: 8)
    }

    private var statusColor: Color {
        switch status {
        case .alive:
            return .green
        case .dead:
            return .red
        case .unknown:
            return .gray
        }
    }
}
