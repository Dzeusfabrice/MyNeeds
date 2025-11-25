import 'package:intl/intl.dart';

String formatDateToMonthYear(DateTime date) {
  // S'assure que le format français est utilisé
  return DateFormat('MMMM yyyy', 'fr_FR').format(date);
}