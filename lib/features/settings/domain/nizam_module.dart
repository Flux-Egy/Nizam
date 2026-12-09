/// Modules the user can switch off on the Sections settings page. They are
/// hidden from the Home shortcuts; their data is never deleted. Money has
/// its own master switch (`AppSettings.moneyEnabled`).
enum NizamModule {
  planner,
  study,
  gym,
  stats,
  achievements,
  report,
  diary,
  life,
  recovery,
}
