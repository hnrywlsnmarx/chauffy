// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Chauffy';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Please sign in to continue.';

  @override
  String get emailHint => 'Email';

  @override
  String get passwordHint => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get forgotPasswordPrompt => 'Forgot password? ';

  @override
  String get contactAdmin => 'Contact admin.';

  @override
  String get emailRequired => 'Email is required.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get authErrorNetwork =>
      'Can\'t reach the server. Check your internet connection and try again.';

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Email not confirmed yet. Contact admin.';

  @override
  String get authErrorUserBanned => 'This account is blocked. Contact admin.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorUnknown =>
      'Something went wrong. Please try again shortly.';

  @override
  String get sessionLoadFailedTitle => 'Couldn\'t load your account';

  @override
  String get sessionLoadFailedBody =>
      'Check your internet connection and try again.';

  @override
  String get retry => 'Try again';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutFailed => 'Couldn\'t sign out. Please try again.';

  @override
  String get inactiveTitle => 'Account not active';

  @override
  String get inactiveBody =>
      'Your account hasn\'t been activated or assigned a role yet. Contact admin to activate it.';

  @override
  String get checkAgain => 'Check again';

  @override
  String get shiftTitle => 'Shift';

  @override
  String get summaryTitle => 'Summary';

  @override
  String greeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get languageLabel => 'Language';

  @override
  String get accountMenu => 'Account';

  @override
  String get roleDriver => 'Driver';

  @override
  String get roleDirector => 'Director';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get tripReadyTitle => 'Ready for pick up';

  @override
  String get tripReadyBody => 'Tap Arrived when you reach the pickup point.';

  @override
  String get arriveButton => 'Arrived at pickup point';

  @override
  String get arrivedTitle => 'At pickup point';

  @override
  String arrivedAt(String time) {
    return 'Arrived at $time';
  }

  @override
  String get arrivedBody => 'Tap Start trip once the director is in the car.';

  @override
  String arrivalRecorded(String time) {
    return 'Arrival recorded at $time. The director has been notified.';
  }

  @override
  String get cancelArrivalButton => 'Cancel arrival';

  @override
  String get cancelArrivalConfirm => 'Cancel this arrival?';

  @override
  String get arrivalCancelled => 'Arrival cancelled.';

  @override
  String get startTripButton => 'Start trip';

  @override
  String get tripOpenTitle => 'On trip';

  @override
  String tripStartedAt(String time) {
    return 'Started at $time';
  }

  @override
  String tripElapsed(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get dropOffButton => 'Drop off';

  @override
  String get dropOffConfirmTitle => 'End this trip?';

  @override
  String get dropOffConfirmBody => 'Make sure the director has arrived.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmYes => 'Yes';

  @override
  String get gettingLocation => 'Getting location…';

  @override
  String get saving => 'Saving…';

  @override
  String tripStartRecorded(String time) {
    return 'Trip started at $time.';
  }

  @override
  String dropOffRecorded(String time) {
    return 'Drop off recorded at $time.';
  }

  @override
  String get recordedWithoutLocation => 'Location was not available.';

  @override
  String get pickupRequestedTitle => 'Pickup requested';

  @override
  String requestedAt(String time) {
    return 'Requested at $time';
  }

  @override
  String get requestPickupTitle => 'Need a pickup?';

  @override
  String get requestPickupBody => 'The driver will be notified right away.';

  @override
  String get requestPickupButton => 'Request pickup';

  @override
  String get requestNoteHint => 'Note (optional), e.g. pickup point';

  @override
  String get send => 'Send';

  @override
  String get pickupPendingBody => 'Waiting for the driver.';

  @override
  String get driverArrivedTitle => 'Your driver has arrived';

  @override
  String get driverArrivedBody => 'The driver is waiting at the pickup point.';

  @override
  String get cancelRequestButton => 'Cancel request';

  @override
  String get cancelRequestConfirm => 'Cancel this pickup request?';

  @override
  String get requestSent => 'Pickup request sent.';

  @override
  String get requestCancelled => 'Pickup request cancelled.';

  @override
  String get loadFailed => 'Couldn\'t load data.';

  @override
  String get summaryComingSoon => 'Daily summary is coming soon.';

  @override
  String get actionErrorNetwork =>
      'Can\'t reach the server. Check your internet connection and try again.';

  @override
  String get actionErrorNotAllowed => 'You don\'t have access to do this.';

  @override
  String get actionErrorOpenTripExists => 'A trip is already in progress.';

  @override
  String get actionErrorOverlap => 'This time overlaps another trip.';

  @override
  String get actionErrorTripTooLong =>
      'This trip is too long to close. Ask admin to correct it.';

  @override
  String get actionErrorTripFlagged => 'This trip was marked incomplete.';

  @override
  String get actionErrorAlreadyRequested =>
      'You already have a pending pickup request.';

  @override
  String get actionErrorRequestClosed => 'This request is no longer pending.';

  @override
  String get actionErrorArrivalClosed => 'This arrival is no longer active.';

  @override
  String get actionErrorNoteTooLong => 'Note is too long (max 500 characters).';

  @override
  String get actionErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get navTripLog => 'Trip Log';

  @override
  String get navAttendance => 'Attendance';

  @override
  String get attendanceTitle => 'Attendance';

  @override
  String get clockInButton => 'Clock In';

  @override
  String get clockOutButton => 'Clock Out';

  @override
  String get attendanceReadyTitle => 'Not clocked in yet';

  @override
  String get attendanceReadyBody => 'Tap the button when you start work today.';

  @override
  String get attendanceOpenTitle => 'You are clocked in';

  @override
  String get attendanceDoneTitle => 'Done for today';

  @override
  String get attendanceDoneLabel => 'Done';

  @override
  String clockedInAt(String time) {
    return 'Clocked in at $time';
  }

  @override
  String clockedOutAt(String time) {
    return 'Clocked out at $time';
  }

  @override
  String clockInRecorded(String time) {
    return 'Clocked in at $time.';
  }

  @override
  String clockOutRecorded(String time) {
    return 'Clocked out at $time.';
  }

  @override
  String get clockOutConfirmTitle => 'Clock out now?';

  @override
  String get clockOutConfirmBody => 'You can clock in only once a day.';

  @override
  String get clockInConfirmTitle => 'Clock in now?';

  @override
  String get clockInConfirmBody => 'Your start time will be recorded now.';

  @override
  String get restButton => 'Stand by';

  @override
  String get cancelRestButton => 'Cancel stand by';

  @override
  String get restConfirmTitle => 'Mark today as stand by?';

  @override
  String get restConfirmBody =>
      'You cannot clock in today unless you cancel it. The director will be notified.';

  @override
  String get cancelRestConfirmTitle => 'Cancel today\'s stand by?';

  @override
  String get cancelRestConfirmBody =>
      'You can clock in after cancelling. The director will be notified.';

  @override
  String get restRecorded => 'Today is marked as stand by.';

  @override
  String get restCancelled => 'Stand by cancelled.';

  @override
  String get attendanceRestingTitle => 'On stand by today';

  @override
  String restedAt(String time) {
    return 'Marked at $time';
  }

  @override
  String get restOnlyWorkingDays =>
      'Stand by is only available on working days.';

  @override
  String get restOnLeaveToday => 'You are on leave today.';

  @override
  String get actionErrorRestedToday =>
      'Today is marked as stand by. Cancel it first to clock in.';

  @override
  String get actionErrorRestNotWorkingDay =>
      'Stand by can only be marked on working days.';

  @override
  String get actionErrorRestOnLeave => 'You are on leave today.';

  @override
  String get actionErrorAlreadyRested => 'Today is already marked as stand by.';

  @override
  String get actionErrorRestNotToday =>
      'Only today\'s stand by can be cancelled.';

  @override
  String get actionErrorAlreadyClockedIn =>
      'You have already clocked in today.';

  @override
  String get actionErrorAttendanceDayEnded =>
      'That attendance day is over. Clock in again for today.';

  @override
  String get actionErrorFeatureDisabled =>
      'This feature is turned off. The screen has been updated.';

  @override
  String get noFeaturesTitle => 'No features are turned on';

  @override
  String get noFeaturesBody =>
      'Ask the admin to turn on a feature. Pull down to refresh.';

  @override
  String get navSummary => 'Summary';

  @override
  String get navLeave => 'Leave';

  @override
  String get attendanceSummaryTitle => 'Attendance Summary';

  @override
  String get summaryPreviousMonth => 'Previous month';

  @override
  String get summaryNextMonth => 'Next month';

  @override
  String get summaryFilterAll => 'All';

  @override
  String get summaryFilterComplete => 'Complete';

  @override
  String get summaryFilterIncomplete => 'Incomplete';

  @override
  String get summaryEmpty => 'No attendance or leave this month.';

  @override
  String get summaryEmptyFiltered => 'Nothing matches this filter.';

  @override
  String get summaryStateOpen => 'Still clocked in';

  @override
  String get summaryStateIncomplete => 'No clock-out';

  @override
  String summaryWorked(String duration) {
    return 'Work $duration';
  }

  @override
  String summaryOvertime(String duration) {
    return 'Overtime $duration';
  }

  @override
  String get summaryWeekend => 'Weekend';

  @override
  String summaryOnLeave(String type) {
    return 'On leave: $type';
  }

  @override
  String get summaryOffline => 'Recorded offline';

  @override
  String get leaveTitle => 'Leave';

  @override
  String get leaveTabRequest => 'Leave Request';

  @override
  String get leaveTabMine => 'My Leave';

  @override
  String get leaveTypeLabel => 'Leave type';

  @override
  String get leaveTypeRequired => 'Choose a leave type.';

  @override
  String get leaveStartLabel => 'Start date';

  @override
  String get leaveEndLabel => 'End date';

  @override
  String get leaveDateRequired => 'Choose a date.';

  @override
  String leaveEarliestStart(String date) {
    return 'Can start from $date.';
  }

  @override
  String get leaveReasonLabel => 'Reason';

  @override
  String get leaveReasonHint => 'Write the reason for your leave';

  @override
  String get leaveReasonRequired => 'Write a reason.';

  @override
  String get leaveSubmit => 'Submit request';

  @override
  String get leaveSubmitted => 'Leave request submitted.';

  @override
  String leaveDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get leaveNoTypes => 'No leave types are available. Contact the admin.';

  @override
  String get myLeaveEmpty => 'You have no leave requests yet.';

  @override
  String get leaveStatusActive => 'Active';

  @override
  String get leaveStatusCancelled => 'Cancelled';

  @override
  String leaveCancelledBy(String name) {
    return 'Cancelled by $name';
  }

  @override
  String get leaveCancelledByYou => 'Cancelled by you';

  @override
  String leaveReasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get leaveCancelButton => 'Cancel leave';

  @override
  String get leaveCancelTitle => 'Cancel this leave?';

  @override
  String get leaveCancelBody => 'The director will be notified.';

  @override
  String get leaveCancelReasonLabel => 'Reason (optional)';

  @override
  String get leaveKeep => 'Keep leave';

  @override
  String get leaveCancelDone => 'Leave cancelled.';

  @override
  String get leaveCancelLocked =>
      'This leave has started, so it can no longer be cancelled here.';

  @override
  String get actionErrorReasonRequired => 'Write a reason.';

  @override
  String get actionErrorReasonTooLong =>
      'The reason is too long (max 500 characters).';

  @override
  String get actionErrorLeaveEndBeforeStart =>
      'The end date must be on or after the start date.';

  @override
  String get actionErrorLeaveTooLong =>
      'One request can cover at most 60 days.';

  @override
  String get actionErrorLeaveNoWorkingDays =>
      'The selected dates have no working days.';

  @override
  String get actionErrorLeaveStartTooEarly =>
      'This leave type can\'t start on that date.';

  @override
  String get actionErrorLeaveTooFarAhead =>
      'Leave can be requested at most one year ahead.';

  @override
  String get actionErrorLeaveTypeUnavailable =>
      'This leave type is no longer available.';

  @override
  String get actionErrorLeaveOverlap =>
      'You already have leave on those dates.';

  @override
  String get actionErrorLeaveAlreadyStarted =>
      'This leave has started and can no longer be cancelled.';

  @override
  String get summaryBreakdownTitle => 'Summary';

  @override
  String get summaryBreakdownShow => 'Show';

  @override
  String get summaryBreakdownHide => 'Hide';

  @override
  String get summaryGroupAttendance => 'Attendance';

  @override
  String get summaryGroupHours => 'Working hours';

  @override
  String get summaryGroupOvertime => 'Overtime';

  @override
  String get summaryGroupOverall => 'Overall';

  @override
  String get summaryGroupLeaveResting => 'Leave & stand by';

  @override
  String get summaryBucketRegular => 'Regular day';

  @override
  String get summaryBucketSaturday => 'Saturday';

  @override
  String get summaryBucketSundayHoliday => 'Sunday / public holiday';

  @override
  String get summaryOvertimeRegularSaturday =>
      'Overtime (regular day + Saturday)';

  @override
  String get summaryOvertimeTotal => 'Total overtime';

  @override
  String get summaryWorkedWithOvertime => 'Working hours + overtime';

  @override
  String get summaryLeave => 'Leave';

  @override
  String get summaryLeaveNote => 'Days of active leave this month';

  @override
  String get summaryResting => 'Stand by';

  @override
  String get summaryRestingNote =>
      'Marked stand by days, plus working days without attendance or leave up to yesterday';

  @override
  String get close => 'Close';

  @override
  String get leaveAttachmentLabel => 'Attachment';

  @override
  String get leaveAttachmentRequiredHint =>
      'Required for this leave type, e.g. a doctor\'s note. JPG, PNG or PDF, max 2 MB.';

  @override
  String get leaveAttachmentCamera => 'Take photo';

  @override
  String get leaveAttachmentFile => 'Choose file';

  @override
  String get leaveAttachmentRemove => 'Remove attachment';

  @override
  String get leaveAttachmentRequired => 'Add an attachment.';

  @override
  String get leaveAttachmentTooLarge => 'The file is larger than 2 MB.';

  @override
  String get leaveAttachmentUnsupported =>
      'Only JPG, PNG or PDF files are allowed.';

  @override
  String get leaveAttachmentPickFailed =>
      'Couldn\'t open the camera or files. Check the app permissions.';

  @override
  String get leaveAttachmentOpenFailed => 'Couldn\'t open the attachment.';

  @override
  String get actionErrorAttachmentUpload =>
      'Couldn\'t upload the attachment. Try again.';
}
