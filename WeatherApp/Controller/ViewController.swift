
import UIKit

class ViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var cityLabel: UILabel!
    @IBOutlet weak var weatherImageView: UIImageView!
    @IBOutlet weak var temperatureLabel: UILabel!
    @IBOutlet weak var conditionLabel: UILabel!
    @IBOutlet weak var feelsLikeLabel: UILabel!
    @IBOutlet weak var humidityLabel: UILabel!
    @IBOutlet weak var windSpeedLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    // MARK: - Properties

    private let weatherService = WeatherService()
    private var isLoading = false

    // MARK: - View Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        fetchWeather(for: "Islamabad")
    }

    // MARK: - Setup UI

    private func setupUI() {

        searchBar.delegate = self

        activityIndicator.hidesWhenStopped = true
        activityIndicator.stopAnimating()

        cityLabel.text = "Search a city"
        cityLabel.numberOfLines = 0

        temperatureLabel.text = "--°C"

        conditionLabel.text = "--"
        conditionLabel.textColor = .secondaryLabel

        feelsLikeLabel.text = "Feels Like: --"
        humidityLabel.text = "Humidity: --"
        windSpeedLabel.text = "Wind Speed: --"

        weatherImageView.image = UIImage(
            systemName: "cloud.sun"
        )?.withRenderingMode(.alwaysTemplate)

        weatherImageView.tintColor = .systemYellow
    }

    // MARK: - Loading State

    private func setLoading(_ loading: Bool) {

        isLoading = loading

        searchBar.isUserInteractionEnabled = !loading

        if loading {

            activityIndicator.startAnimating()

        } else {

            activityIndicator.stopAnimating()
        }
    }

    // MARK: - Fetch Weather

    private func fetchWeather(for cityName: String) {

        guard !isLoading else {
            return
        }

        setLoading(true)

        Task {

            defer {
                setLoading(false)
            }

            do {

                let city = try await weatherService.searchCity(
                    cityName: cityName
                )

                let weather = try await weatherService.fetchWeather(
                    latitude: city.latitude,
                    longitude: city.longitude
                )

                updateUI(city: city, weather: weather)

            } catch {

                handleError(error)
            }
        }
    }

    // MARK: - Update UI

    private func updateUI(
        city: CityModel,
        weather: WeatherModel
    ) {

        if let country = city.country {

            cityLabel.text = "\(city.name), \(country)"

        } else {

            cityLabel.text = city.name
        }

        temperatureLabel.text = String(
            format: "%.0f°C",
            weather.temperature
        )

        feelsLikeLabel.text = String(
            format: "Feels Like: %.0f°C",
            weather.feelsLike
        )

        humidityLabel.text = "Humidity: \(weather.humidity)%"

        windSpeedLabel.text = String(
            format: "Wind Speed: %.1f km/h",
            weather.windSpeed
        )

        let condition = getWeatherCondition(
            code: weather.weatherCode,
            isDay: weather.isDay
        )

        conditionLabel.text = condition.title

        weatherImageView.image = UIImage(
            systemName: condition.icon
        )?.withRenderingMode(.alwaysTemplate)

        weatherImageView.tintColor = condition.color
    }

    // MARK: - Weather Conditions

    private func getWeatherCondition(
        code: Int,
        isDay: Int
    ) -> (title: String, icon: String, color: UIColor) {

        switch code {

        case 0:
            return (
                "Clear Sky",
                isDay == 1 ? "sun.max.fill" : "moon.stars.fill",
                isDay == 1 ? .systemYellow : .systemIndigo
            )

        case 1:
            return (
                "Mainly Clear",
                isDay == 1 ? "sun.max.fill" : "moon.fill",
                isDay == 1 ? .systemYellow : .systemIndigo
            )

        case 2:
            return (
                "Partly Cloudy",
                isDay == 1 ? "cloud.sun.fill" : "cloud.moon.fill",
                isDay == 1 ? .systemYellow : .systemIndigo
            )

        case 3:
            return (
                "Overcast",
                "cloud.fill",
                .systemGray
            )

        case 45, 48:
            return (
                "Fog",
                "cloud.fog.fill",
                .systemGray
            )

        case 51, 53, 55:
            return (
                "Drizzle",
                "cloud.drizzle.fill",
                .systemBlue
            )

        case 56, 57:
            return (
                "Freezing Drizzle",
                "cloud.sleet.fill",
                .systemCyan
            )

        case 61, 63, 65:
            return (
                "Rain",
                "cloud.rain.fill",
                .systemBlue
            )

        case 66, 67:
            return (
                "Freezing Rain",
                "cloud.sleet.fill",
                .systemCyan
            )

        case 71, 73, 75, 77:
            return (
                "Snow",
                "cloud.snow.fill",
                .systemCyan
            )

        case 80, 81, 82:
            return (
                "Rain Showers",
                "cloud.heavyrain.fill",
                .systemBlue
            )

        case 85, 86:
            return (
                "Snow Showers",
                "cloud.snow.fill",
                .systemCyan
            )

        case 95:
            return (
                "Thunderstorm",
                "cloud.bolt.rain.fill",
                .systemOrange
            )

        case 96, 99:
            return (
                "Thunderstorm with Hail",
                "cloud.hail.fill",
                .systemOrange
            )

        default:
            return (
                "Unknown Weather",
                "questionmark.circle",
                .systemGray
            )
        }
    }

    // MARK: - Error Handling

    private func handleError(_ error: Error) {

        if let urlError = error as? URLError {

            switch urlError.code {

            case .notConnectedToInternet,
                 .networkConnectionLost:

                showAlert(
                    title: "No Internet Connection",
                    message: "Please check your internet connection and try again."
                )

            case .timedOut:

                showAlert(
                    title: "Request Timed Out",
                    message: "The server is taking too long to respond. Please try again."
                )

            default:

                showAlert(
                    title: "Connection Error",
                    message: "Unable to connect to the weather server. Please try again."
                )
            }

        } else if let weatherError = error as? WeatherError {

            showAlert(
                title: "Weather Error",
                message: weatherError.localizedDescription
            )

        } else {

            showAlert(
                title: "Something Went Wrong",
                message: "Unable to load weather information. Please try again."
            )
        }
    }

    // MARK: - Alert

    private func showAlert(
        title: String,
        message: String
    ) {

        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "OK",
                style: .default
            )
        )

        present(alert, animated: true)
    }
}

// MARK: - UISearchBarDelegate

extension ViewController: UISearchBarDelegate {

    func searchBarSearchButtonClicked(
        _ searchBar: UISearchBar
    ) {

        let cityName = (searchBar.text ?? "")
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        searchBar.resignFirstResponder()

        guard !cityName.isEmpty else {

            showAlert(
                title: "Enter City Name",
                message: "Please enter a city name to search for weather."
            )

            return
        }

        fetchWeather(for: cityName)
    }
}
