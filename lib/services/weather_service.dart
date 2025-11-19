import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // API Key dari OpenWeatherMap (gratis)
  static const String apiKey =
      '01f743c555d888b491e94e13b1313eeb'; // Ganti dengan API key Anda
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  // Daftar pasangan [Nama Kota, Nama Provinsi]
  static const List<List<String>> _indonesiaCities = [
    // --- BALI ---
    ['Denpasar', 'Bali'],
    ['Badung', 'Bali'],
    ['Gianyar', 'Bali'],
    ['Tabanan', 'Bali'],
    ['Buleleng', 'Bali'],
    ['Jembrana', 'Bali'],
    ['Karangasem', 'Bali'],
    ['Klungkung', 'Bali'],
    ['Bangli', 'Bali'],
    // --- JAWA ---
    ['Jakarta', 'DKI Jakarta'],
    ['Surabaya', 'Jawa Timur'],
    ['Bandung', 'Jawa Barat'],
    ['Semarang', 'Jawa Tengah'],
    ['Yogyakarta', 'DI Yogyakarta'],
    ['Malang', 'Jawa Timur'],
    ['Tangerang', 'Banten'],
    ['Depok', 'Jawa Barat'],
    ['Bekasi', 'Jawa Barat'],
    ['Bogor', 'Jawa Barat'],
    ['Cirebon', 'Jawa Barat'],
    ['Serang', 'Banten'],
    // --- SUMATRA ---
    ['Medan', 'Sumatra Utara'],
    ['Palembang', 'Sumatra Selatan'],
    ['Pekanbaru', 'Riau'],
    ['Bandar Lampung', 'Lampung'],
    ['Padang', 'Sumatra Barat'],
    ['Batam', 'Kep. Riau'],
    ['Bengkulu', 'Bengkulu'],
    ['Banda Aceh', 'Aceh'],
    ['Pangkalpinang', 'Kep. Bangka Belitung'],
    ['Tanjungpinang', 'Kep. Riau'],
    // --- SULAWESI ---
    ['Makassar', 'Sulawesi Selatan'],
    ['Manado', 'Sulawesi Utara'],
    ['Palu', 'Sulawesi Tengah'],
    ['Kendari', 'Sulawesi Tenggara'],
    // --- KALIMANTAN ---
    ['Balikpapan', 'Kalimantan Timur'],
    ['Samarinda', 'Kalimantan Timur'],
    ['Pontianak', 'Kalimantan Barat'],
    ['Tarakan', 'Kalimantan Utara'],
    // --- NUSA TENGGARA & MALUKU/PAPUA ---
    ['Mataram', 'Nusa Tenggara Barat'],
    ['Kupang', 'Nusa Tenggara Timur'],
    ['Lombok', 'Nusa Tenggara Barat'],
    ['Ambon', 'Maluku'],
    ['Jayapura', 'Papua'],
    ['Ternate', 'Maluku Utara'],
    ['Tidore', 'Maluku Utara'],
    ['Sorong', 'Papua Barat Daya'],
    ['Biak', 'Papua'],
    ['Merauke', 'Papua'],
    ['Timika', 'Papua Tengah'],
  ];

  // Get weather by coordinates (TIDAK BERUBAH)
  Future<Map<String, dynamic>> getWeatherByCoordinates(
    double lat,
    double lon,
  ) async {
    try {
      final url = Uri.parse(
        '$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=id',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'message': 'Gagal mengambil data cuaca'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get weather by city name (DIPERBARUI untuk menangani format "Kota, Provinsi")
  Future<Map<String, dynamic>> getWeatherByCity(String cityName) async {
    try {
      // **Penting:** OpenWeatherMap hanya menerima nama kota (tanpa provinsi).
      // Kita perlu mengambil bagian pertama dari string jika ada koma.
      final cleanCityName = cityName.split(',')[0].trim();

      final url = Uri.parse(
        '$baseUrl/weather?q=$cleanCityName&appid=$apiKey&units=metric&lang=id',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else if (response.statusCode == 404) {
        return {'success': false, 'message': 'Kota tidak ditemukan'};
      } else {
        return {'success': false, 'message': 'Gagal mengambil data cuaca'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Search cities (autocomplete) (DIPERBARUI untuk menampilkan provinsi)
  Future<List<String>> searchCities(String query) async {
    if (query.isEmpty) {
      // Jika query kosong, tampilkan 10 kota utama dengan provinsinya.
      return _indonesiaCities
          .take(10)
          .map((cityPair) => '${cityPair[0]}, ${cityPair[1]}')
          .toList();
    }

    // Filter berdasarkan Nama Kota ATAU Nama Provinsi
    return _indonesiaCities
        .where(
          (cityPair) =>
              cityPair[0].toLowerCase().contains(query.toLowerCase()) ||
              cityPair[1].toLowerCase().contains(query.toLowerCase()),
        )
        .take(10) // Batasi maksimal 10 saran
        .map((cityPair) => '${cityPair[0]}, ${cityPair[1]}')
        .toList();
  }

  // Get weather icon URL (TIDAK BERUBAH)
  String getIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@4x.png';
  }

  // Get weather description in Indonesian (TIDAK BERUBAH)
  String getWeatherDescription(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return 'Cerah';
      case 'clouds':
        return 'Berawan';
      case 'rain':
        return 'Hujan';
      case 'drizzle':
        return 'Gerimis';
      case 'thunderstorm':
        return 'Badai Petir';
      case 'snow':
        return 'Salju';
      case 'mist':
      case 'fog':
        return 'Berkabut';
      case 'haze':
        return 'Kabut Asap';
      default:
        return main;
    }
  }
}
