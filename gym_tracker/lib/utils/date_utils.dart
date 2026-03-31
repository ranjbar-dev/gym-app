import 'package:intl/intl.dart';

class AppDateUtils {
  static final _dateFormat = DateFormat('yyyy-MM-dd');
  static final _displayFormat = DateFormat('EEEE, MMMM d, yyyy');

  static String formatForDb(DateTime date) => _dateFormat.format(date);
  static String formatForDisplay(DateTime date) => _displayFormat.format(date);
  static DateTime? parse(String dateStr) => DateTime.tryParse(dateStr);
  static String todayStr() => _dateFormat.format(DateTime.now());
}
