import Foundation
import Observation

/// Lower camelCase `destination` ids accepted by the `appstoreevent` universal link
/// (`https://www.256arts.com/countdowns/appstoreevent`). See AGENTS.md for the canonical link format.
enum AppStoreEventDestination: String {
    case addCommonEvent
    case addMovieEvent
    case importCalendar
}

/// Parses the `appstoreevent` universal link App Store events use to deep link into Countdowns.
/// Pure and side-effect free so it can be unit tested without touching `CountdownsApp`'s UI state.
struct AppStoreEventLink: Equatable {
    /// Decoded, user-visible plain text from `?title=`. Not a localization key.
    var title: String?
    /// `nil` for a bare link or an unrecognized `?destination=` value.
    var destination: AppStoreEventDestination?

    static func parse(_ url: URL) -> AppStoreEventLink? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == "https",
              components.host == "www.256arts.com",
              components.path == "/countdowns/appstoreevent" else {
            return nil
        }

        // First occurrence wins so a duplicated or malformed query item can't override it.
        let title = components.queryItems?.first(where: { $0.name == "title" })?.value.flatMap { $0.isEmpty ? nil : $0 }
        let destination = components.queryItems?
            .first(where: { $0.name == "destination" })
            .flatMap { AppStoreEventDestination(rawValue: $0.value ?? "") }
        return AppStoreEventLink(title: title, destination: destination)
    }
}

/// Shared navigation state the app observes so that App Intents (e.g. "Open my birthday countdown")
/// can drive the UI after launching the app.
@MainActor
@Observable
final class AppNavigation {

    static let shared = AppNavigation()

    private init() { }

    /// The event the app should present. Set by `OpenCountdownIntent` when Siri opens a countdown.
    var selectedEvent: Event?

    /// Set by the `appstoreevent` universal link handler in `CountdownsApp`; `UpcomingList` observes
    /// it to open the matching "add event" sheet, then clears it back to nil.
    var pendingAppStoreEventDestination: AppStoreEventDestination?
}
