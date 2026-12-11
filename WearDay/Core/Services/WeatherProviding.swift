import Foundation

/// Source of the weather the stylist dresses for.
protocol WeatherProviding {
    func forecast(for date: Date) -> Weather
}

/// Offline fake weather: a seasonal temperature curve plus deterministic
/// day-to-day noise, so every device sees the same "forecast".
struct FakeWeatherProvider: WeatherProviding {
    func forecast(for date: Date) -> Weather {
        let calendar = Calendar.wearDay
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let year = calendar.component(.year, from: date)
        var rng = SeededGenerator(seed: UInt64(year * 1000 + dayOfYear))

        let phase: Double = 2 * Double.pi * (Double(dayOfYear) - 18) / 365
        let seasonal: Double = 11.5 - 10.5 * cos(phase)
        let noise = Double.random(in: -3.5...3.5, using: &rng)
        let temperature = Int((seasonal + noise).rounded())

        let roll = Double.random(in: 0..<1, using: &rng)
        let condition: WeatherCondition = switch roll {
        case ..<0.35: .sunny
        case ..<0.6: .partlyCloudy
        case ..<0.8: .cloudy
        default: temperature <= 1 ? .snow : .rain
        }
        return Weather(temperature: temperature, condition: condition)
    }
}
