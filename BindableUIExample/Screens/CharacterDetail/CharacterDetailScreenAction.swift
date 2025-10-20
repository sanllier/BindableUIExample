import Foundation

enum CharacterDetailScreenAction {
    case loadCharacter(id: Int)
    case success(Character)
    case failure(String)
}
