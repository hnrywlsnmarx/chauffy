import 'dart:typed_data';

import 'package:chauffy/core/errors/action_failure.dart';
import 'package:chauffy/core/utils/date_only.dart';
import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/attachment_picker.dart';
import 'package:chauffy/data/models/attendance_day.dart';
import 'package:chauffy/data/models/leave.dart';
import 'package:chauffy/data/models/leave_attachment.dart';
import 'package:chauffy/data/models/work_calendar.dart';
import 'package:chauffy/features/leave/leave_rules.dart';
import 'package:chauffy/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

final en = AppLocalizationsEn();

const _annual = LeaveType(
  id: 't-annual',
  code: 'annual',
  names: {'en': 'Annual leave', 'id': 'Cuti tahunan', 'it': 'Ferie'},
  earliestStartOffsetDays: 1,
  reasonRequired: false,
);

const _sick = LeaveType(
  id: 't-sick',
  code: 'sick',
  names: {'en': 'Sick leave', 'id': 'Sakit', 'it': 'Malattia'},
  earliestStartOffsetDays: -7,
  attachmentRequired: true,
);

final _doctorNote = LeaveAttachment(
  name: 'doctor-note.jpg',
  bytes: Uint8List.fromList(List.filled(2048, 7)),
  mimeType: 'image/jpeg',
);

LeaveRequest _leave({
  required String id,
  bool canCancel = true,
  LeaveStatus status = LeaveStatus.active,
  String? cancelledById,
  String? cancelledByName,
  String? cancelReason,
  String? reason = 'Family trip',
  String? attachmentPath,
  String? attachmentName,
  String? attachmentMime,
}) {
  return LeaveRequest(
    id: id,
    driverId: 'user-1',
    typeCode: 'annual',
    typeNames: _annual.names,
    startDate: DateTime.utc(2026, 12, 20),
    endDate: DateTime.utc(2026, 12, 22),
    reason: reason,
    attachmentPath: attachmentPath,
    attachmentName: attachmentName,
    attachmentMime: attachmentMime,
    status: status,
    createdAt: DateTime.utc(2026, 12, 17),
    cancelledAt: status == LeaveStatus.cancelled
        ? DateTime.utc(2026, 12, 18)
        : null,
    cancelledById: cancelledById,
    cancelledByName: cancelledByName,
    cancelReason: cancelReason,
    driverCanCancel: canCancel,
  );
}

Future<void> _openLeave(WidgetTester tester, AppHarness harness) async {
  await tester.binding.setSurfaceSize(const Size(800, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await harness.pump(tester, readySession(AppRole.driver));
  await tester.tap(find.byKey(const ValueKey('nav-leave')));
  await tester.pumpAndSettle();
}

Future<void> _chooseType(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(const ValueKey('leave-type-field')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const ValueKey('leave-submit')));
  await tester.tap(find.byKey(const ValueKey('leave-submit')));
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(ValueKey(key)));
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

Future<void> _acceptDatePicker(WidgetTester tester, Key field) async {
  await tester.tap(find.byKey(field));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  group('leave rules', () {
    final today = DateTime.utc(2026, 12, 17);

    test('annual leave starts tomorrow at the earliest', () {
      final bounds = leaveStartBounds(_annual, today);
      expect(bounds.first, DateTime.utc(2026, 12, 18));
      expect(bounds.last, DateTime.utc(2027, 12, 17));
      expect(withinBounds(today, bounds), isFalse);
      expect(withinBounds(DateTime.utc(2026, 12, 18), bounds), isTrue);
    });

    test('sick leave can go back seven days', () {
      final bounds = leaveStartBounds(_sick, today);
      expect(bounds.first, DateTime.utc(2026, 12, 10));
      expect(withinBounds(DateTime.utc(2026, 12, 9), bounds), isFalse);
    });

    test('one request covers at most 60 days', () {
      final bounds = leaveEndBounds(DateTime.utc(2026, 12, 18));
      expect(bounds.first, DateTime.utc(2026, 12, 18));
      expect(bounds.last, DateTime.utc(2027, 2, 15));
      expect(daysBetween(bounds.first, bounds.last) + 1, maxLeaveDays);
    });

    test('leave rows parse from the log view', () {
      final leave = LeaveRequest.fromJson({
        'id': 'l1',
        'driver_id': 'user-1',
        'leave_type_code': 'sick',
        'leave_type_name_en': 'Sick leave',
        'leave_type_name_id': 'Sakit',
        'leave_type_name_it': '',
        'start_date': '2026-12-15',
        'end_date': '2026-12-17',
        'reason': null,
        'attachment_path': 'user-1/l1/note.pdf',
        'attachment_name': 'note.pdf',
        'attachment_mime': 'application/pdf',
        'status': 'cancelled',
        'created_at': '2026-12-15T01:00:00Z',
        'cancelled_at': '2026-12-15T02:00:00Z',
        'cancelled_by': 'director-1',
        'cancelled_by_name': 'Pak Direktur',
        'cancel_reason': null,
        'driver_can_cancel': false,
      });
      expect(leave.dayCount, 3);
      expect(leave.reason, isNull);
      expect(leave.hasAttachment, isTrue);
      expect(leave.attachmentIsImage, isFalse);
      expect(leave.isActive, isFalse);
      expect(leave.cancelledByDriver, isFalse);
      expect(leave.typeName('id'), 'Sakit');
      expect(leave.typeName('it'), 'Sick leave');
      expect(leave.covers(DateTime.utc(2026, 12, 16)), isTrue);
      expect(leave.covers(DateTime.utc(2026, 12, 18)), isFalse);
    });

    test('leave errors are classified', () {
      for (final entry in {
        'leave_overlap': ActionFailure.leaveOverlap,
        'leave_start_too_early': ActionFailure.leaveStartTooEarly,
        'leave_already_started': ActionFailure.leaveAlreadyStarted,
        'invalid_leave_type': ActionFailure.leaveTypeUnavailable,
        'leave_too_long': ActionFailure.leaveTooLong,
        'leave_no_working_days': ActionFailure.leaveNoWorkingDays,
        'attachment_required': ActionFailure.attachmentRequired,
      }.entries) {
        expect(
          classifyActionError(PostgrestException(message: entry.key)),
          entry.value,
        );
      }
      expect(
        classifyActionError(const StorageException('boom')),
        ActionFailure.attachmentUploadFailed,
      );
    });

    test('leave counts working days only', () {
      final calendar = WorkCalendar(
        holidays: {
          DateTime.utc(2026, 12, 24): HolidayKind.collective,
          DateTime.utc(2026, 12, 25): HolidayKind.national,
        },
      );
      expect(
        calendar.workingDays(
          DateTime.utc(2026, 12, 18),
          DateTime.utc(2026, 12, 22),
        ),
        3,
      );
      expect(
        calendar.workingDays(
          DateTime.utc(2026, 12, 19),
          DateTime.utc(2026, 12, 20),
        ),
        0,
      );
      expect(
        calendar.workingDays(
          DateTime.utc(2026, 12, 21),
          DateTime.utc(2026, 12, 27),
        ),
        4,
      );
    });

    test('attachment names and types are checked', () {
      expect(attachmentMimeFor('Scan.PDF'), 'application/pdf');
      expect(attachmentMimeFor('photo.jpeg'), 'image/jpeg');
      expect(attachmentMimeFor('photo.heic'), isNull);
      expect(maxAttachmentBytes, 2 * 1024 * 1024);
      final safe = safeAttachmentName('surat dokter (1).pdf');
      expect(safe, isNot(contains(' ')));
      expect(safe, endsWith('.pdf'));
    });
  });

  group('leave request form', () {
    testWidgets('missing fields show validation messages', (tester) async {
      final harness = AppHarness(leave: FakeLeaveRepository(types: [_annual]));
      await _openLeave(tester, harness);

      await tester.tap(find.byKey(const ValueKey('leave-submit')));
      await tester.pumpAndSettle();

      expect(find.text(en.leaveTypeRequired), findsOneWidget);
      expect(find.text(en.leaveDateRequired), findsNWidgets(2));
      expect(find.byKey(const ValueKey('leave-reason-field')), findsNothing);
      expect(
        find.byKey(const ValueKey('leave-attachment-field')),
        findsNothing,
      );
      expect(harness.leave.requests, isEmpty);
    });

    testWidgets('annual leave is submitted from tomorrow without a reason', (
      tester,
    ) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(types: [_annual, _sick]),
      );
      await _openLeave(tester, harness);

      await tester.tap(find.byKey(const ValueKey('leave-type-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annual leave').last);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('leave-earliest-start')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('leave-reason-field')), findsNothing);
      expect(
        find.byKey(const ValueKey('leave-attachment-field')),
        findsNothing,
      );

      await _acceptDatePicker(tester, const ValueKey('leave-start-field'));
      await _acceptDatePicker(tester, const ValueKey('leave-end-field'));
      final firstDay = addDays(appToday(), 1);
      expect(
        find.text(
          en.leaveDayCount(WorkCalendar().workingDays(firstDay, firstDay)),
        ),
        findsOneWidget,
      );

      await _submit(tester);

      final tomorrow = addDays(appToday(), 1);
      expect(harness.leave.requests, hasLength(1));
      final call = harness.leave.requests.single;
      expect(call.leaveTypeId, 't-annual');
      expect(call.startDate, tomorrow);
      expect(call.endDate, tomorrow);
      expect(call.reason, isNull);
      expect(call.attachment, isNull);
      expect(find.text(en.leaveSubmitted), findsOneWidget);
      expect(
        find.byKey(ValueKey('leave-item-${call.requestId}')),
        findsOneWidget,
      );
    });

    testWidgets('server rejection keeps the form and shows the reason', (
      tester,
    ) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(types: [_sick])
          ..nextError = const PostgrestException(message: 'leave_overlap'),
        picker: FakeAttachmentPicker(photo: Picked(_doctorNote)),
      );
      await _openLeave(tester, harness);

      await _chooseType(tester, 'Sick leave');
      await _acceptDatePicker(tester, const ValueKey('leave-start-field'));
      await _acceptDatePicker(tester, const ValueKey('leave-end-field'));
      await tester.enterText(
        find.byKey(const ValueKey('leave-reason-field')),
        'Flu',
      );
      await _tapKey(tester, 'leave-attachment-camera');
      await _submit(tester);

      expect(find.text(en.actionErrorLeaveOverlap), findsOneWidget);
      expect(harness.leave.requests.single.startDate, addDays(appToday(), -7));
      expect(find.text('Flu'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('leave-attachment-picked')),
        findsOneWidget,
      );
    });

    testWidgets('leave without working days is refused', (tester) async {
      final firstDay = addDays(appToday(), 1);
      final harness = AppHarness(
        leave: FakeLeaveRepository(types: [_annual]),
        calendar: FakeCalendarRepository(
          WorkCalendar(holidays: {firstDay: HolidayKind.national}),
        ),
      );
      await _openLeave(tester, harness);

      await _chooseType(tester, 'Annual leave');
      await _acceptDatePicker(tester, const ValueKey('leave-start-field'));
      await _acceptDatePicker(tester, const ValueKey('leave-end-field'));
      expect(
        find.byKey(const ValueKey('leave-no-working-days')),
        findsOneWidget,
      );
      await _submit(tester);

      expect(harness.leave.requests, isEmpty);
    });

    testWidgets('sick leave needs a reason and an attachment', (tester) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(types: [_sick]),
        picker: FakeAttachmentPicker(file: Picked(_doctorNote)),
      );
      await _openLeave(tester, harness);

      await _chooseType(tester, 'Sick leave');
      expect(find.text(en.leaveAttachmentRequiredHint), findsOneWidget);
      await _acceptDatePicker(tester, const ValueKey('leave-start-field'));
      await _acceptDatePicker(tester, const ValueKey('leave-end-field'));
      await _submit(tester);

      expect(find.text(en.leaveReasonRequired), findsOneWidget);
      expect(find.text(en.leaveAttachmentRequired), findsOneWidget);
      expect(harness.leave.requests, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('leave-reason-field')),
        'Fever',
      );
      await _tapKey(tester, 'leave-attachment-file');
      expect(find.text('doctor-note.jpg'), findsOneWidget);
      expect(find.text(en.leaveAttachmentRequired), findsNothing);
      await _submit(tester);

      final call = harness.leave.requests.single;
      expect(call.reason, 'Fever');
      expect(call.attachment, same(_doctorNote));
      expect(harness.picker.fileCalls, 1);
      expect(find.text(en.leaveSubmitted), findsOneWidget);
    });

    testWidgets('too large or unsupported files are refused', (tester) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(types: [_sick]),
        picker: FakeAttachmentPicker(
          photo: const PickTooLarge(),
          file: const PickUnsupported(),
        ),
      );
      await _openLeave(tester, harness);
      await _chooseType(tester, 'Sick leave');

      await _tapKey(tester, 'leave-attachment-camera');
      expect(find.text(en.leaveAttachmentTooLarge), findsOneWidget);

      await _tapKey(tester, 'leave-attachment-file');
      expect(find.text(en.leaveAttachmentUnsupported), findsOneWidget);
      expect(
        find.byKey(const ValueKey('leave-attachment-picked')),
        findsNothing,
      );
    });

    testWidgets('a picked attachment can be removed', (tester) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(types: [_sick]),
        picker: FakeAttachmentPicker(photo: Picked(_doctorNote)),
      );
      await _openLeave(tester, harness);
      await _chooseType(tester, 'Sick leave');

      await _tapKey(tester, 'leave-attachment-camera');
      await _tapKey(tester, 'leave-attachment-remove');

      expect(
        find.byKey(const ValueKey('leave-attachment-picked')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('leave-attachment-camera')),
        findsOneWidget,
      );
    });

    testWidgets('no leave types shows a notice', (tester) async {
      await _openLeave(tester, AppHarness());

      expect(find.byKey(const ValueKey('leave-no-types')), findsOneWidget);
    });
  });

  group('my leave', () {
    testWidgets('driver cancels a leave that has not started', (tester) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(
          types: [_annual],
          leaves: [_leave(id: 'l1')],
        ),
      );
      await _openLeave(tester, harness);
      await tester.tap(find.byKey(const ValueKey('leave-tab-mine')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('leave-cancel-l1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('leave-cancel-reason')),
        'Plans changed',
      );
      await tester.tap(find.byKey(const ValueKey('confirm-cancel-leave')));
      await tester.pumpAndSettle();

      expect(harness.leave.cancels, [('l1', 'Plans changed')]);
      expect(find.text(en.leaveCancelDone), findsOneWidget);
      expect(find.text(en.leaveCancelledByYou), findsOneWidget);
      expect(find.byKey(const ValueKey('leave-cancel-l1')), findsNothing);
    });

    testWidgets('keeping the leave does not cancel it', (tester) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(leaves: [_leave(id: 'l1')]),
      );
      await _openLeave(tester, harness);
      await tester.tap(find.byKey(const ValueKey('leave-tab-mine')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('leave-cancel-l1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.leaveKeep));
      await tester.pumpAndSettle();

      expect(harness.leave.cancels, isEmpty);
    });

    testWidgets('started and cancelled leave show their state', (tester) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(
          leaves: [
            _leave(id: 'l1', canCancel: false),
            _leave(
              id: 'l2',
              canCancel: false,
              status: LeaveStatus.cancelled,
              cancelledById: 'director-1',
              cancelledByName: 'Pak Direktur',
              cancelReason: 'Needed on the 21st',
            ),
          ],
        ),
      );
      await _openLeave(tester, harness);
      await tester.tap(find.byKey(const ValueKey('leave-tab-mine')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('leave-cancel-l1')), findsNothing);
      expect(find.byKey(const ValueKey('leave-locked-l1')), findsOneWidget);
      expect(find.text(en.leaveCancelledBy('Pak Direktur')), findsOneWidget);
      expect(
        find.text(en.leaveReasonLine('Needed on the 21st')),
        findsOneWidget,
      );
    });

    testWidgets('leave without a reason shows its attachment', (tester) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(
          leaves: [
            _leave(
              id: 'l1',
              reason: null,
              attachmentPath: 'user-1/l1/note.pdf',
              attachmentName: 'note.pdf',
              attachmentMime: 'application/pdf',
            ),
          ],
        ),
      );
      await _openLeave(tester, harness);
      await tester.tap(find.byKey(const ValueKey('leave-tab-mine')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('leave-attachment-l1')), findsOneWidget);
      expect(find.text('note.pdf'), findsOneWidget);
      expect(find.textContaining('Family trip'), findsNothing);
      expect(find.text(en.leaveDayCount(2)), findsOneWidget);
    });

    testWidgets('tapping a PDF attachment opens it outside the app', (
      tester,
    ) async {
      final harness = AppHarness(
        leave: FakeLeaveRepository(
          leaves: [
            _leave(
              id: 'l1',
              attachmentPath: 'user-1/l1/note.pdf',
              attachmentName: 'note.pdf',
              attachmentMime: 'application/pdf',
            ),
          ],
        ),
      );
      await _openLeave(tester, harness);
      await tester.tap(find.byKey(const ValueKey('leave-tab-mine')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('leave-attachment-l1')));
      await tester.pumpAndSettle();

      expect(harness.openedUrls, [
        Uri.parse('https://example.test/user-1/l1/note.pdf'),
      ]);
      expect(find.text(en.leaveAttachmentOpenFailed), findsNothing);
    });

    testWidgets('a PDF that cannot be opened shows a message', (tester) async {
      final harness = AppHarness(
        urlOpenResult: false,
        leave: FakeLeaveRepository(
          leaves: [
            _leave(
              id: 'l1',
              attachmentPath: 'user-1/l1/note.pdf',
              attachmentName: 'note.pdf',
              attachmentMime: 'application/pdf',
            ),
          ],
        ),
      );
      await _openLeave(tester, harness);
      await tester.tap(find.byKey(const ValueKey('leave-tab-mine')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('leave-attachment-l1')));
      await tester.pumpAndSettle();

      expect(find.text(en.leaveAttachmentOpenFailed), findsOneWidget);
    });
  });
}
