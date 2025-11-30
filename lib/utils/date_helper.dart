import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class DateHelper {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (!_initialized) {
      await initializeDateFormatting('id_ID', null);
      _initialized = true;
    }
  }

  static String formatDate(
    DateTime date, {
    String pattern = 'EEEE, dd MMM yyyy',
  }) {
    final DateFormat formatter = DateFormat(pattern, 'id_ID');
    return formatter.format(date);
  }

  static String formatTime(DateTime date, {String pattern = 'HH:mm'}) {
    final DateFormat formatter = DateFormat(pattern, 'id_ID');
    return formatter.format(date);
  }

  static String formatDateTime(
    DateTime date, {
    String pattern = 'EEEE, dd MMM yyyy - HH:mm',
  }) {
    final DateFormat formatter = DateFormat(pattern, 'id_ID');
    return formatter.format(date);
  }

  static String formatWithTimezone(DateTime date, String timezone) {
    final DateFormat formatter = DateFormat(
      'EEEE, dd MMM yyyy - HH:mm',
      'id_ID',
    );
    return '${formatter.format(date)} $timezone';
  }
}
