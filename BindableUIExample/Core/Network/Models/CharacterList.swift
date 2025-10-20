import Foundation

struct CharacterList: Codable, Equatable {
    let info: PageInfo
    let results: [Character]
}

struct PageInfo: Codable, Equatable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}

struct Character: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let status: CharacterStatus
    let species: String
    let type: String
    let gender: Gender
    let origin: Location
    let location: Location
    let image: String
    let episode: [String]
    let url: String
    let created: String

    var createdDate: Date? {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: created)
    }
}

enum CharacterStatus: String, Codable, Equatable {
    case alive = "Alive"
    case dead = "Dead"
    case unknown = "unknown"
}

enum Gender: String, Codable, Equatable {
    case male = "Male"
    case female = "Female"
    case genderless = "Genderless"
    case unknown = "unknown"
}

struct Location: Codable, Equatable {
    let name: String
    let url: String
}
