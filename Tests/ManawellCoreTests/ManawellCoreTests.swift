import Foundation
import Testing
@testable import ManawellCore

@Test("UsageSnapshot survives a JSON round-trip unchanged")
func usageSnapshotCodableRoundTrip() throws {
    let original = UsageSnapshot(
        providerName: "Claude",
        windowLabel: "5h session",
        percentUsed: 24.3,
        resetsAt: Date(timeIntervalSince1970: 1_700_000_000),
        lastUpdated: Date(timeIntervalSince1970: 1_699_990_000)
    )
    let data = try JSONEncoder().encode(original)
    let decoded = try JSONDecoder().decode(UsageSnapshot.self, from: data)
    #expect(decoded == original)
}

@Test("formattedPercent renders one decimal place")
func formattedPercentOneDecimal() {
    let snapshot = UsageSnapshot(
        providerName: "Claude", windowLabel: "5h session",
        percentUsed: 24.34, resetsAt: .now, lastUpdated: .now
    )
    #expect(snapshot.formattedPercent == "24.3%")
}

@Test("Demo snapshots cover all providers, ranked highest usage first, in 0...98")
func demoSnapshotsRankedAndBounded() {
    let snapshots = DemoUsageProvider.snapshots(at: Date(timeIntervalSince1970: 1_700_000_000))
    #expect(snapshots.count == 3)
    #expect(snapshots == snapshots.sorted { $0.percentUsed > $1.percentUsed })
    for snapshot in snapshots {
        #expect(snapshot.percentUsed >= 0 && snapshot.percentUsed <= 98)
        #expect(snapshot.resetsAt > snapshot.lastUpdated)
    }
}
