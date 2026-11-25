import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/money.dart';

/// Localised labels and icons for the money enums.
extension ExpenseCategoryLabel on ExpenseCategory {
  String label(AppLocalizations l10n) => switch (this) {
    ExpenseCategory.food => l10n.moneyCatFood,
    ExpenseCategory.transport => l10n.moneyCatTransport,
    ExpenseCategory.education => l10n.moneyCatEducation,
    ExpenseCategory.entertainment => l10n.moneyCatEntertainment,
    ExpenseCategory.bills => l10n.moneyCatBills,
    ExpenseCategory.clothes => l10n.moneyCatClothes,
    ExpenseCategory.health => l10n.moneyCatHealth,
    ExpenseCategory.other => l10n.moneyCatOther,
  };

  IconData get icon => switch (this) {
    ExpenseCategory.food => Icons.restaurant_rounded,
    ExpenseCategory.transport => Icons.directions_bus_rounded,
    ExpenseCategory.education => Icons.school_rounded,
    ExpenseCategory.entertainment => Icons.sports_esports_rounded,
    ExpenseCategory.bills => Icons.receipt_long_rounded,
    ExpenseCategory.clothes => Icons.checkroom_rounded,
    ExpenseCategory.health => Icons.medical_services_rounded,
    ExpenseCategory.other => Icons.more_horiz_rounded,
  };
}

extension DebtDirectionLabel on DebtDirection {
  String label(AppLocalizations l10n) => switch (this) {
    DebtDirection.owedToMe => l10n.moneyOwedToMe,
    DebtDirection.iOwe => l10n.moneyIOwe,
  };
}
