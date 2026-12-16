import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';

enum ActionFailure {
  network,
  notAllowed,
  openTripExists,
  overlap,
  tripTooLong,
  tripFlagged,
  alreadyRequested,
  requestClosed,
  arrivalClosed,
  noteTooLong,
  alreadyClockedIn,
  attendanceDayEnded,
  featureDisabled,
  unknown,
}

const _codes = {
  'not_allowed': ActionFailure.notAllowed,
  'open_shift_exists': ActionFailure.openTripExists,
  'overlapping_shift': ActionFailure.overlap,
  'shift_too_long': ActionFailure.tripTooLong,
  'shift_flagged_incomplete': ActionFailure.tripFlagged,
  'pickup_already_requested': ActionFailure.alreadyRequested,
  'request_not_pending': ActionFailure.requestClosed,
  'request_not_found': ActionFailure.requestClosed,
  'arrival_not_found': ActionFailure.arrivalClosed,
  'arrival_already_started': ActionFailure.arrivalClosed,
  'note_too_long': ActionFailure.noteTooLong,
  'already_clocked_in': ActionFailure.alreadyClockedIn,
  'attendance_day_ended': ActionFailure.attendanceDayEnded,
  'feature_disabled': ActionFailure.featureDisabled,
};

ActionFailure classifyActionError(Object error) {
  if (error is PostgrestException) {
    return _codes[error.message] ?? ActionFailure.unknown;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error is HandshakeException ||
      error.toString().startsWith('ClientException')) {
    return ActionFailure.network;
  }
  return ActionFailure.unknown;
}

extension ActionFailureMessage on ActionFailure {
  String message(AppLocalizations l10n) => switch (this) {
    ActionFailure.network => l10n.actionErrorNetwork,
    ActionFailure.notAllowed => l10n.actionErrorNotAllowed,
    ActionFailure.openTripExists => l10n.actionErrorOpenTripExists,
    ActionFailure.overlap => l10n.actionErrorOverlap,
    ActionFailure.tripTooLong => l10n.actionErrorTripTooLong,
    ActionFailure.tripFlagged => l10n.actionErrorTripFlagged,
    ActionFailure.alreadyRequested => l10n.actionErrorAlreadyRequested,
    ActionFailure.requestClosed => l10n.actionErrorRequestClosed,
    ActionFailure.arrivalClosed => l10n.actionErrorArrivalClosed,
    ActionFailure.noteTooLong => l10n.actionErrorNoteTooLong,
    ActionFailure.alreadyClockedIn => l10n.actionErrorAlreadyClockedIn,
    ActionFailure.attendanceDayEnded => l10n.actionErrorAttendanceDayEnded,
    ActionFailure.featureDisabled => l10n.actionErrorFeatureDisabled,
    ActionFailure.unknown => l10n.actionErrorUnknown,
  };
}
