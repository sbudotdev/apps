import Foundation

/// A social site that Sbu Social opens in its filtered browser, with its own Rules. The 1.0 keeps
/// three, chosen on 3/12/2026; the others' rules are in git history for a later version.
nonisolated enum Platform: String, CaseIterable, Codable, Identifiable, Hashable {
    case instagram, youtube, tiktok

    var id: Self { self }

    /// The site's own name, never translated.
    var name: String {
        switch self {
        case .instagram: "Instagram"
        case .youtube: "YouTube"
        case .tiktok: "TikTok"
        }
    }

    /// Where the browser starts: the feed of the people you follow where the site has one, the
    /// messages on TikTok.
    var homeURL: URL {
        let address = switch self {
        case .instagram: "https://www.instagram.com/?variant=following"
        case .youtube: "https://m.youtube.com/"
        case .tiktok: "https://www.tiktok.com/messages"
        }
        return URL(string: address)!
    }

    var rules: PlatformRules {
        PlatformRules.all[self] ?? PlatformRules()
    }
}
