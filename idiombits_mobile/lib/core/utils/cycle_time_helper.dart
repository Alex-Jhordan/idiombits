enum AppOperationalPhase { quietPeriod, passiveExposure, testWindow }

AppOperationalPhase getCurrentPhase(DateTime now) {
  final localNow = now.toLocal();

  if (localNow.hour < 9) {
    return AppOperationalPhase.quietPeriod;
  }
  if (localNow.hour < 18) {
    return AppOperationalPhase.passiveExposure;
  }
  return AppOperationalPhase.testWindow;
}

String getCurrentCycleDate(DateTime now) {
  final localNow = now.toLocal();
  final year = localNow.year.toString().padLeft(4, '0');
  final month = localNow.month.toString().padLeft(2, '0');
  final day = localNow.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}
