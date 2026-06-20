//
//  ConnectionProfile.swift
//  ManawellCore
//

import Foundation

/// Connection details for reaching a Mac agent directly over a user-controlled
/// network path (Tailscale, LAN, port-forward) — name, host/port, and the bearer
/// secret minted by the agent during QR pairing.
///
/// The agent encodes the non-`id` fields into the pairing QR; the iOS app scans it,
/// assigns a local `id`, and persists the result.
public struct ConnectionProfile: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var name: String
    public var host: String
    public var port: Int
    public var bearerSecret: String

    public init(id: UUID = UUID(), name: String, host: String, port: Int, bearerSecret: String) {
        self.id = id
        self.name = name
        self.host = host
        self.port = port
        self.bearerSecret = bearerSecret
    }
}
