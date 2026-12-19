import Foundation
import SwiftUI

@MainActor
final class SettingsManager: ObservableObject {

    @Published var settings: GameSettings {
        didSet {
            save()
        }
    }

    private let key = "SnowModifierSettings"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode(
               GameSettings.self, from: data
           ) {
            settings = saved
        } else {
            settings = GameSettings()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}