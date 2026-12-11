import Foundation

struct GetForecastUseCase {
    let weather: any WeatherProviding

    func callAsFunction(for date: Date) -> Weather { weather.forecast(for: date) }
}
