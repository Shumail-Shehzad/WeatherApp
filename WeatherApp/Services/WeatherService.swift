
import Foundation

// MARK: - API Errors

enum WeatherError: LocalizedError {

    case invalidURL
    case invalidResponse
    case cityNotFound

    var errorDescription: String? {

        switch self {

        case .invalidURL:
            return "Invalid API URL."

        case .invalidResponse:
            return "Unable to receive weather data."

        case .cityNotFound:
            return "City not found. Please try another city."
        }
    }
}

// MARK: - Weather Service

class WeatherService {

    // MARK: - Search City

    func searchCity(
        cityName: String
    ) async throws -> CityModel {

        var components = URLComponents(
            string: "https://geocoding-api.open-meteo.com/v1/search"
        )

        components?.queryItems = [

            URLQueryItem(
                name: "name",
                value: cityName
            ),

            URLQueryItem(
                name: "count",
                value: "1"
            ),

            URLQueryItem(
                name: "language",
                value: "en"
            ),

            URLQueryItem(
                name: "format",
                value: "json"
            )
        ]

        guard let url = components?.url else {
            throw WeatherError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {

            throw WeatherError.invalidResponse
        }

        let result = try JSONDecoder().decode(
            GeocodingResponse.self,
            from: data
        )

        guard let city = result.results?.first else {
            throw WeatherError.cityNotFound
        }

        return city
    }

    // MARK: - Fetch Weather

    func fetchWeather(
        latitude: Double,
        longitude: Double
    ) async throws -> WeatherModel {

        var components = URLComponents(
            string: "https://api.open-meteo.com/v1/forecast"
        )

        components?.queryItems = [

            URLQueryItem(
                name: "latitude",
                value: String(latitude)
            ),

            URLQueryItem(
                name: "longitude",
                value: String(longitude)
            ),

            URLQueryItem(
                name: "current",
                value: "temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,is_day"
            ),

            URLQueryItem(
                name: "temperature_unit",
                value: "celsius"
            ),

            URLQueryItem(
                name: "wind_speed_unit",
                value: "kmh"
            )
        ]

        guard let url = components?.url else {
            throw WeatherError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {

            throw WeatherError.invalidResponse
        }

        let result = try JSONDecoder().decode(
            WeatherResponse.self,
            from: data
        )

        return result.current
    }
}
