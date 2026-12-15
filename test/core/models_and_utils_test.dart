import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:chauffy/core/errors/action_failure.dart';
import 'package:chauffy/core/utils/time_format.dart';
import 'package:chauffy/core/utils/uuid.dart';
import 'package:chauffy/data/models/location_fix.dart';
import 'package:chauffy/data/models/pickup_request.dart';
import 'package:chauffy/data/models/shift.dart';
import 'package:chauffy/features/auth/profile_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../support/localized_app.dart';

void main() {
  group('generateUuidV4', () {
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );

    test('produces valid version 4 ids', () {
      for (var i = 0; i < 200; i++) {
        expect(pattern.hasMatch(generateUuidV4()), isTrue);
      }
    });

    test('ids are unique', () {
      final ids = {for (var i = 0; i < 1000; i++) generateUuidV4()};
      expect(ids, hasLength(1000));
    });

    test('is deterministic for a seeded source', () {
      expect(generateUuidV4(Random(1)), generateUuidV4(Random(1)));
    });
  });

  group('Shift.fromJson', () {
    test('parses open trip', () {
      final shift = Shift.fromJson({
        'id': 's1',
        'driver_id': 'd1',
        'start_at': '2026-12-15T02:05:00+00:00',
        'end_at': null,
        'flagged_incomplete_at': null,
      });
      expect(shift.startAt, DateTime.utc(2026, 12, 15, 2, 5));
      expect(shift.isOpen, isTrue);
    });

    test('closed or flagged trip is not open', () {
      final closed = Shift.fromJson({
        'id': 's1',
        'driver_id': 'd1',
        'start_at': '2026-12-15T02:05:00+00:00',
        'end_at': '2026-12-15T04:00:00+00:00',
      });
      final flagged = Shift.fromJson({
        'id': 's2',
        'driver_id': 'd1',
        'start_at': '2026-12-15T02:05:00+00:00',
        'flagged_incomplete_at': '2026-12-16T02:05:00+00:00',
      });
      expect(closed.isOpen, isFalse);
      expect(flagged.isOpen, isFalse);
    });
  });

  group('PickupRequest.fromJson', () {
    test('parses fields and status', () {
      final request = PickupRequest.fromJson({
        'id': 'r1',
        'requested_by': 'u1',
        'status': 'pending',
        'created_at': '2026-12-15T01:12:00+00:00',
        'note': 'Lobby',
      });
      expect(request.isPending, isTrue);
      expect(request.note, 'Lobby');
    });

    test('unknown status is not pending', () {
      expect(PickupStatus.parse('weird'), PickupStatus.unknown);
      expect(PickupStatus.parse('fulfilled'), PickupStatus.fulfilled);
    });
  });

  group('LocationFix', () {
    test('ok sends coordinates', () {
      const fix = LocationFix.ok(lat: -6.2, lng: 106.8, accuracyMeters: 9);
      expect(fix.toRpcParams(), {
        'p_location_status': 'ok',
        'p_lat': -6.2,
        'p_lng': 106.8,
        'p_accuracy_m': 9.0,
      });
    });

    test('denied and unavailable send no coordinates', () {
      expect(const LocationFix.denied().toRpcParams(), {
        'p_location_status': 'denied',
        'p_lat': null,
        'p_lng': null,
        'p_accuracy_m': null,
      });
      expect(
        const LocationFix.unavailable().toRpcParams()['p_location_status'],
        'unavailable',
      );
    });
  });

  group('classifyActionError', () {
    test('maps server codes', () {
      expect(
        classifyActionError(
          const PostgrestException(message: 'open_shift_exists'),
        ),
        ActionFailure.openTripExists,
      );
      expect(
        classifyActionError(
          const PostgrestException(message: 'shift_too_long'),
        ),
        ActionFailure.tripTooLong,
      );
      expect(
        classifyActionError(
          const PostgrestException(message: 'pickup_already_requested'),
        ),
        ActionFailure.alreadyRequested,
      );
      expect(
        classifyActionError(const PostgrestException(message: 'something new')),
        ActionFailure.unknown,
      );
    });

    test('maps network errors', () {
      expect(
        classifyActionError(const SocketException('x')),
        ActionFailure.network,
      );
      expect(classifyActionError(TimeoutException('x')), ActionFailure.network);
      expect(classifyActionError(StateError('x')), ActionFailure.unknown);
    });

    test('every failure has a message in every language', () {
      for (final l10n in [en, id, it]) {
        final messages = ActionFailure.values.map((f) => f.message(l10n));
        expect(messages.every((m) => m.isNotEmpty), isTrue);
        expect(messages.toSet(), hasLength(ActionFailure.values.length));
      }
    });
  });

  group('formatting', () {
    test('elapsed time', () {
      expect(formatElapsed(en, const Duration(minutes: 5)), '0h 5m');
      expect(formatElapsed(en, const Duration(hours: 2, minutes: 7)), '2h 7m');
      expect(formatElapsed(id, const Duration(hours: 1)), '1 j 0 m');
      expect(formatElapsed(en, const Duration(minutes: -3)), '0h 0m');
    });

    test('initials', () {
      expect(initialsOf('Budi Santoso'), 'BS');
      expect(initialsOf('  henry  '), 'H');
      expect(initialsOf('Anna Maria Rossi'), 'AM');
      expect(initialsOf(''), '?');
    });
  });
}
