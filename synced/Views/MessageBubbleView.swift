import SwiftUI

struct MessageBubbleView: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if message.role == .assistant {
                Image("Mascot")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .clipShape(Circle())
                    .accessibilityHidden(true)
            } else {
                Spacer(minLength: 48)
            }

            Text(message.text)
                .font(.body)
                .foregroundStyle(message.role == .user ? Color.white : Color.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(bubbleBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            if message.role == .user { } else { Spacer(minLength: 0) }
        }
        .frame(maxWidth: .infinity, alignment: message.role == .user ? .trailing : .leading)
    }

    @ViewBuilder
    private var bubbleBackground: some View {
        if message.role == .user {
            Color.accentColor
        } else {
            Color(.secondarySystemBackground)
        }
    }
}

#Preview("Plain") {
    VStack(spacing: 12) {
        MessageBubbleView(message: ChatMessage(role: .user, text: "Demand forecast SKU-0007 30 días"))
        MessageBubbleView(message: ChatMessage(role: .assistant, text: "Twelve SKUs are below threshold."))
    }
    .padding()
}

#Preview("With Evidence") {
    let forecast = DemandForecast(
        kind: "single_sku", sku: "SKU-0007", warehouseId: nil,
        horizonDays: 30, historyWindowDays: 60, velocitySource: "demand_signal",
        seasonalityIndex: 1.2, avgDailyUnits: 8.16, totalUnits: 244.8,
        daily: (0..<30).map {
            DailyForecast(date: "2026-05-\(String(format: "%02d", $0 + 1))", units: 8.16 + Double($0 % 5))
        }
    )
    let envelope = AssistantEnvelope(
        language: "es",
        reply: "Demanda total proyectada SKU-0007: 245 unidades en 30 días.",
        data: EnvelopeData(
            evidence: Evidence(
                demandVelocity: [DemandVelocity(sku: "SKU-0007", warehouseId: "WH-3PL-01", windowDays: 28, avgDailySales: 6.8, seasonalityIndex: 1.2)],
                demandForecast: forecast
            ),
            summary: [:]
        ),
        meta: EnvelopeMeta(
            nextActions: ["confirm_demand_window", "validate_seasonality_assumption", "compare_against_history"],
            confidence: 0.85,
            intent: "unknown_intent"
        )
    )
    return ScrollView {
        MessageBubbleView(message: ChatMessage(role: .assistant, text: envelope.reply, envelope: envelope))
            .padding()
    }
}
