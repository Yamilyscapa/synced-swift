import Foundation

struct MockChatService: ChatService {
    var delay: Duration = .milliseconds(400)

    func send(_ request: ChatRequest) async throws -> AssistantEnvelope {
        try await Task.sleep(for: delay)

        let forecast = DemandForecast(
            kind: "single_sku",
            sku: "SKU-0007",
            warehouseId: nil,
            horizonDays: 30,
            historyWindowDays: 60,
            velocitySource: "demand_signal",
            seasonalityIndex: 1.2,
            avgDailyUnits: 8.16,
            totalUnits: 244.8,
            daily: Self.generateDaily(start: Date(), days: 30, units: 8.16)
        )

        let velocity = DemandVelocity(
            sku: "SKU-0007",
            warehouseId: "WH-3PL-01",
            windowDays: 28,
            avgDailySales: 6.8,
            seasonalityIndex: 1.2
        )

        return AssistantEnvelope(
            language: "es",
            reply: "Echo (mock): \(request.message)",
            data: EnvelopeData(
                evidence: Evidence(
                    demandVelocity: [velocity],
                    demandForecast: forecast
                ),
                summary: [:]
            ),
            meta: EnvelopeMeta(
                nextActions: [
                    "confirm_demand_window",
                    "validate_seasonality_assumption",
                    "compare_against_history"
                ],
                confidence: 0.85,
                intent: "unknown_intent"
            )
        )
    }

    private static func generateDaily(start: Date, days: Int, units: Double) -> [DailyForecast] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        let calendar = Calendar(identifier: .gregorian)
        return (0..<days).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            return DailyForecast(date: formatter.string(from: date), units: units)
        }
    }
}
