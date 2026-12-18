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
  restedToday,
  restNotWorkingDay,
  restOnLeave,
  alreadyRested,
  restNotToday,
  featureDisabled,
  reasonRequired,
  reasonTooLong,
  leaveEndBeforeStart,
  leaveTooLong,
  leaveNoWorkingDays,
  leaveStartTooEarly,
  leaveTooFarAhead,
  leaveTypeUnavailable,
  leaveOverlap,
  leaveAlreadyStarted,
  attachmentRequired,
  attachmentUploadFailed,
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
  'rested_today': ActionFailure.restedToday,
  'rest_not_working_day': ActionFailure.restNotWorkingDay,
  'rest_on_leave': ActionFailure.restOnLeave,
  'already_rested': ActionFailure.alreadyRested,
  'rest_not_today': ActionFailure.restNotToday,
  'rest_not_found': ActionFailure.restNotToday,
  'feature_disabled': ActionFailure.featureDisabled,
  'reason_required': ActionFailure.reasonRequired,
  'reason_too_long': ActionFailure.reasonTooLong,
  'leave_end_before_start': ActionFailure.leaveEndBeforeStart,
  'leave_too_long': ActionFailure.leaveTooLong,
  'leave_no_working_days': ActionFailure.leaveNoWorkingDays,
  'leave_start_too_early': ActionFailure.leaveStartTooEarly,
  'leave_too_far_ahead': ActionFailure.leaveTooFarAhead,
  'invalid_leave_type': ActionFailure.leaveTypeUnavailable,
  'leave_overlap': ActionFailure.leaveOverlap,
  'leave_already_started': ActionFailure.leaveAlreadyStarted,
  'attachment_required': ActionFailure.attachmentRequired,
  'invalid_attachment': ActionFailure.attachmentUploadFailed,
  'attachment_missing': ActionFailure.attachmentUploadFailed,
};

ActionFailure classifyActionError(Object error) {
  if (error is PostgrestException) {
    return _codes[error.message] ?? ActionFailure.unknown;
  }
  if (error is StorageException) {
    return ActionFailure.attachmentUploadFailed;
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
    ActionFailure.restedToday => l10n.actionErrorRestedToday,
    ActionFailure.restNotWorkingDay => l10n.actionErrorRestNotWorkingDay,
    ActionFailure.restOnLeave => l10n.actionErrorRestOnLeave,
    ActionFailure.alreadyRested => l10n.actionErrorAlreadyRested,
    ActionFailure.restNotToday => l10n.actionErrorRestNotToday,
    ActionFailure.featureDisabled => l10n.actionErrorFeatureDisabled,
    ActionFailure.reasonRequired => l10n.actionErrorReasonRequired,
    ActionFailure.reasonTooLong => l10n.actionErrorReasonTooLong,
    ActionFailure.leaveEndBeforeStart => l10n.actionErrorLeaveEndBeforeStart,
    ActionFailure.leaveTooLong => l10n.actionErrorLeaveTooLong,
    ActionFailure.leaveNoWorkingDays => l10n.actionErrorLeaveNoWorkingDays,
    ActionFailure.leaveStartTooEarly => l10n.actionErrorLeaveStartTooEarly,
    ActionFailure.leaveTooFarAhead => l10n.actionErrorLeaveTooFarAhead,
    ActionFailure.leaveTypeUnavailable => l10n.actionErrorLeaveTypeUnavailable,
    ActionFailure.leaveOverlap => l10n.actionErrorLeaveOverlap,
    ActionFailure.leaveAlreadyStarted => l10n.actionErrorLeaveAlreadyStarted,
    ActionFailure.attachmentRequired => l10n.leaveAttachmentRequired,
    ActionFailure.attachmentUploadFailed => l10n.actionErrorAttachmentUpload,
    ActionFailure.unknown => l10n.actionErrorUnknown,
  };
}
