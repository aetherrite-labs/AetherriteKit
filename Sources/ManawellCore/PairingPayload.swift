//
//  PairingPayload.swift
//  ManawellCore
//

import Foundation

/// The data encoded into the pairing QR: everything the phone needs to reach and
/// authenticate with an agent. It's a `ConnectionProfile` without the locally-assigned
/// `id` — the app mints that when it saves the scanned profile.
///
/// Wire form is a deep link, `manawell://pair?name=…&host=…&port=…&secret=…`, so a future
/// build can also pair by tapping the link (not only by scanning). Defined here in
/// `ManawellCore` so the agent that *builds* it and the app that *parses* it share one
/// implementation.
public struct PairingPayload: Codable, Equatable, Sendable {
    public var name: String
    public var host: String
    public var port: Int
    public var bearerSecret: String

    public init(name: String, host: String, port: Int, bearerSecret: String) {
        self.name = name
        self.host = host
        self.port = port
        self.bearerSecret = bearerSecret
    }

    public static let scheme = "manawell"
    public static let action = "pair"

    /// The `manawell://pair?…` deep link to encode in the QR.
    public func urlString() -> String {
        var components = URLComponents()
        components.scheme = Self.scheme
        components.host = Self.action
        components.queryItems = [
            URLQueryItem(name: "name", value: name),
            URLQueryItem(name: "host", value: host),
            URLQueryItem(name: "port", value: String(port)),
            URLQueryItem(name: "secret", value: bearerSecret),
        ]
        return components.url?.absoluteString ?? ""
    }

    /// Parses a scanned/typed `manawell://pair?…` link back into a payload.
    public init?(urlString: String) {
        guard let components = URLComponents(string: urlString),
              components.scheme == Self.scheme,
              components.host == Self.action,
              let items = components.queryItems
        else { return nil }

        var values: [String: String] = [:]
        for item in items where item.value != nil {
            values[item.name] = item.value
        }

        guard let name = values["name"],
              let host = values["host"],
              let portString = values["port"], let port = Int(portString),
              let secret = values["secret"], !secret.isEmpty
        else { return nil }

        self.init(name: name, host: host, port: port, bearerSecret: secret)
    }

    /// Builds a savable `ConnectionProfile`, assigning a fresh local `id`.
    public func connectionProfile() -> ConnectionProfile {
        ConnectionProfile(name: name, host: host, port: port, bearerSecret: bearerSecret)
    }
}
