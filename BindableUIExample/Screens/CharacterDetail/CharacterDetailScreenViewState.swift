import Foundation

struct CharacterDetailScreenViewState: Equatable {
    enum LoadingState: Equatable {
        case loading
        case loaded(Character)
        case failure(String)
    }
    
    let loadingState: LoadingState
    let characterId: Int
    
    var character: Character? {
        switch loadingState {
        case .loaded(let character):
            return character
        default:
            return nil
        }
    }
}
