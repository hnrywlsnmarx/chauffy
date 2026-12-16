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
      'Ask the admin to turn on Attendance or Trip Log. Pull down to refresh.';
}
