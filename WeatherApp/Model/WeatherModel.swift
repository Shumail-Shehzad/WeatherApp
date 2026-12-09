
import Foundation

// MARK: - Weather Response

struct WeatherResponse: Codable {

    let current: WeatherModel
}

// MARK: - Weather Model

struct WeatherModel: Codable {

    let temperature: Double
    let humidity: Int
    let feelsLike: Double
    let weatherCode: Int
    let windSpeed: Double
    let isDay: Int

    enum CodingKeys: String, CodingKey {

        case temperature = "temperature_2m"
        case humidity = "relative_humidity_2m"
        case feelsLike = "apparent_temperature"
        case weatherCode = "weather_code"
        case windSpeed = "wind_speed_10m"
        case isDay = "is_day"
    }
}
