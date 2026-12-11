import Foundation

nonisolated enum Season: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case spring, summer, autumn, winter

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .spring: "Frühling"
        case .summer: "Sommer"
        case .autumn: "Herbst"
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
        case .casual: "Freizeit"
        case .office: "Büro"
        case .evening: "Abend"
        }
    }

    var symbol: String {
        switch self {
        case .casual: "cup.and.saucer"
        case .office: "briefcase"
        case .evening: "moon.stars"
        }
    }

    /// Used in stylist sentences: "Für den Abend …".
    var phrase: String {
        switch self {
        case .casual: "deinen freien Tag"
        case .office: "das Büro"
        case .evening: "den Abend"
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
        case .sunny: "sonnig"
        case .partlyCloudy: "leicht bewölkt"
        case .cloudy: "bewölkt"
        case .rain: "Regen"
        case .snow: "Schnee"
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
