enum LoadingState: Equatable {
    case loading
    case failure(String)
    case loaded(CharacterList)
}

struct CharacterListScreenViewState: Equatable {
    var loadingState: LoadingState = .loading
    var allCharacters: [Character] = []
    var currentPage: Int = 1
    var isLoadingMore: Bool = false
}
