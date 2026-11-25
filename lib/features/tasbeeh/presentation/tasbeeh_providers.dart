import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

/// The tasbeeh (free dhikr counter) state. Small and device-specific, so it
/// lives in SharedPreferences rather than in the database.
class TasbeehState {
  const TasbeehState({this.count = 0, this.target = 33, this.total = 0});

  /// Repetitions counted towards the current round.
  final int count;

  /// Round size: 33, 100, 1000 or 0 for an open-ended round.
  final int target;

  /// Lifetime taps, across rounds and app restarts.
  final int total;

  /// True when the current round reached its target.
  bool get roundDone => target > 0 && count >= target;

  /// Progress of the current round, 0..1 (0 for open-ended rounds).
  double get progress => target > 0 ? (count / target).clamp(0.0, 1.0) : 0;

  TasbeehState copyWith({int? count, int? target, int? total}) =>
      TasbeehState(
        count: count ?? this.count,
        target: target ?? this.target,
        total: total ?? this.total,
      );
}

final tasbeehProvider = NotifierProvider<TasbeehController, TasbeehState>(
  TasbeehController.new,
);

class TasbeehController extends Notifier<TasbeehState> {
  static const String _countKey = 'tasbeeh_count';
  static const String _targetKey = 'tasbeeh_target';
  static const String _totalKey = 'tasbeeh_total';

  @override
  TasbeehState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return TasbeehState(
      count: prefs.getInt(_countKey) ?? 0,
      target: prefs.getInt(_targetKey) ?? 33,
      total: prefs.getInt(_totalKey) ?? 0,
    );
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_countKey, state.count);
    await prefs.setInt(_targetKey, state.target);
    await prefs.setInt(_totalKey, state.total);
  }

  /// Counts one repetition. Returns true when this tap finished the round.
  Future<bool> tap() async {
    final finished = state.target > 0 && state.count + 1 >= state.target;
    state = state.copyWith(count: state.count + 1, total: state.total + 1);
    await _save();
    return finished;
  }

  /// Starts a new round (keeps the lifetime total).
  Future<void> reset() async {
    state = state.copyWith(count: 0);
    await _save();
  }

  Future<void> setTarget(int target) async {
    state = state.copyWith(target: target);
    await _save();
  }
}
