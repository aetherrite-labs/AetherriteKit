import XCTest
import SwiftUI
@testable import BrandLogos

final class BrandLogosTests: XCTestCase {

    func testEveryProviderHasBothStyleAssets() throws {
        for logo in BrandLogo.allCases {
            for style in LogoStyle.allCases {
                #if canImport(UIKit)
                XCTAssertNotNil(
                    logo.uiImage(style),
                    "Missing \(style.rawValue) asset for \(logo.rawValue)"
                )
                #elseif canImport(AppKit)
                XCTAssertNotNil(
                    logo.nsImage(style),
                    "Missing \(style.rawValue) asset for \(logo.rawValue)"
                )
                #endif
            }
        }
    }

    func testDefaultStyleIsNeutral() {
        XCTAssertEqual(BrandLogos.defaultStyle, .neutral)
    }

    func testAssetNaming() {
        XCTAssertEqual(BrandLogo.claude.assetName(for: .neutral), "claude-neutral")
        XCTAssertEqual(BrandLogo.openai.assetName(for: .official), "openai-official")
    }

    func testDisplayNames() {
        XCTAssertEqual(BrandLogo.claude.displayName, "Claude")
        XCTAssertEqual(BrandLogo.openai.displayName, "OpenAI")
        XCTAssertEqual(BrandLogo.gemini.displayName, "Gemini")
    }

    func testProviderNameMatching() {
        XCTAssertEqual(BrandLogo(providerName: "Claude"), .claude)
        XCTAssertEqual(BrandLogo(providerName: "GPT-4"), .openai)
        XCTAssertEqual(BrandLogo(providerName: "Gemini"), .gemini)
        XCTAssertEqual(BrandLogo(providerName: "Claude 3.5 Sonnet"), .claude)
        XCTAssertEqual(BrandLogo(providerName: "ChatGPT"), .openai)
        XCTAssertNil(BrandLogo(providerName: "Mistral Large"))
    }
}
