import '../../core/utils/date_only.dart';
import 'attendance_day.dart';

const defaultWeekendDays = [6, 7];

class PolicyActivation {
  const PolicyActivation({required this.activeFrom, required this.weekendDays});

  final DateTime activeFrom;
  final List<int>? weekendDays;
}

class WorkCalendar {
  WorkCalendar({
    Map<DateTime, HolidayKind>? holidays,
    List<PolicyActivation>? activations,
  }) : holidays = {...?holidays},
       activations = [...?activations];

  final Map<DateTime, HolidayKind> holidays;
  final List<PolicyActivation> activations;

  List<int> weekendDaysOn(DateTime date) {
    for (final activation in activations) {
      if (!activation.activeFrom.isAfter(date)) {
        return activation.weekendDays ?? defaultWeekendDays;
      }
    }
    return defaultWeekendDays;
  }

  bool isWorkingDay(DateTime date) {
    final day = dateOnly(date);
    return switch (holidays[day]) {
      HolidayKind.national => false,
      HolidayKind.collective => true,
      null => !weekendDaysOn(day).contains(day.weekday),
    };
  }

  int workingDays(DateTime from, DateTime to) {
    var count = 0;
    for (
      var day = dateOnly(from);
      !day.isAfter(dateOnly(to));
      day = addDays(day, 1)
    ) {
      if (isWorkingDay(day)) {
        count++;
      }
    }
    return count;
  }
}
