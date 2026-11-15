import 'dhikr.dart';

/// Which adhkar collections were finished on which day:
/// `yyyy-MM-dd` → categories.
typedef AdhkarDone = Map<String, Set<AdhkarCategory>>;

/// Storage contract for the adhkar log.
abstract interface class AdhkarRepository {
  /// Finished collections on or after [since].
  Stream<AdhkarDone> watchDone({required DateTime since});

  /// Marks [category] as finished (or not) on [day].
  Future<void> setDone(DateTime day, AdhkarCategory category, bool done);
}
