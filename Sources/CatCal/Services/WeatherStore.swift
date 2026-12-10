import Foundation

struct IranCity: Identifiable, Hashable {
    let id: String
    let nameFa: String
    let nameEn: String
    let lat: Double
    let lng: Double

    func localizedName(lang: AppLanguage) -> String {
        lang == .fa ? nameFa : nameEn
    }

    static let defaults: [IranCity] = [
        IranCity(id: "tabriz",  nameFa: "تبریز",   nameEn: "Tabriz",  lat: 38.0800, lng: 46.2919),
        IranCity(id: "tehran",  nameFa: "تهران",   nameEn: "Tehran",  lat: 35.6892, lng: 51.3890),
        IranCity(id: "mashhad", nameFa: "مشهد",    nameEn: "Mashhad", lat: 36.2605, lng: 59.6168),
        IranCity(id: "isfahan", nameFa: "اصفهان",  nameEn: "Isfahan", lat: 32.6546, lng: 51.6680),
        IranCity(id: "shiraz",  nameFa: "شیراز",   nameEn: "Shiraz",  lat: 29.5918, lng: 52.5837),
        IranCity(id: "rasht",   nameFa: "رشت",     nameEn: "Rasht",   lat: 37.2808, lng: 49.5832),
        IranCity(id: "kish",    nameFa: "کیش",     nameEn: "Kish",    lat: 26.5578, lng: 53.9801)
    ]
}

struct DailyWeatherItem: Identifiable {
    let id: String
    let dateStr: String
    let maxTemp: Double
    let minTemp: Double
    let weatherCode: Int
}

private struct OpenMeteoResponse: Decodable {
    let current: OpenMeteoCurrent?
    let daily: OpenMeteoDaily?
}

private struct OpenMeteoCurrent: Decodable {
    let temperature_2m: Double
    let relative_humidity_2m: Int
    let apparent_temperature: Double
    let weather_code: Int
    let wind_speed_10m: Double
}

private struct OpenMeteoDaily: Decodable {
    let time: [String]
    let weather_code: [Int]
    let temperature_2m_max: [Double]
    let temperature_2m_min: [Double]
}

@MainActor
final class WeatherStore: ObservableObject {
    @Published var selectedCity: IranCity = IranCity.defaults[0] // Tabriz default
    @Published var currentTemp: Double = 9
    @Published var feelsLike: Double = 7
    @Published var humidity: Int = 54
    @Published var windSpeed: Double = 11
    @Published var weatherCode: Int = 2
    @Published var forecast: [DailyWeatherItem] = []
    @Published var isLoading: Bool = false
    @Published var isLive: Bool = false

    func fetchWeather(for city: IranCity? = nil) async {
        let target = city ?? selectedCity
        selectedCity = target
        isLoading = true
        defer { isLoading = false }

        let urlStr = "https://api.open-meteo.com/v1/forecast?latitude=\(target.lat)&longitude=\(target.lng)&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=Asia%2FTehran&forecast_days=5"
        guard let url = URL(string: urlStr) else { return }

        var req = URLRequest(url: url)
        req.timeoutInterval = 10

        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            let decoded = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
            if let cur = decoded.current {
                currentTemp = cur.temperature_2m
                feelsLike = cur.apparent_temperature
                humidity = cur.relative_humidity_2m
                windSpeed = cur.wind_speed_10m
                weatherCode = cur.weather_code
            }
            if let daily = decoded.daily {
                var items: [DailyWeatherItem] = []
                let count = min(daily.time.count, daily.weather_code.count, daily.temperature_2m_max.count, daily.temperature_2m_min.count)
                for i in 0..<count {
                    items.append(
                        DailyWeatherItem(
                            id: daily.time[i],
                            dateStr: daily.time[i],
                            maxTemp: daily.temperature_2m_max[i],
                            minTemp: daily.temperature_2m_min[i],
                            weatherCode: daily.weather_code[i]
                        )
                    )
                }
                forecast = items
            }
            isLive = true
        } catch {
            // Keep graceful fallback values
        }
    }

    static func symbol(for code: Int) -> String {
        switch code {
        case 0: return "sun.max.fill"
        case 1, 2: return "cloud.sun.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51...67: return "cloud.rain.fill"
        case 71...77: return "snowflake"
        case 80...82: return "cloud.heavyrain.fill"
        case 95...99: return "cloud.bolt.rain.fill"
        default: return "cloud.sun.fill"
        }
    }

    static func conditionLabel(for code: Int, lang: AppLanguage) -> String {
        switch code {
        case 0:       return lang == .fa ? "آفتابی و صاف" : "Clear Sky"
        case 1, 2:    return lang == .fa ? "کمی ابری" : "Partly Cloudy"
        case 3:       return lang == .fa ? "ابری" : "Overcast"
        case 45, 48:  return lang == .fa ? "مه‌آلود" : "Foggy"
        case 51...67: return lang == .fa ? "بارانی" : "Rainy"
        case 71...77: return lang == .fa ? "برفی ❄️" : "Snowy ❄️"
        case 80...82: return lang == .fa ? "رگبار باران" : "Rain Showers"
        case 95...99: return lang == .fa ? "رعد و برق" : "Thunderstorm"
        default:      return lang == .fa ? "ملایم" : "Mild"
        }
    }
}
