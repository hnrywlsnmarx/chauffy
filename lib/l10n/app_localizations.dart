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
  /// **'Ask the admin to turn on Attendance or Trip Log. Pull down to refresh.'**
  String get noFeaturesBody;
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
