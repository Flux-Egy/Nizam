import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/providers.dart';
import 'package:nizam/features/money/domain/money.dart';
import 'package:nizam/features/money/presentation/money_providers.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/features/settings/presentation/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults keep today\'s behaviour', () {
    const s = AppSettings();
    expect(s.moneyEnabled, isTrue);
    expect(s.budgetMode, BudgetMode.monthly);
    expect(s.categoryBudgets, isEmpty);
    expect(s.moneyShowBudget && s.moneyShowChart && s.moneyShowGoals, isTrue);
    expect(s.moneyShowDebts && s.moneyShowRecent, isTrue);
    expect(s.hiddenModules, isEmpty);
    // An old backup without any of the new keys parses to the defaults.
    final old = AppSettings.fromJson(const {'languageCode': 'en'});
    expect(old.budgetMode, BudgetMode.monthly);
    expect(old.moneyEnabled, isTrue);
  });

  test('finance settings survive a JSON round trip', () {
    const s = AppSettings(
      moneyEnabled: false,
      budgetMode: BudgetMode.weekly,
      weeklyBudgetCents: 50000,
      weekStartDay: DateTime.monday,
      categoryBudgets: {'food': 120000},
      moneyShowChart: false,
      hiddenModules: {'gym'},
    );
    final back = AppSettings.fromJson(s.toJson());
    expect(back.moneyEnabled, isFalse);
    expect(back.budgetMode, BudgetMode.weekly);
    expect(back.weeklyBudgetCents, 50000);
    expect(back.weekStartDay, DateTime.monday);
    expect(back.categoryBudgets, {'food': 120000});
    expect(back.moneyShowChart, isFalse);
    expect(back.hiddenModules, {'gym'});
  });

  test('bad values fall back to defaults', () {
    final s = AppSettings.fromJson(const {
      'budgetMode': 'nonsense',
      'weekStartDay': 12,
      'categoryBudgets': {'food': -5, 'bills': 'x', 'health': 900},
    });
    expect(s.budgetMode, BudgetMode.monthly);
    expect(s.weekStartDay, DateTime.saturday);
    expect(s.categoryBudgets, {'health': 900});
  });

  test('weekStart finds the start of the week', () {
    // 14 Jan 2026 is a Wednesday.
    final day = DateTime(2026, 1, 14, 15);
    expect(weekStart(day, DateTime.saturday), DateTime(2026, 1, 10));
    expect(weekStart(day, DateTime.monday), DateTime(2026, 1, 12));
    expect(weekStart(day, DateTime.wednesday), DateTime(2026, 1, 14));
  });

  test('controller sets and clears category limits and modules', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    final c = container.read(settingsProvider.notifier);
    await c.setCategoryBudget('food', 5000);
    expect(container.read(settingsProvider).categoryBudgets, {'food': 5000});
    await c.setCategoryBudget('food', null);
    expect(container.read(settingsProvider).categoryBudgets, isEmpty);
    await c.setModuleVisible('gym', false);
    expect(container.read(settingsProvider).hiddenModules, {'gym'});
    await c.setModuleVisible('gym', true);
    expect(container.read(settingsProvider).hiddenModules, isEmpty);
  });

  test('budget mode none or weekly picks the right period budget', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    final c = container.read(settingsProvider.notifier);
    await c.change((s) => s.copyWith(budgetMode: BudgetMode.none));
    expect(container.read(periodBudgetCentsProvider), isNull);
    await c.change(
      (s) => s.copyWith(budgetMode: BudgetMode.weekly, weeklyBudgetCents: 7000),
    );
    expect(container.read(periodBudgetCentsProvider), 7000);
  });
}
