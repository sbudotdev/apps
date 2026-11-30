import Foundation
@testable import SbuRewind

/// Synthetic voices from macOS `say`, 16 kHz mono: two phrases (trentini, capra) by three voices (alice, eddy, flo),
/// plus trentini by alice 20% slower.
enum Fixture {
    private final class Token {}

    static func clip(_ name: String) throws -> AudioClip {
        guard let url = Bundle(for: Token.self).url(forResource: name, withExtension: "wav") else { throw CocoaError(.fileNoSuchFile) }
        return try AudioClip(contentsOf: url)
    }
}
