import SwiftUI
import Charts

struct EvidenceCardView: View {
    let envelope: AssistantEnvelope

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let forecast = envelope.data?.evidence?.demandForecast {
                forecastSection(forecast)
            }

            if let velocities = envelope.data?.evidence?.demandVelocity, !velocities.isEmpty {
                velocitySection(velocities)
            }

            if let actions = envelope.meta?.nextActions, !actions.isEmpty {
                nextActionsSection(actions)
            }

            if let confidence = envelope.meta?.confidence {
                confidenceSection(confidence)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.tertiarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color(.separator), lineWidth: 0.5)
        )
    }

    // MARK: Forecast

    @ViewBuilder
    private func forecastSection(_ f: DemandForecast) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(Color.accentColor)
                Text("Forecast — \(f.sku)")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(f.horizonDays)d")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }

            chart(for: f)

            HStack(spacing: 16) {
                stat(label: "Avg/day", value: String(format: "%.2f", f.avgDailyUnits))
                stat(label: "Total", value: String(format: "%.0f", f.totalUnits))
                stat(label: "Seasonality", value: String(format: "%.2f", f.seasonalityIndex))
            }
        }
    }

    private func chart(for f: DemandForecast) -> some View {
        let parsed: [(Date, Double)] = f.daily.compactMap { day in
            guard let date = Self.dateParser.date(from: day.date) else { return nil }
            return (date, day.units)
        }

        return Chart {
            ForEach(parsed, id: \.0) { (date, units) in
                LineMark(
                    x: .value("Date", date),
                    y: .value("Units", units)
                )
                .foregroundStyle(Color.accentColor)
                .interpolationMethod(.monotone)

                AreaMark(
                    x: .value("Date", date),
                    y: .value("Units", units)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.accentColor.opacity(0.25), Color.accentColor.opacity(0.0)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .interpolationMethod(.monotone)
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { value in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
        .frame(height: 120)
    }

    private static let dateParser: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        return f
    }()

    // MARK: Velocity

    @ViewBuilder
    private func velocitySection(_ items: [DemandVelocity]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "speedometer")
                    .foregroundStyle(Color.secondary)
                Text("Demand velocity").font(.subheadline.weight(.semibold))
            }
            ForEach(items) { v in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(v.sku).font(.caption.weight(.medium))
                        if let wh = v.warehouseId {
                            Text(wh).font(.caption2).foregroundStyle(Color.secondary)
                        }
                    }
                    Spacer()
                    Text("\(String(format: "%.1f", v.avgDailySales)) /day")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(Color.secondary)
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: Next actions

    @ViewBuilder
    private func nextActionsSection(_ actions: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "checklist")
                    .foregroundStyle(Color.secondary)
                Text("Next actions").font(.subheadline.weight(.semibold))
            }
            FlowLayout(spacing: 6) {
                ForEach(actions, id: \.self) { action in
                    Text(action.replacingOccurrences(of: "_", with: " "))
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Color.accentColor.opacity(0.12)))
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }

    // MARK: Confidence

    @ViewBuilder
    private func confidenceSection(_ value: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Confidence").font(.caption).foregroundStyle(Color.secondary)
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.primary)
            }
            ProgressView(value: max(0, min(1, value)))
                .tint(Color.accentColor)
        }
    }

    // MARK: Helpers

    private func stat(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption2).foregroundStyle(Color.secondary)
            Text(value).font(.subheadline.weight(.semibold).monospacedDigit())
        }
    }
}

// Simple flow layout for chips
private struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : x, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            sv.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
