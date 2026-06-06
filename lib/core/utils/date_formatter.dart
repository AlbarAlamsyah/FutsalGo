import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatReadableDate(String date) {
    final parsedDate = DateTime.parse(date);
    return DateFormat('dd MMMM yyyy', 'id_ID').format(parsedDate);
  }
}
