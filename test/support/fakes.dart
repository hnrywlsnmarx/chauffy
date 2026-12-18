import 'dart:async';

import 'package:chauffy/data/attachment_picker.dart';
import 'package:chauffy/data/location_service.dart';
import 'package:chauffy/data/models/attendance.dart';
import 'package:chauffy/data/models/attendance_day.dart';
import 'package:chauffy/data/models/leave.dart';
import 'package:chauffy/data/models/leave_attachment.dart';
import 'package:chauffy/data/models/location_fix.dart';
import 'package:chauffy/data/models/pickup_arrival.dart';
import 'package:chauffy/data/models/pickup_request.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:chauffy/data/models/rest_status.dart';
import 'package:chauffy/data/models/shift.dart';
import 'package:chauffy/data/models/work_calendar.dart';
import 'package:chauffy/data/repositories/attendance_repository.dart';
import 'package:chauffy/data/repositories/auth_repository.dart';
import 'package:chauffy/data/repositories/calendar_repository.dart';
import 'package:chauffy/data/repositories/leave_repository.dart';
import 'package:chauffy/data/repositories/pickup_repository.dart';
import 'package:chauffy/data/repositories/profile_repository.dart';
import 'package:chauffy/data/repositories/settings_repository.dart';
import 'package:chauffy/data/repositories/shift_repository.dart';

class FakeAuthRepository implements AuthRepository {
  int signOutCalls = 0;

  @override
  String? get currentUserId => null;

  @override
  Stream<String?> userIdChanges() => Stream.value(null);

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async => signOutCalls++;
}

class FakeProfileRepository implements ProfileRepository {
  final languages = <String>[];

  @override
  Future<Profile?> fetchById(String userId) async => null;

  @override
  Future<void> setLanguage(String languageCode) async =>
      languages.add(languageCode);
}

class FakeLocationService implements LocationService {
  FakeLocationService([this.fix = const LocationFix.ok(lat: -6.2, lng: 106.8)]);

  LocationFix fix;

  @override
  Future<LocationFix> currentFix() async => fix;
}

typedef ShiftCall = ({String shiftId, DateTime deviceAt, LocationFix location});

typedef ArrivalCall = ({
  String arrivalId,
  DateTime deviceAt,
  LocationFix location,
});

class FakeShiftRepository implements ShiftRepository {
  FakeShiftRepository({this.openShift, this.openArrival});

  Shift? openShift;
  PickupArrival? openArrival;
  Object? nextError;
  final starts = <ShiftCall>[];
  final ends = <ShiftCall>[];
  final arrivals = <ArrivalCall>[];
  final cancelledArrivals = <String>[];

  @override
  Future<Shift?> fetchOpenShift(String driverId) async => openShift;

  @override
  Future<PickupArrival?> fetchOpenArrival(String driverId) async => openArrival;

  @override
  Future<PickupArrival> arrive({
    required String arrivalId,
    required DateTime deviceAt,
    required LocationFix location,
  }) async {
    arrivals.add((
      arrivalId: arrivalId,
      deviceAt: deviceAt,
      location: location,
    ));
    _throwIfNeeded();
    final arrival = PickupArrival(
      id: arrivalId,
      driverId: 'driver',
      arrivedAt: DateTime.utc(2026, 12, 15, 1, 55),
    );
    openArrival = arrival;
    return arrival;
  }

  @override
  Future<PickupArrival> cancelArrival(String arrivalId) async {
    cancelledArrivals.add(arrivalId);
    _throwIfNeeded();
    final arrival = openArrival!;
    openArrival = null;
    return PickupArrival(
      id: arrival.id,
      driverId: arrival.driverId,
      arrivedAt: arrival.arrivedAt,
      cancelledAt: DateTime.utc(2026, 12, 15, 2),
    );
  }

  @override
  Future<Shift> startShift({
    required String shiftId,
    required DateTime deviceAt,
    required LocationFix location,
  }) async {
    starts.add((shiftId: shiftId, deviceAt: deviceAt, location: location));
    _throwIfNeeded();
    final shift = Shift(
      id: shiftId,
      driverId: 'driver',
      startAt: DateTime.utc(2026, 12, 15, 2, 5),
    );
    openShift = shift;
    openArrival = null;
    return shift;
  }

  @override
  Future<Shift> endShift({
    required String shiftId,
    required DateTime deviceAt,
    required LocationFix location,
  }) async {
    ends.add((shiftId: shiftId, deviceAt: deviceAt, location: location));
    _throwIfNeeded();
    final shift = Shift(
      id: shiftId,
      driverId: 'driver',
      startAt: openShift!.startAt,
      endAt: DateTime.utc(2026, 12, 15, 4, 40),
    );
    openShift = null;
    return shift;
  }

  void _throwIfNeeded() {
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
  }
}

class FakePickupRepository implements PickupRepository {
  FakePickupRepository([List<PickupRequest>? initial])
    : requests = [...?initial];

  final List<PickupRequest> requests;
  final requestCalls = <({String requestId, String? note})>[];
  final cancelCalls = <String>[];
  Object? nextError;
  String requesterId = 'director';

  @override
  Stream<List<PickupRequest>> watchRecent() => Stream.value([...requests]);

  @override
  Future<PickupRequest> request({
    required String requestId,
    String? note,
  }) async {
    requestCalls.add((requestId: requestId, note: note));
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
    final created = PickupRequest(
      id: requestId,
      requestedBy: requesterId,
      status: PickupStatus.pending,
      createdAt: DateTime.utc(2026, 12, 15, 1, 30),
      note: note,
    );
    requests.insert(0, created);
    return created;
  }

  @override
  Future<PickupRequest> cancel(String requestId) async {
    cancelCalls.add(requestId);
    final index = requests.indexWhere((r) => r.id == requestId);
    final cancelled = PickupRequest(
      id: requestId,
      requestedBy: requests[index].requestedBy,
      status: PickupStatus.cancelled,
      createdAt: requests[index].createdAt,
      note: requests[index].note,
    );
    requests[index] = cancelled;
    return cancelled;
  }
}

PickupRequest pendingRequest({String requestedBy = 'director', String? note}) {
  return PickupRequest(
    id: 'req-1',
    requestedBy: requestedBy,
    status: PickupStatus.pending,
    createdAt: DateTime.utc(2026, 12, 15, 1, 12),
    note: note,
  );
}

PickupRequest arrivedRequest({String requestedBy = 'director'}) {
  return PickupRequest(
    id: 'req-1',
    requestedBy: requestedBy,
    status: PickupStatus.arrived,
    createdAt: DateTime.utc(2026, 12, 15, 1, 12),
    arrivedAt: DateTime.utc(2026, 12, 15, 1, 40),
  );
}

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([Map<String, bool>? enabled])
    : enabled = {...?enabled};

  final Map<String, bool> enabled;

  @override
  Future<AppFeatures> fetchFeatures() async => AppFeatures({...enabled});
}

class FakeAttendanceRepository implements AttendanceRepository {
  FakeAttendanceRepository({
    this.today,
    List<AttendanceDay>? days,
    this.rest = const RestStatus(isWorkingDay: true, onLeave: false),
    Set<DateTime>? restDates,
  }) : days = [...?days],
       restDates = {...?restDates};

  Attendance? today;
  RestStatus rest;
  final Set<DateTime> restDates;
  final restMarks = <String>[];
  final restCancels = <String>[];
  Object? nextError;
  final List<AttendanceDay> days;
  final clockIns = <String>[];
  final clockOuts = <String>[];
  final summaryRanges = <(DateTime, DateTime)>[];
  DateTime? firstWorkDate;

  @override
  Future<DateTime?> fetchFirstWorkDate(String driverId, DateTime since) async {
    final first = firstWorkDate;
    return first == null || first.isBefore(since) ? null : first;
  }

  @override
  Future<Attendance?> fetchToday(String driverId) async => today;

  @override
  Future<List<AttendanceDay>> fetchSummary(DateTime from, DateTime to) async {
    summaryRanges.add((from, to));
    return [
      for (final day in days)
        if (!day.workDate.isBefore(from) && !day.workDate.isAfter(to)) day,
    ];
  }

  @override
  Future<RestStatus> fetchRestStatus() async => rest;

  @override
  Future<Set<DateTime>> fetchRestDates(
    String driverId,
    DateTime from,
    DateTime to,
  ) async => {
    for (final date in restDates)
      if (!date.isBefore(from) && !date.isAfter(to)) date,
  };

  @override
  Future<void> markRest({
    required String restId,
    required DateTime deviceAt,
  }) async {
    restMarks.add(restId);
    _throwIfNeeded();
    rest = RestStatus(
      restId: restId,
      restedAt: DateTime.utc(2026, 12, 15, 0, 15),
      isWorkingDay: rest.isWorkingDay,
      onLeave: rest.onLeave,
    );
  }

  @override
  Future<void> cancelRest(String restId) async {
    restCancels.add(restId);
    _throwIfNeeded();
    rest = RestStatus(isWorkingDay: rest.isWorkingDay, onLeave: rest.onLeave);
  }

  @override
  Future<Attendance> clockIn({
    required String attendanceId,
    required DateTime deviceAt,
  }) async {
    clockIns.add(attendanceId);
    _throwIfNeeded();
    final saved = Attendance(
      id: attendanceId,
      clockInAt: DateTime.utc(2026, 12, 15, 0, 30),
    );
    today = saved;
    return saved;
  }

  @override
  Future<Attendance> clockOut({
    required String attendanceId,
    required DateTime deviceAt,
  }) async {
    clockOuts.add(attendanceId);
    _throwIfNeeded();
    final saved = Attendance(
      id: attendanceId,
      clockInAt: today!.clockInAt,
      clockOutAt: DateTime.utc(2026, 12, 15, 9, 45),
    );
    today = saved;
    return saved;
  }

  void _throwIfNeeded() {
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
  }
}

typedef LeaveCall = ({
  String requestId,
  String leaveTypeId,
  DateTime startDate,
  DateTime endDate,
  String? reason,
  LeaveAttachment? attachment,
});

class FakeLeaveRepository implements LeaveRepository {
  FakeLeaveRepository({List<LeaveType>? types, List<LeaveRequest>? leaves})
    : types = [...?types],
      leaves = [...?leaves];

  final List<LeaveType> types;
  final List<LeaveRequest> leaves;
  Object? nextError;
  final requests = <LeaveCall>[];
  final cancels = <(String, String?)>[];

  @override
  Future<List<LeaveType>> fetchTypes() async => [...types];

  @override
  Future<List<LeaveRequest>> fetchMine(String driverId) async => [...leaves];

  @override
  Future<List<LeaveRequest>> fetchActiveBetween(
    String driverId,
    DateTime from,
    DateTime to,
  ) async => [
    for (final leave in leaves)
      if (leave.isActive &&
          !leave.startDate.isAfter(to) &&
          !leave.endDate.isBefore(from))
        leave,
  ];

  @override
  Future<void> requestLeave({
    required String requestId,
    required String leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    String? reason,
    LeaveAttachment? attachment,
  }) async {
    requests.add((
      requestId: requestId,
      leaveTypeId: leaveTypeId,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
      attachment: attachment,
    ));
    _throwIfNeeded();
    final type = types.firstWhere((type) => type.id == leaveTypeId);
    leaves.insert(
      0,
      LeaveRequest(
        id: requestId,
        driverId: 'user-1',
        typeCode: type.code,
        typeNames: type.names,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        attachmentPath: attachment == null
            ? null
            : 'user-1/$requestId/${attachment.name}',
        attachmentName: attachment?.name,
        attachmentMime: attachment?.mimeType,
        status: LeaveStatus.active,
        createdAt: DateTime.utc(2026, 12, 17, 3),
        driverCanCancel: true,
      ),
    );
  }

  @override
  Future<String> attachmentUrl(String path) async =>
      'https://example.test/$path';

  @override
  Future<void> cancel(String requestId, {String? reason}) async {
    cancels.add((requestId, reason));
    _throwIfNeeded();
    final index = leaves.indexWhere((leave) => leave.id == requestId);
    final leave = leaves[index];
    leaves[index] = LeaveRequest(
      id: leave.id,
      driverId: leave.driverId,
      typeCode: leave.typeCode,
      typeNames: leave.typeNames,
      startDate: leave.startDate,
      endDate: leave.endDate,
      reason: leave.reason,
      status: LeaveStatus.cancelled,
      createdAt: leave.createdAt,
      cancelledAt: DateTime.utc(2026, 12, 17, 4),
      cancelledById: leave.driverId,
      cancelReason: reason,
    );
  }

  void _throwIfNeeded() {
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
  }
}

class FakeCalendarRepository implements CalendarRepository {
  FakeCalendarRepository([WorkCalendar? calendar])
    : calendar = calendar ?? WorkCalendar();

  WorkCalendar calendar;

  @override
  Future<WorkCalendar> fetchCalendar(DateTime from, DateTime to) async =>
      calendar;
}

class FakeAttachmentPicker implements AttachmentPicker {
  FakeAttachmentPicker({PickResult? photo, PickResult? file})
    : photo = photo ?? const PickCancelled(),
      file = file ?? const PickCancelled();

  PickResult photo;
  PickResult file;
  int photoCalls = 0;
  int fileCalls = 0;

  @override
  Future<PickResult> takePhoto() async {
    photoCalls++;
    return photo;
  }

  @override
  Future<PickResult> chooseFile() async {
    fileCalls++;
    return file;
  }
}
