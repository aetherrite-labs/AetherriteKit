import SwiftUI

/// Which artwork variant to render for a ``BrandLogo``.
///
/// - ``neutral``: generic, non-trademarked glyphs that ship with this package.
///   Safe for App Review and any context where you don't want trademark exposure.
/// - ``official``: each provider's real brand artwork. Using these is *your*
///   responsibility: follow the provider's trademark and brand guidelines, and
///   don't imply affiliation or endorsement. The assets shipped here are
///   placeholders — replace them with official artwork before use.
public enum LogoStyle: String, CaseIterable, Hashable, Sendable {
    case neutral
    case official
}

/// Library-wide configuration for ``BrandLogos``.
public enum BrandLogos {
    /// The style used when a ``BrandLogo`` is requested without an explicit one.
    ///
    /// Set this once at app launch — for example, drive it from a build flag so
    /// App Store builds stay on ``LogoStyle/neutral``:
    ///
    /// ```swift
    /// #if OFFICIAL_BRAND_ASSETS
    /// BrandLogos.defaultStyle = .official
    /// #endif
    /// ```
    public static var defaultStyle: LogoStyle = .neutral
}

/// An AI provider whose logo is bundled in the BrandLogos library.
public enum BrandLogo: String, CaseIterable, Identifiable, Hashable, Sendable {
    case claude
    case openai
    case gemini

    public var id: String { rawValue }

    /// Human-readable provider name, e.g. "OpenAI".
    public var displayName: String {
        switch self {
        case .claude: "Claude"
        case .openai: "OpenAI"
        case .gemini: "Gemini"
        }
    }

    /// A SwiftUI image for this provider, resolved from the package's bundle.
    /// - Parameter style: the artwork variant; defaults to ``BrandLogos/defaultStyle``.
    public func image(_ style: LogoStyle = BrandLogos.defaultStyle) -> Image {
        Image(assetName(for: style), bundle: .module)
    }

    /// The asset-catalog name backing this provider for a given style,
    /// e.g. `"claude-neutral"`.
    func assetName(for style: LogoStyle) -> String {
        "\(rawValue)-\(style.rawValue)"
    }
}

public extension BrandLogo {
    /// Best-effort match from a free-text provider or model name — e.g. `"GPT-4"` →
    /// `.openai`, `"Claude 3.5 Sonnet"` → `.claude`. Returns `nil` when nothing matches,
    /// so callers can fall back gracefully for providers without a bundled logo.
    init?(providerName: String) {
        let name = providerName.lowercased()
        func mentions(_ needles: [String]) -> Bool { needles.contains { name.contains($0) } }

        if mentions(["claude", "anthropic"]) {
            self = .claude
        } else if mentions(["openai", "gpt", "chatgpt", "o1", "o3"]) {
            self = .openai
        } else if mentions(["gemini", "google", "bard", "palm"]) {
            self = .gemini
        } else {
            return nil
        }
    }
}

#if canImport(UIKit)
import UIKit

public extension BrandLogo {
    /// A UIKit image for this provider, or `nil` if the asset is missing.
    func uiImage(_ style: LogoStyle = BrandLogos.defaultStyle) -> UIImage? {
        UIImage(named: assetName(for: style), in: .module, with: nil)
    }
}
#elseif canImport(AppKit)
import AppKit

public extension BrandLogo {
    /// An AppKit image for this provider, or `nil` if the asset is missing.
    func nsImage(_ style: LogoStyle = BrandLogos.defaultStyle) -> NSImage? {
        Bundle.module.image(forResource: NSImage.Name(assetName(for: style)))
    }
}
#endif
