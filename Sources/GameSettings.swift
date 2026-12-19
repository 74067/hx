
import Foundation

struct GameSettings: Codable {

    var unlimitedCoins: Bool
    var unlimitedItems: Bool
    var invincible: Bool
    var unlockCharacters: Bool

    init(
        unlimitedCoins: Bool = false,
        unlimitedItems: Bool = false,
        invincible: Bool = false,
        unlockCharacters: Bool = false
    ) {
        self.unlimitedCoins = unlimitedCoins
        self.unlimitedItems = unlimitedItems
        self.invincible = invincible
        self.unlockCharacters = unlockCharacters
    }

    enum CodingKeys: String, CodingKey {
        case unlimitedCoins
        case unlimitedItems
        case invincible
        case unlockCharacters
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        unlimitedCoins = try container.decodeIfPresent(Bool.self, forKey: .unlimitedCoins) ?? false
        unlimitedItems = try container.decodeIfPresent(Bool.self, forKey: .unlimitedItems) ?? false
        invincible = try container.decodeIfPresent(Bool.self, forKey: .invincible) ?? false
        unlockCharacters = try container.decodeIfPresent(Bool.self, forKey: .unlockCharacters) ?? false
    }
}
