import SwiftUI

struct SUICharacterListScreenView: SUIRootContent {

    typealias ViewState = CharacterListScreenViewState
    typealias Action = CharacterListScreenAction

    private let viewStore: ViewStore

    init(viewStore: ViewStore) {
        self.viewStore = viewStore
    }

    var body: some View {
        ZStack {
            switch viewStore.loadingState {
            case .loading:
                buildLoadingView()
            case .failure(let error):
                buildFailureView(error: error)
            case .loaded(let data):
                buildLoadedView(data: data)
            }
        }
        .onAppear {
            switch viewStore.loadingState {
            case .loading:
                viewStore.send(.loadCharacters)
            default:
                break
            }
        }
    }
    
    // MARK: - Private Methods
    
    @ViewBuilder
    private func buildLoadingView() -> some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Загружаю персонажей...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    @ViewBuilder
    private func buildFailureView(error: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundColor(.red)
            
            Text("Ошибка загрузки")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(error)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Попробовать снова") {
                viewStore.send(.loadCharacters)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    @ViewBuilder
    private func buildLoadedView(data: CharacterList) -> some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Array(viewStore.allCharacters.enumerated()), id: \.element.id) { index, character in
                    CharacterCardView(character: character) {
                        viewStore.send(.characterTapped(character))
                    }
                    .onAppear {
                        viewStore.send(.loadNextPageIfNeeded(index))
                    }
                }
                if viewStore.isLoadingMore {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Загружаю ещё...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
}
