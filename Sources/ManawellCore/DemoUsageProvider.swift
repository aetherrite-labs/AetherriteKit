//
//  DemoUsageProvider.swift
//  ManawellCore
//

import Foundation

/// Produces canned `UsageSnapshot` values. Two roles:
///
/// 1. The iOS app's **Demo Mode**, which App Store reviewers must be able to see
///    (a reviewer has no Mac/Tailscale/agent to connect to).
/// 2. The agent's **graceful fallback** — if a real collector fails (no credentials,
///    rate limited, endpoint changed), the agent can serve demo data rather than crash.
///
/// Values are derived deterministically from the clock rather than randomly, so the
/// dashboard, widget, and previews all show smoothly progressing, believable usage
/// curves that climb toward a reset rather than jumping around. Each provider gets
/// its own window length, phase offset, and wobble so the curves don't move in lockstep.
public enum DemoUsageProvider {
    private struct ProviderProfile {
        let name: String
        let windowLabel: String
        let windowDuration: TimeInterval
        let phaseOffset: TimeInterval
        let ceiling: Double
        let wobbleAmplitude: Double
    }

    private static let profiles: [ProviderProfile] = [
        ProviderProfile(name: "Claude", windowLabel: "5h session", windowDuration: 5 * 60 * 60, phaseOffset: 0, ceiling: 90, wobbleAmplitude: 4),
        ProviderProfile(name: "GPT-4", windowLabel: "Weekly cap", windowDuration: 7 * 24 * 60 * 60, phaseOffset: 2 * 60 * 60, ceiling: 80, wobbleAmplitude: 6),
        ProviderProfile(name: "Gemini", windowLabel: "Daily quota", windowDuration: 24 * 60 * 60, phaseOffset: 5 * 60 * 60, ceiling: 70, wobbleAmplitude: 5),
    ]

    public static let providerName = profiles[0].name
    public static let windowLabel = profiles[0].windowLabel
    public static let windowDuration = profiles[0].windowDuration

    /// A single snapshot — kept for call sites (previews, placeholders) that only
    /// need one believable data point. Always the same provider as `providerName`.
    public static func snapshot(at date: Date = .now) -> UsageSnapshot {
        snapshot(for: profiles[0], at: date)
    }

    /// All tracked providers' snapshots, ranked highest usage first — what the
    /// dashboard, widget, and Live Activity slice down to a "top two" from.
    public static func snapshots(at date: Date = .now) -> [UsageSnapshot] {
        profiles
            .map { snapshot(for: $0, at: date) }
            .sorted { $0.percentUsed > $1.percentUsed }
    }

    private static func snapshot(for profile: ProviderProfile, at date: Date) -> UsageSnapshot {
        let shiftedSeconds = date.timeIntervalSince1970 + profile.phaseOffset
        let windowProgress = shiftedSeconds.truncatingRemainder(dividingBy: profile.windowDuration)
        let resetsAt = date.addingTimeInterval(profile.windowDuration - windowProgress)

        let fractionElapsed = windowProgress / profile.windowDuration
        let wobble = sin(fractionElapsed * .pi * 6) * profile.wobbleAmplitude
        let percentUsed = min(98, max(0, fractionElapsed * profile.ceiling + wobble))

        return UsageSnapshot(
            providerName: profile.name,
            windowLabel: profile.windowLabel,
            percentUsed: percentUsed,
            resetsAt: resetsAt,
            lastUpdated: date
        )
    }
}
