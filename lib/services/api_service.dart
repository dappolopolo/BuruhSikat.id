import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Convert currency (IDR to other currencies)
  static Future<Map<String, dynamic>> convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.exchangerate-api.com/v4/latest/$fromCurrency'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rate = data['rates'][toCurrency];
        final convertedAmount = amount * rate;

        return {
          'success': true,
          'amount': amount,
          'fromCurrency': fromCurrency,
          'toCurrency': toCurrency,
          'rate': rate,
          'convertedAmount': convertedAmount,
        };
      } else {
        return {'success': false, 'message': 'Failed to fetch exchange rates'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get timezone information
  static Future<Map<String, dynamic>> getTimeZoneInfo(String timezone) async {
    try {
      final response = await http.get(
        Uri.parse('http://worldtimeapi.org/api/timezone/$timezone'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return {
          'success': true,
          'timezone': data['timezone'],
          'datetime': data['datetime'],
          'utcOffset': data['utc_offset'],
          'abbreviation': data['abbreviation'],
        };
      } else {
        return {'success': false, 'message': 'Failed to fetch timezone info'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Convert time to different timezone
  static Future<Map<String, dynamic>> convertTime({
    required DateTime dateTime,
    required String toTimezone,
  }) async {
    try {
      final timeInfo = await getTimeZoneInfo(toTimezone);

      if (timeInfo['success']) {
        final utcOffset = timeInfo['utcOffset'] as String;
        final offsetHours = _parseUtcOffset(utcOffset);
        final convertedTime = dateTime.toUtc().add(
          Duration(hours: offsetHours),
        );

        return {
          'success': true,
          'originalTime': dateTime,
          'convertedTime': convertedTime,
          'timezone': toTimezone,
          'utcOffset': utcOffset,
        };
      } else {
        return timeInfo;
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static int _parseUtcOffset(String offset) {
    // Parse offset like "+07:00" or "-05:00"
    final sign = offset.startsWith('-') ? -1 : 1;
    final parts = offset.substring(1).split(':');
    return sign * int.parse(parts[0]);
  }
}
