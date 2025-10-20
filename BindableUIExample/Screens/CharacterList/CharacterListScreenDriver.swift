import Combine
import Foundation

final class CharacterListScreenDriver: CombineBindableViewDriver<CharacterListScreenViewState, CharacterListScreenAction> {
    @Published
    private var loadingState: LoadingState = .loading
    @Published
    private var allCharacters: [Character] = []
    @Published
    private var currentPage: Int = 1
    @Published
    private var isLoadingMore: Bool = false

    private let router: RootScreenRouter?
    private let characterService: CharacterServiceInput
    private var cancellables = Set<AnyCancellable>()

    
    init(
        router: RootScreenRouter? = nil,
        characterService: CharacterServiceInput
    ) {
        self.router = router
        self.characterService = characterService
    }

    override func viewState() -> CharacterListScreenViewState {
        CharacterListScreenViewState(
            loadingState: loadingState,
            allCharacters: allCharacters,
            currentPage: currentPage,
            isLoadingMore: isLoadingMore
        )
    }
    
    func startLoadingCharacters() {
        recieve(.loadCharacters)
    }

    override func recieve(_ action: CharacterListScreenAction) {
        super.recieve(action)
        switch action {
        case .loadCharacters:
            loadCharacters()
        case .success(let data):
            handleLoadSuccess(data)
        case .failure(let error):
            handleLoadFailure(error)
        case .loadNextPage:
            loadNextPage()
        case .loadNextPageIfNeeded(let currentIndex):
            guard case .loaded(let currentData) = loadingState else { return }
            let totalCharacters = allCharacters.count
            let threshold = max(1, totalCharacters - 5)
            if currentData.info.next != nil && currentIndex >= threshold {
                recieve(.loadNextPage)
            }
        case .characterTapped(let character):
            router?.showCharacterDetail(characterId: character.id)
        }
    }

    // MARK: - Private Methods
    
    private func loadCharacters() {
        loadingState = .loading
        
        characterService.characters(page: 1)
            .sink(
                receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .failure(let error):
                        self?.handleLoadFailure(error.localizedDescription)
                    case .finished:
                        break
                    }
                },
                receiveValue: { [weak self] data in
                    self?.handleLoadSuccess(data)
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadNextPage() {
        guard case .loaded(let currentData) = loadingState,
              currentData.info.next != nil,
              !isLoadingMore else { return }
        
        isLoadingMore = true
        
        characterService.characters(page: currentPage + 1)
            .sink(
                receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .failure(let error):
                        self?.handleLoadMoreFailure(error.localizedDescription)
                    case .finished:
                        break
                    }
                },
                receiveValue: { [weak self] data in
                    self?.handleLoadMoreSuccess(data)
                }
            )
            .store(in: &cancellables)
    }
    
    private func handleLoadSuccess(_ data: CharacterList) {
        loadingState = .loaded(data)
        allCharacters = data.results
        currentPage = 1
    }
    
    private func handleLoadMoreSuccess(_ data: CharacterList) {
        allCharacters.append(contentsOf: data.results)
        currentPage += 1
        isLoadingMore = false

        let characters = CharacterList(
            info: data.info,
            results: allCharacters
        )
        
        loadingState = .loaded(characters)
    }
    
    private func handleLoadMoreFailure(_ error: String) {
        isLoadingMore = false
    }
    
    private func handleLoadFailure(_ error: String) {
        loadingState = .failure(error)
    }
}
