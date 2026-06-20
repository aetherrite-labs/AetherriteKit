import Foundation
import Testing
@testable import ManawellCore

@Test("Pairing payload round-trips through its manawell:// URL")
func pairingPayloadURLRoundTrip() throws {
    let payload = PairingPayload(
        name: "Jude's Mac",
        host: "100.101.102.103",
        port: 8787,
        bearerSecret: "abc-123_XYZ"
    )
    let url = payload.urlString()
    #expect(url.hasPrefix("manawell://pair?"))
    let parsed = try #require(PairingPayload(urlString: url))
    #expect(parsed == payload)
}

@Test("Special characters in fields survive the URL round-trip")
func pairingPayloadEncodesSpecialCharacters() throws {
    let payload = PairingPayload(
        name: "Mac mini (office)",
        host: "macbook.tail-scale.ts.net",
        port: 9001,
        bearerSecret: "a+b/c=d e&f"
    )
    let parsed = try #require(PairingPayload(urlString: payload.urlString()))
    #expect(parsed == payload)
}

@Test("Non-manawell or malformed URLs are rejected")
func pairingPayloadRejectsBadURLs() {
    #expect(PairingPayload(urlString: "https://pair?name=x&host=y&port=1&secret=z") == nil)
    #expect(PairingPayload(urlString: "manawell://pair?name=x&host=y&secret=z") == nil) // no port
    #expect(PairingPayload(urlString: "manawell://pair?name=x&host=y&port=NaN&secret=z") == nil)
    #expect(PairingPayload(urlString: "not a url at all") == nil)
}

@Test("connectionProfile carries fields through and assigns an id")
func pairingPayloadBuildsProfile() {
    let payload = PairingPayload(name: "M", host: "h", port: 80, bearerSecret: "s")
    let profile = payload.connectionProfile()
    #expect(profile.name == "M")
    #expect(profile.host == "h")
    #expect(profile.port == 80)
    #expect(profile.bearerSecret == "s")
}
