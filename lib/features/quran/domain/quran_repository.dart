import 'quran_reading.dart';

/// Storage contract for the Quran reading log.
abstract interface class QuranRepository {
  /// Every reading, oldest first.
  Stream<List<QuranReading>> watchReadings();

  Future<void> add(QuranReading reading);

  Future<void> delete(String id);
}
