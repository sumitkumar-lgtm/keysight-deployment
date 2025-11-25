import 'package:intl/intl.dart';

String extractDate(final String? input) {
  try {
    final date = DateTime.parse(input.toString());
    return DateFormat('yyyy-MM-dd').format(date);
  } on Exception catch (_) {
    return '-';
  }
}
