import Foundation

nonisolated enum Season: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case spring, summer, autumn, winter

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .spring: "Spring"
        case .summer: "Summer"
        case .autumn: "Autumn"
        case .winter: "Winter"
        }
    }

    var symbol: String {
        switch self {
        case .spring: "leaf"
        case .summer: "sun.max"
        case .autumn: "wind"
        case .winter: "snowflake"
        }
    }

    /// Seasons whose clothes suit a given temperature.
    static func suitable(forTemperature temperature: Int) -> Set<Season> {
        switch temperature {
        case 22...: [.summer, .spring]
        case 15..<22: [.spring, .autumn, .summer]
        case 8..<15: [.spring, .autumn]
        default: [.winter, .autumn]
        }
    }
}

nonisolated enum Occasion: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case casual, office, evening

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .casual: "Casual"
        case .office: "Office"
        case .evening: "Evening"
        }
    }

    var symbol: String {
        switch self {
        case .casual: "cup.and.saucer"
        case .office: "briefcase"
        case .evening: "moon.stars"
        }
    }

    /// Used in stylist sentences: "For the evening …".
    var phrase: String {
        switch self {
        case .casual: "your day off"
        case .office: "the office"
        case .evening: "the evening"
        }
    }
}

nonisolated enum WeatherCondition: String, Codable, Hashable, Sendable {
    case sunny, partlyCloudy, cloudy, rain, snow

    var symbol: String {
        switch self {
        case .sunny: "sun.max.fill"
        case .partlyCloudy: "cloud.sun.fill"
        case .cloudy: "cloud.fill"
        case .rain: "cloud.rain.fill"
        case .snow: "cloud.snow.fill"
        }
    }

    var displayName: String {
        switch self {
        case .sunny: "sunny"
        case .partlyCloudy: "partly cloudy"
        case .cloudy: "cloudy"
        case .rain: "rainy"
        case .snow: "snowy"
        }
    }
}

nonisolated struct Weather: Hashable, Sendable {
    var temperature: Int
    var condition: WeatherCondition
}

/// Everything the stylist needs to know about the day it styles for.
nonisolated struct StylingContext: Hashable, Sendable {
    var date: Date
    var weather: Weather
    var occasion: Occasion
}
