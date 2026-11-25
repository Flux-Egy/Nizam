import '../../../core/time/hijri.dart';
import '../../../l10n/l10n.dart';

/// Localised names of the hijri months and the fixed occasions.
extension HijriMonthLabel on int {
  /// Month name; only valid for values 1-12.
  String hijriMonthName(AppLocalizations l10n) => switch (this) {
    1 => l10n.hijriMonthMuharram,
    2 => l10n.hijriMonthSafar,
    3 => l10n.hijriMonthRabiAwwal,
    4 => l10n.hijriMonthRabiThani,
    5 => l10n.hijriMonthJumadaAwwal,
    6 => l10n.hijriMonthJumadaThani,
    7 => l10n.hijriMonthRajab,
    8 => l10n.hijriMonthShaban,
    9 => l10n.hijriMonthRamadan,
    10 => l10n.hijriMonthShawwal,
    11 => l10n.hijriMonthDhulQidah,
    _ => l10n.hijriMonthDhulHijjah,
  };
}

extension IslamicOccasionLabel on IslamicOccasion {
  String label(AppLocalizations l10n) => switch (key) {
    'newYear' => l10n.hijriOccasionNewYear,
    'ashura' => l10n.hijriOccasionAshura,
    'mawlid' => l10n.hijriOccasionMawlid,
    'israMiraj' => l10n.hijriOccasionIsraMiraj,
    'midShaban' => l10n.hijriOccasionMidShaban,
    'ramadan' => l10n.hijriOccasionRamadan,
    'laylatAlQadr' => l10n.hijriOccasionLaylatAlQadr,
    'eidFitr' => l10n.hijriOccasionEidFitr,
    'arafah' => l10n.hijriOccasionArafah,
    _ => l10n.hijriOccasionEidAdha,
  };
}
