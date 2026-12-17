import '../../core/utils/date_only.dart';
import '../../data/models/leave.dart';

const maxLeaveDays = 60;
const maxLeaveAheadDays = 365;
const maxLeaveReasonLength = 500;

typedef DateBounds = ({DateTime first, DateTime last});

DateBounds leaveStartBounds(LeaveType type, DateTime today) =>
    (first: type.earliestStart(today), last: addDays(today, maxLeaveAheadDays));

DateBounds leaveEndBounds(DateTime start) =>
    (first: start, last: addDays(start, maxLeaveDays - 1));

bool withinBounds(DateTime date, DateBounds bounds) =>
    !date.isBefore(bounds.first) && !date.isAfter(bounds.last);
