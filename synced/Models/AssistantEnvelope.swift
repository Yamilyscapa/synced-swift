import Foundation

struct AssistantEnvelope: Codable, Hashable {
    var language: String?
    var reply: String
    var data: EnvelopeData?
    var meta: EnvelopeMeta?
}

struct EnvelopeData: Codable, Hashable {
    var evidence: Evidence?
    var summary: [String: String]?

    enum CodingKeys: String, CodingKey {
        case evidence
        case summary
    }

    init(evidence: Evidence? = nil, summary: [String: String]? = nil) {
        self.evidence = evidence
        self.summary = summary
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        evidence = try container.decodeIfPresent(Evidence.self, forKey: .evidence)
        // summary is `{}` in payload — decode tolerantly as empty dict
        summary = (try? container.decodeIfPresent([String: String].self, forKey: .summary)) ?? [:]
    }
}

struct Evidence: Codable, Hashable {
    var demandVelocity: [DemandVelocity]?
    var demandForecast: DemandForecast?

    enum CodingKeys: String, CodingKey {
        case demandVelocity = "demand_velocity"
        case demandForecast = "demand_forecast"
    }
}

struct DemandVelocity: Codable, Hashable, Identifiable {
    var id: String { "\(sku)-\(warehouseId ?? "")-\(windowDays)" }
    var sku: String
    var warehouseId: String?
    var windowDays: Int
    var avgDailySales: Double
    var seasonalityIndex: Double

    enum CodingKeys: String, CodingKey {
        case sku
        case warehouseId      = "warehouse_id"
        case windowDays       = "window_days"
        case avgDailySales    = "avg_daily_sales"
        case seasonalityIndex = "seasonality_index"
    }
}

struct DemandForecast: Codable, Hashable {
    var kind: String
    var sku: String
    var warehouseId: String?
    var horizonDays: Int
    var historyWindowDays: Int
    var velocitySource: String
    var seasonalityIndex: Double
    var avgDailyUnits: Double
    var totalUnits: Double
    var daily: [DailyForecast]

    enum CodingKeys: String, CodingKey {
        case kind
        case sku
        case warehouseId       = "warehouse_id"
        case horizonDays       = "horizon_days"
        case historyWindowDays = "history_window_days"
        case velocitySource    = "velocity_source"
        case seasonalityIndex  = "seasonality_index"
        case avgDailyUnits     = "avg_daily_units"
        case totalUnits        = "total_units"
        case daily
    }
}

struct DailyForecast: Codable, Hashable, Identifiable {
    var date: String
    var units: Double
    var id: String { date }
}

struct EnvelopeMeta: Codable, Hashable {
    var nextActions: [String]?
    var confidence: Double?
    var intent: String?

    enum CodingKeys: String, CodingKey {
        case nextActions = "next_actions"
        case confidence
        case intent
    }
}
