//
//  UsageSnapshot.swift
//  ManawellCore
//

import Foundation

/// A point-in-time read of a single provider's usage, as served by the Mac agent's
/// `GET /v1/usage` endpoint (or produced by `DemoUsageProvider`).
///
/// This is the wire contract shared between the iOS app, its widgets/Live Activity,
/// and the macOS agent — keep its `Codable` shape stable across all of them.
public struct UsageSnapshot: Codable, Equatable, Hashable, Sendable {
    /// Display name of the provider, e.g. "Claude".
    public var providerName: String
    /// Human label for the usage window, e.g. "5h session" or "Weekly cap".
    public var windowLabel: String
    /// Percent of the window consumed, on a 0–100 scale.
    public var percentUsed: Double
    /// When this window next resets to zero.
    public var resetsAt: Date
    /// When this snapshot was fetched.
    public var lastUpdated: Date

    public init(
        providerName: String,
        windowLabel: String,
        percentUsed: Double,
        resetsAt: Date,
        lastUpdated: Date
    ) {
        self.providerName = providerName
        self.windowLabel = windowLabel
        self.percentUsed = percentUsed
        self.resetsAt = resetsAt
        self.lastUpdated = lastUpdated
    }
}

public extension UsageSnapshot {
    /// `percentUsed` rendered with one decimal place, e.g. "24.3%" — used everywhere
    /// the dashboard, widget, and Live Activity display the figure so they stay in sync.
    var formattedPercent: String {
        String(format: "%.1f%%", percentUsed)
    }
}
