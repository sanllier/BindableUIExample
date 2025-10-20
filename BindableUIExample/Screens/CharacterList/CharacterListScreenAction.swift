enum CharacterListScreenAction {
    case loadCharacters
    case success(CharacterList)
    case failure(String)
    case loadNextPage
    case loadNextPageIfNeeded(Int)
    case characterTapped(Character)
}
