import 'package:intl/date_symbol_data_local.dart' as symbols;
import 'package:intl/intl.dart';

/// Loads the day and month names used to format dates in Arabic and English.
Future<void> initializeDateFormatting() => symbols.initializeDateFormatting();

/// Makes Arabic dates and times use Western digits (12:30 rather than
/// ١٢:٣٠).
///
/// Every other number in the app (counters, percentages, streaks) is written
/// with Western digits, as is usual in Egyptian apps, so dates must match or
/// a single line could mix both styles.
void configureDateFormatting() {
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
}
