import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  // Menggunakan exchangerate-api.com yang lebih reliable dan support semua base currency
  static const String apiKey = 'e5af38f660e7f99f6d184e9b6a4a4ac1';
  static const String baseUrl = 'https://open.er-api.com/v6/latest';

  // Fallback ke API lain jika yang pertama gagal
  static const String fallbackUrl =
      'https://api.exchangerate-api.com/v4/latest';

  // Get exchange rates dari IDR
  static Future<Map<String, dynamic>> getExchangeRates() async {
    try {
      // Try primary API first
      final response = await http.get(Uri.parse('$baseUrl/IDR'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'rates': data['rates']};
      } else {
        // Try fallback API
        return await _getFallbackRates();
      }
    } catch (e) {
      // Try fallback API
      return await _getFallbackRates();
    }
  }

  static Future<Map<String, dynamic>> _getFallbackRates() async {
    try {
      final response = await http.get(Uri.parse('$fallbackUrl/IDR'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'rates': data['rates']};
      } else {
        throw Exception('Failed to load exchange rates');
      }
    } catch (e) {
      throw Exception('Error fetching exchange rates: $e');
    }
  }

  // Convert IDR to other currency
  static Future<double> convertCurrency(
    double amount,
    String fromCurrency,
    String toCurrency,
  ) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$fromCurrency'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rate = data['rates'][toCurrency];
        return amount * (rate is int ? rate.toDouble() : rate as double);
      } else {
        throw Exception('Failed to convert currency');
      }
    } catch (e) {
      throw Exception('Error converting currency: $e');
    }
  }

  // Get popular currencies
  static List<Map<String, String>> getPopularCurrencies() {
    return [
      {'code': 'IDR', 'name': 'Indonesian Rupiah', 'symbol': 'Rp'},
      {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
      {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
      {'code': 'GBP', 'name': 'British Pound', 'symbol': '£'},
      {'code': 'JPY', 'name': 'Japanese Yen', 'symbol': '¥'},
      {'code': 'SGD', 'name': 'Singapore Dollar', 'symbol': 'S\$'},
      {'code': 'MYR', 'name': 'Malaysian Ringgit', 'symbol': 'RM'},
      {'code': 'AUD', 'name': 'Australian Dollar', 'symbol': 'A\$'},
      {'code': 'CNY', 'name': 'Chinese Yuan', 'symbol': '¥'},
      {'code': 'KRW', 'name': 'South Korean Won', 'symbol': '₩'},
    ];
  }
}
