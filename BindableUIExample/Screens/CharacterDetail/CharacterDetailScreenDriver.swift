import Combine
import Foundation

final class CharacterDetailScreenDriver: CombineBindableViewDriver<CharacterDetailScreenViewState, CharacterDetailScreenAction> {
    @Published
    private var loadingState: CharacterDetailScreenViewState.LoadingState = .loading

    private let characterId: Int
    private var cancellables = Set<AnyCancellable>()
    private let characterService: CharacterServiceInput

    init(
        characterId: Int,
        characterService: CharacterServiceInput
    ) {
        self.characterId = characterId
        self.characterService = characterService
    }

    override func viewState() -> CharacterDetailScreenViewState {
        CharacterDetailScreenViewState(
            loadingState: loadingState,
            characterId: characterId
        )
    }
    
    func startLoadingCharacter() {
        recieve(.loadCharacter(id: characterId))
    }

    override func recieve(_ action: CharacterDetailScreenAction) {
        super.recieve(action)
        switch action {
        case .loadCharacter(let id):
            loadCharacter(id: id)
        case .success(let character):
            handleLoadSuccess(character)
        case .failure(let error):
            handleLoadFailure(error)
        }
    }

    private func loadCharacter(id: Int) {
        loadingState = .loading
        
        characterService.character(id: id)
            .sink(
                receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .failure(let error):
                        self?.handleLoadFailure(error.localizedDescription)
                    case .finished:
                        break
                    }
                },
                receiveValue: { [weak self] character in
                    self?.handleLoadSuccess(character)
                }
            )
            .store(in: &cancellables)
    }
    
    private func handleLoadSuccess(_ character: Character) {
        loadingState = .loaded(character)
    }
    
    private func handleLoadFailure(_ error: String) {
        loadingState = .failure(error)
    }
}
