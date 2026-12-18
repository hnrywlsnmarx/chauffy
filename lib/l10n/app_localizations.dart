import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Chauffy'**
  String get appTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get signInSubtitle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @forgotPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Forgot password? '**
  String get forgotPasswordPrompt;

  /// No description provided for @contactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Contact admin.'**
  String get contactAdmin;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your internet connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email not confirmed yet. Contact admin.'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorUserBanned.
  ///
  /// In en, this message translates to:
  /// **'This account is blocked. Contact admin.'**
  String get authErrorUserBanned;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorRateLimited;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again shortly.'**
  String get authErrorUnknown;

  /// No description provided for @sessionLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your account'**
  String get sessionLoadFailedTitle;

  /// No description provided for @sessionLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get sessionLoadFailedBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out. Please try again.'**
  String get signOutFailed;

  /// No description provided for @inactiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Account not active'**
  String get inactiveTitle;

  /// No description provided for @inactiveBody.
  ///
  /// In en, this message translates to:
  /// **'Your account hasn\'t been activated or assigned a role yet. Contact admin to activate it.'**
  String get inactiveBody;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @shiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shiftTitle;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String greeting(String name);

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @accountMenu.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountMenu;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @roleDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get roleDirector;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @tripReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for pick up'**
  String get tripReadyTitle;

  /// No description provided for @tripReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Arrived when you reach the pickup point.'**
  String get tripReadyBody;

  /// No description provided for @arriveButton.
  ///
  /// In en, this message translates to:
  /// **'Arrived at pickup point'**
  String get arriveButton;

  /// No description provided for @arrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'At pickup point'**
  String get arrivedTitle;

  /// No description provided for @arrivedAt.
  ///
  /// In en, this message translates to:
  /// **'Arrived at {time}'**
  String arrivedAt(String time);

  /// No description provided for @arrivedBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Start trip once the director is in the car.'**
  String get arrivedBody;

  /// No description provided for @arrivalRecorded.
  ///
  /// In en, this message translates to:
  /// **'Arrival recorded at {time}. The director has been notified.'**
  String arrivalRecorded(String time);

  /// No description provided for @cancelArrivalButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel arrival'**
  String get cancelArrivalButton;

  /// No description provided for @cancelArrivalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this arrival?'**
  String get cancelArrivalConfirm;

  /// No description provided for @arrivalCancelled.
  ///
  /// In en, this message translates to:
  /// **'Arrival cancelled.'**
  String get arrivalCancelled;

  /// No description provided for @startTripButton.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get startTripButton;

  /// No description provided for @tripOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'On trip'**
  String get tripOpenTitle;

  /// No description provided for @tripStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Started at {time}'**
  String tripStartedAt(String time);

  /// No description provided for @tripElapsed.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String tripElapsed(int hours, int minutes);

  /// No description provided for @dropOffButton.
  ///
  /// In en, this message translates to:
  /// **'Drop off'**
  String get dropOffButton;

  /// No description provided for @dropOffConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'End this trip?'**
  String get dropOffConfirmTitle;

  /// No description provided for @dropOffConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Make sure the director has arrived.'**
  String get dropOffConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get confirmYes;

  /// No description provided for @gettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting location…'**
  String get gettingLocation;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @tripStartRecorded.
  ///
  /// In en, this message translates to:
  /// **'Trip started at {time}.'**
  String tripStartRecorded(String time);

  /// No description provided for @dropOffRecorded.
  ///
  /// In en, this message translates to:
  /// **'Drop off recorded at {time}.'**
  String dropOffRecorded(String time);

  /// No description provided for @recordedWithoutLocation.
  ///
  /// In en, this message translates to:
  /// **'Location was not available.'**
  String get recordedWithoutLocation;

  /// No description provided for @pickupRequestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup requested'**
  String get pickupRequestedTitle;

  /// No description provided for @requestedAt.
  ///
  /// In en, this message translates to:
  /// **'Requested at {time}'**
  String requestedAt(String time);

  /// No description provided for @requestPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Need a pickup?'**
  String get requestPickupTitle;

  /// No description provided for @requestPickupBody.
  ///
  /// In en, this message translates to:
  /// **'The driver will be notified right away.'**
  String get requestPickupBody;

  /// No description provided for @requestPickupButton.
  ///
  /// In en, this message translates to:
  /// **'Request pickup'**
  String get requestPickupButton;

  /// No description provided for @requestNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional), e.g. pickup point'**
  String get requestNoteHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @pickupPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the driver.'**
  String get pickupPendingBody;

  /// No description provided for @driverArrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your driver has arrived'**
  String get driverArrivedTitle;

  /// No description provided for @driverArrivedBody.
  ///
  /// In en, this message translates to:
  /// **'The driver is waiting at the pickup point.'**
  String get driverArrivedBody;

  /// No description provided for @cancelRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequestButton;

  /// No description provided for @cancelRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this pickup request?'**
  String get cancelRequestConfirm;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Pickup request sent.'**
  String get requestSent;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Pickup request cancelled.'**
  String get requestCancelled;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data.'**
  String get loadFailed;

  /// No description provided for @summaryComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Daily summary is coming soon.'**
  String get summaryComingSoon;

  /// No description provided for @actionErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your internet connection and try again.'**
  String get actionErrorNetwork;

  /// No description provided for @actionErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to do this.'**
  String get actionErrorNotAllowed;

  /// No description provided for @actionErrorOpenTripExists.
  ///
  /// In en, this message translates to:
  /// **'A trip is already in progress.'**
  String get actionErrorOpenTripExists;

  /// No description provided for @actionErrorOverlap.
  ///
  /// In en, this message translates to:
  /// **'This time overlaps another trip.'**
  String get actionErrorOverlap;

  /// No description provided for @actionErrorTripTooLong.
  ///
  /// In en, this message translates to:
  /// **'This trip is too long to close. Ask admin to correct it.'**
  String get actionErrorTripTooLong;

  /// No description provided for @actionErrorTripFlagged.
  ///
  /// In en, this message translates to:
  /// **'This trip was marked incomplete.'**
  String get actionErrorTripFlagged;

  /// No description provided for @actionErrorAlreadyRequested.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending pickup request.'**
  String get actionErrorAlreadyRequested;

  /// No description provided for @actionErrorRequestClosed.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer pending.'**
  String get actionErrorRequestClosed;

  /// No description provided for @actionErrorArrivalClosed.
  ///
  /// In en, this message translates to:
  /// **'This arrival is no longer active.'**
  String get actionErrorArrivalClosed;

  /// No description provided for @actionErrorNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Note is too long (max 500 characters).'**
  String get actionErrorNoteTooLong;

  /// No description provided for @actionErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get actionErrorUnknown;

  /// No description provided for @navTripLog.
  ///
  /// In en, this message translates to:
  /// **'Trip Log'**
  String get navTripLog;

  /// No description provided for @navAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// No description provided for @attendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceTitle;

  /// No description provided for @clockInButton.
  ///
  /// In en, this message translates to:
  /// **'Clock In'**
  String get clockInButton;

  /// No description provided for @clockOutButton.
  ///
  /// In en, this message translates to:
  /// **'Clock Out'**
  String get clockOutButton;

  /// No description provided for @attendanceReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Not clocked in yet'**
  String get attendanceReadyTitle;

  /// No description provided for @attendanceReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the button when you start work today.'**
  String get attendanceReadyBody;

  /// No description provided for @attendanceOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'You are clocked in'**
  String get attendanceOpenTitle;

  /// No description provided for @attendanceDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get attendanceDoneTitle;

  /// No description provided for @attendanceDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get attendanceDoneLabel;

  /// No description provided for @clockedInAt.
  ///
  /// In en, this message translates to:
  /// **'Clocked in at {time}'**
  String clockedInAt(String time);

  /// No description provided for @clockedOutAt.
  ///
  /// In en, this message translates to:
  /// **'Clocked out at {time}'**
  String clockedOutAt(String time);

  /// No description provided for @clockInRecorded.
  ///
  /// In en, this message translates to:
  /// **'Clocked in at {time}.'**
  String clockInRecorded(String time);

  /// No description provided for @clockOutRecorded.
  ///
  /// In en, this message translates to:
  /// **'Clocked out at {time}.'**
  String clockOutRecorded(String time);

  /// No description provided for @clockOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clock out now?'**
  String get clockOutConfirmTitle;

  /// No description provided for @clockOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can clock in only once a day.'**
  String get clockOutConfirmBody;

  /// No description provided for @clockInConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clock in now?'**
  String get clockInConfirmTitle;

  /// No description provided for @clockInConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your start time will be recorded now.'**
  String get clockInConfirmBody;

  /// No description provided for @restButton.
  ///
  /// In en, this message translates to:
  /// **'Stand by'**
  String get restButton;

  /// No description provided for @cancelRestButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel stand by'**
  String get cancelRestButton;

  /// No description provided for @restConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark today as stand by?'**
  String get restConfirmTitle;

  /// No description provided for @restConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You cannot clock in today unless you cancel it. The director will be notified.'**
  String get restConfirmBody;

  /// No description provided for @cancelRestConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel today\'s stand by?'**
  String get cancelRestConfirmTitle;

  /// No description provided for @cancelRestConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can clock in after cancelling. The director will be notified.'**
  String get cancelRestConfirmBody;

  /// No description provided for @restRecorded.
  ///
  /// In en, this message translates to:
  /// **'Today is marked as stand by.'**
  String get restRecorded;

  /// No description provided for @restCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stand by cancelled.'**
  String get restCancelled;

  /// No description provided for @attendanceRestingTitle.
  ///
  /// In en, this message translates to:
  /// **'On stand by today'**
  String get attendanceRestingTitle;

  /// No description provided for @restedAt.
  ///
  /// In en, this message translates to:
  /// **'Marked at {time}'**
  String restedAt(String time);

  /// No description provided for @restOnlyWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'Stand by is only available on working days.'**
  String get restOnlyWorkingDays;

  /// No description provided for @restOnLeaveToday.
  ///
  /// In en, this message translates to:
  /// **'You are on leave today.'**
  String get restOnLeaveToday;

  /// No description provided for @actionErrorRestedToday.
  ///
  /// In en, this message translates to:
  /// **'Today is marked as stand by. Cancel it first to clock in.'**
  String get actionErrorRestedToday;

  /// No description provided for @actionErrorRestNotWorkingDay.
  ///
  /// In en, this message translates to:
  /// **'Stand by can only be marked on working days.'**
  String get actionErrorRestNotWorkingDay;

  /// No description provided for @actionErrorRestOnLeave.
  ///
  /// In en, this message translates to:
  /// **'You are on leave today.'**
  String get actionErrorRestOnLeave;

  /// No description provided for @actionErrorAlreadyRested.
  ///
  /// In en, this message translates to:
  /// **'Today is already marked as stand by.'**
  String get actionErrorAlreadyRested;

  /// No description provided for @actionErrorRestNotToday.
  ///
  /// In en, this message translates to:
  /// **'Only today\'s stand by can be cancelled.'**
  String get actionErrorRestNotToday;

  /// No description provided for @actionErrorAlreadyClockedIn.
  ///
  /// In en, this message translates to:
  /// **'You have already clocked in today.'**
  String get actionErrorAlreadyClockedIn;

  /// No description provided for @actionErrorAttendanceDayEnded.
  ///
  /// In en, this message translates to:
  /// **'That attendance day is over. Clock in again for today.'**
  String get actionErrorAttendanceDayEnded;

  /// No description provided for @actionErrorFeatureDisabled.
  ///
  /// In en, this message translates to:
  /// **'This feature is turned off. The screen has been updated.'**
  String get actionErrorFeatureDisabled;

  /// No description provided for @noFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'No features are turned on'**
  String get noFeaturesTitle;

  /// No description provided for @noFeaturesBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the admin to turn on a feature. Pull down to refresh.'**
  String get noFeaturesBody;

  /// No description provided for @navSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get navSummary;

  /// No description provided for @navLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get navLeave;

  /// No description provided for @attendanceSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance Summary'**
  String get attendanceSummaryTitle;

  /// No description provided for @summaryPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get summaryPreviousMonth;

  /// No description provided for @summaryNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get summaryNextMonth;

  /// No description provided for @summaryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get summaryFilterAll;

  /// No description provided for @summaryFilterComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get summaryFilterComplete;

  /// No description provided for @summaryFilterIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get summaryFilterIncomplete;

  /// No description provided for @summaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attendance or leave this month.'**
  String get summaryEmpty;

  /// No description provided for @summaryEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this filter.'**
  String get summaryEmptyFiltered;

  /// No description provided for @summaryStateOpen.
  ///
  /// In en, this message translates to:
  /// **'Still clocked in'**
  String get summaryStateOpen;

  /// No description provided for @summaryStateIncomplete.
  ///
  /// In en, this message translates to:
  /// **'No clock-out'**
  String get summaryStateIncomplete;

  /// No description provided for @summaryWorked.
  ///
  /// In en, this message translates to:
  /// **'Work {duration}'**
  String summaryWorked(String duration);

  /// No description provided for @summaryOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime {duration}'**
  String summaryOvertime(String duration);

  /// No description provided for @summaryWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get summaryWeekend;

  /// No description provided for @summaryOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave: {type}'**
  String summaryOnLeave(String type);

  /// No description provided for @summaryOffline.
  ///
  /// In en, this message translates to:
  /// **'Recorded offline'**
  String get summaryOffline;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveTitle;

  /// No description provided for @leaveTabRequest.
  ///
  /// In en, this message translates to:
  /// **'Leave Request'**
  String get leaveTabRequest;

  /// No description provided for @leaveTabMine.
  ///
  /// In en, this message translates to:
  /// **'My Leave'**
  String get leaveTabMine;

  /// No description provided for @leaveTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Leave type'**
  String get leaveTypeLabel;

  /// No description provided for @leaveTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a leave type.'**
  String get leaveTypeRequired;

  /// No description provided for @leaveStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get leaveStartLabel;

  /// No description provided for @leaveEndLabel.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get leaveEndLabel;

  /// No description provided for @leaveDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a date.'**
  String get leaveDateRequired;

  /// No description provided for @leaveEarliestStart.
  ///
  /// In en, this message translates to:
  /// **'Can start from {date}.'**
  String leaveEarliestStart(String date);

  /// No description provided for @leaveReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get leaveReasonLabel;

  /// No description provided for @leaveReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Write the reason for your leave'**
  String get leaveReasonHint;

  /// No description provided for @leaveReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a reason.'**
  String get leaveReasonRequired;

  /// No description provided for @leaveSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get leaveSubmit;

  /// No description provided for @leaveSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Leave request submitted.'**
  String get leaveSubmitted;

  /// No description provided for @leaveDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String leaveDayCount(int count);

  /// No description provided for @leaveNoTypes.
  ///
  /// In en, this message translates to:
  /// **'No leave types are available. Contact the admin.'**
  String get leaveNoTypes;

  /// No description provided for @myLeaveEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no leave requests yet.'**
  String get myLeaveEmpty;

  /// No description provided for @leaveStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get leaveStatusActive;

  /// No description provided for @leaveStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get leaveStatusCancelled;

  /// No description provided for @leaveCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {name}'**
  String leaveCancelledBy(String name);

  /// No description provided for @leaveCancelledByYou.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by you'**
  String get leaveCancelledByYou;

  /// No description provided for @leaveReasonLine.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String leaveReasonLine(String reason);

  /// No description provided for @leaveCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel leave'**
  String get leaveCancelButton;

  /// No description provided for @leaveCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this leave?'**
  String get leaveCancelTitle;

  /// No description provided for @leaveCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The director will be notified.'**
  String get leaveCancelBody;

  /// No description provided for @leaveCancelReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get leaveCancelReasonLabel;

  /// No description provided for @leaveKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep leave'**
  String get leaveKeep;

  /// No description provided for @leaveCancelDone.
  ///
  /// In en, this message translates to:
  /// **'Leave cancelled.'**
  String get leaveCancelDone;

  /// No description provided for @leaveCancelLocked.
  ///
  /// In en, this message translates to:
  /// **'This leave has started, so it can no longer be cancelled here.'**
  String get leaveCancelLocked;

  /// No description provided for @actionErrorReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a reason.'**
  String get actionErrorReasonRequired;

  /// No description provided for @actionErrorReasonTooLong.
  ///
  /// In en, this message translates to:
  /// **'The reason is too long (max 500 characters).'**
  String get actionErrorReasonTooLong;

  /// No description provided for @actionErrorLeaveEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date must be on or after the start date.'**
  String get actionErrorLeaveEndBeforeStart;

  /// No description provided for @actionErrorLeaveTooLong.
  ///
  /// In en, this message translates to:
  /// **'One request can cover at most 60 days.'**
  String get actionErrorLeaveTooLong;

  /// No description provided for @actionErrorLeaveNoWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'The selected dates have no working days.'**
  String get actionErrorLeaveNoWorkingDays;

  /// No description provided for @actionErrorLeaveStartTooEarly.
  ///
  /// In en, this message translates to:
  /// **'This leave type can\'t start on that date.'**
  String get actionErrorLeaveStartTooEarly;

  /// No description provided for @actionErrorLeaveTooFarAhead.
  ///
  /// In en, this message translates to:
  /// **'Leave can be requested at most one year ahead.'**
  String get actionErrorLeaveTooFarAhead;

  /// No description provided for @actionErrorLeaveTypeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This leave type is no longer available.'**
  String get actionErrorLeaveTypeUnavailable;

  /// No description provided for @actionErrorLeaveOverlap.
  ///
  /// In en, this message translates to:
  /// **'You already have leave on those dates.'**
  String get actionErrorLeaveOverlap;

  /// No description provided for @actionErrorLeaveAlreadyStarted.
  ///
  /// In en, this message translates to:
  /// **'This leave has started and can no longer be cancelled.'**
  String get actionErrorLeaveAlreadyStarted;

  /// No description provided for @summaryBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryBreakdownTitle;

  /// No description provided for @summaryBreakdownShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get summaryBreakdownShow;

  /// No description provided for @summaryBreakdownHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get summaryBreakdownHide;

  /// No description provided for @summaryGroupAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get summaryGroupAttendance;

  /// No description provided for @summaryGroupHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get summaryGroupHours;

  /// No description provided for @summaryGroupOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get summaryGroupOvertime;

  /// No description provided for @summaryGroupOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get summaryGroupOverall;

  /// No description provided for @summaryGroupLeaveResting.
  ///
  /// In en, this message translates to:
  /// **'Leave & stand by'**
  String get summaryGroupLeaveResting;

  /// No description provided for @summaryBucketRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular day'**
  String get summaryBucketRegular;

  /// No description provided for @summaryBucketSaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get summaryBucketSaturday;

  /// No description provided for @summaryBucketSundayHoliday.
  ///
  /// In en, this message translates to:
  /// **'Sunday / public holiday'**
  String get summaryBucketSundayHoliday;

  /// No description provided for @summaryOvertimeRegularSaturday.
  ///
  /// In en, this message translates to:
  /// **'Overtime (regular day + Saturday)'**
  String get summaryOvertimeRegularSaturday;

  /// No description provided for @summaryOvertimeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total overtime'**
  String get summaryOvertimeTotal;

  /// No description provided for @summaryWorkedWithOvertime.
  ///
  /// In en, this message translates to:
  /// **'Working hours + overtime'**
  String get summaryWorkedWithOvertime;

  /// No description provided for @summaryLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get summaryLeave;

  /// No description provided for @summaryLeaveNote.
  ///
  /// In en, this message translates to:
  /// **'Days of active leave this month'**
  String get summaryLeaveNote;

  /// No description provided for @summaryResting.
  ///
  /// In en, this message translates to:
  /// **'Stand by'**
  String get summaryResting;

  /// No description provided for @summaryRestingNote.
  ///
  /// In en, this message translates to:
  /// **'Marked stand by days, plus working days without attendance or leave up to yesterday'**
  String get summaryRestingNote;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @leaveAttachmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get leaveAttachmentLabel;

  /// No description provided for @leaveAttachmentRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Required for this leave type, e.g. a doctor\'s note. JPG, PNG or PDF, max 2 MB.'**
  String get leaveAttachmentRequiredHint;

  /// No description provided for @leaveAttachmentCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get leaveAttachmentCamera;

  /// No description provided for @leaveAttachmentFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get leaveAttachmentFile;

  /// No description provided for @leaveAttachmentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get leaveAttachmentRemove;

  /// No description provided for @leaveAttachmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Add an attachment.'**
  String get leaveAttachmentRequired;

  /// No description provided for @leaveAttachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 2 MB.'**
  String get leaveAttachmentTooLarge;

  /// No description provided for @leaveAttachmentUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG or PDF files are allowed.'**
  String get leaveAttachmentUnsupported;

  /// No description provided for @leaveAttachmentPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera or files. Check the app permissions.'**
  String get leaveAttachmentPickFailed;

  /// No description provided for @leaveAttachmentOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the attachment.'**
  String get leaveAttachmentOpenFailed;

  /// No description provided for @actionErrorAttachmentUpload.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the attachment. Try again.'**
  String get actionErrorAttachmentUpload;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
