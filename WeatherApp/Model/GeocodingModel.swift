
import Foundation

// MARK: - Geocoding Response

struct GeocodingResponse: Codable {

    let results: [CityModel]?
}

// MARK: - City Model

struct CityModel: Codable {

    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
}
