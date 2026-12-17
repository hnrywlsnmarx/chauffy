const appUtcOffset = Duration(hours: 7);

DateTime dateOnly(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

DateTime appToday([DateTime? now]) =>
    dateOnly((now ?? DateTime.now()).toUtc().add(appUtcOffset));

DateTime parseDateOnly(String value) {
  final parts = value.split('-').map(int.parse).toList();
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

String formatIsoDate(DateTime value) {
  final y = value.year.toString().padLeft(4, '0');
  final m = value.month.toString().padLeft(2, '0');
  final d = value.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime addDays(DateTime value, int days) =>
    DateTime.utc(value.year, value.month, value.day + days);

int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

DateTime monthStart(DateTime value) => DateTime.utc(value.year, value.month);

DateTime monthEnd(DateTime value) =>
    DateTime.utc(value.year, value.month + 1, 0);

DateTime addMonths(DateTime value, int months) =>
    DateTime.utc(value.year, value.month + months);
