import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('ko'),
    Locale('pt'),
  ];

  /// Application title, shown in the app switcher
  ///
  /// In en, this message translates to:
  /// **'Mana'**
  String get appTitle;

  /// Title of the language selection sheet
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Option to clear the explicit language choice and follow the device setting
  ///
  /// In en, this message translates to:
  /// **'Use device language'**
  String get languageSystem;

  /// Generic cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Generic save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Generic confirm button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// Generic delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Generic edit button
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Generic add button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// Wizard next-step button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// Wizard previous-step button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionPrevious;

  /// Retry after an error
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// Close a screen or dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Sign the user out
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get actionLogout;

  /// Loading indicator label
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonError;

  /// Marks a required field
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// Marks an optional field
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// Title of the pre-assignment setup screen (F2)
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get setupTitle;

  /// Setup tab: room configuration
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get setupTabRooms;

  /// Setup tab: Bible study group configuration
  ///
  /// In en, this message translates to:
  /// **'Bible study groups'**
  String get setupTabGroups;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Conference registration system'**
  String get appTagline;

  /// No description provided for @authSignInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authSignInGoogle;

  /// No description provided for @authSignInDev.
  ///
  /// In en, this message translates to:
  /// **'Test login (dev@test.com)'**
  String get authSignInDev;

  /// No description provided for @authTermsNotice.
  ///
  /// In en, this message translates to:
  /// **'By signing in, you agree to the Terms of Service.'**
  String get authTermsNotice;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed: {error}'**
  String authGoogleFailed(String error);

  /// No description provided for @authSignInApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get authSignInApple;

  /// No description provided for @authAppleFailed.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in failed: {error}'**
  String authAppleFailed(String error);

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your account and all your conference registrations, payment records, companions, room and group assignments and contact card will be deleted. This cannot be undone.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleteDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeleteDone;

  /// No description provided for @accountDeleteBlockedOwner.
  ///
  /// In en, this message translates to:
  /// **'You created a conference, so this account cannot be deleted. Delete the conference first or contact the organizers.'**
  String get accountDeleteBlockedOwner;

  /// No description provided for @authDevFailed.
  ///
  /// In en, this message translates to:
  /// **'Test login failed: {error}'**
  String authDevFailed(String error);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile setup'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the basic information used for registration.\nYou only need to do this once.'**
  String get profileSubtitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your real name'**
  String get profileNameHint;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get profileNameRequired;

  /// No description provided for @profileAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age *'**
  String get profileAgeLabel;

  /// No description provided for @profileAgeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 28'**
  String get profileAgeHint;

  /// No description provided for @profileAgeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid age'**
  String get profileAgeInvalid;

  /// No description provided for @profileRegionLabel.
  ///
  /// In en, this message translates to:
  /// **'Country of residence *'**
  String get profileRegionLabel;

  /// No description provided for @profileRegionHint.
  ///
  /// In en, this message translates to:
  /// **'Search and select a country'**
  String get profileRegionHint;

  /// No description provided for @profileRegionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your country'**
  String get profileRegionRequired;

  /// No description provided for @profileSaveStart.
  ///
  /// In en, this message translates to:
  /// **'Save and start'**
  String get profileSaveStart;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String profileSaveFailed(String error);

  /// No description provided for @homeLogoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Do you want to log out?\nYou can sign in with a different account.'**
  String get homeLogoutConfirmBody;

  /// No description provided for @homeDirectorMode.
  ///
  /// In en, this message translates to:
  /// **'Director mode'**
  String get homeDirectorMode;

  /// No description provided for @homeManageMenu.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get homeManageMenu;

  /// No description provided for @homeCreateProgram.
  ///
  /// In en, this message translates to:
  /// **'Create program'**
  String get homeCreateProgram;

  /// No description provided for @homeCreateProgramSub.
  ///
  /// In en, this message translates to:
  /// **'Generate a UUID and configure a program'**
  String get homeCreateProgramSub;

  /// No description provided for @homeProgramList.
  ///
  /// In en, this message translates to:
  /// **'My programs'**
  String get homeProgramList;

  /// No description provided for @homeProgramListDirectorSub.
  ///
  /// In en, this message translates to:
  /// **'Manage programs you created'**
  String get homeProgramListDirectorSub;

  /// No description provided for @homeProgramListAdminSub.
  ///
  /// In en, this message translates to:
  /// **'Manage your assigned programs'**
  String get homeProgramListAdminSub;

  /// No description provided for @homeAssignAdmins.
  ///
  /// In en, this message translates to:
  /// **'Assign admins'**
  String get homeAssignAdmins;

  /// No description provided for @homeAssignAdminsSub.
  ///
  /// In en, this message translates to:
  /// **'Designate an admin per program'**
  String get homeAssignAdminsSub;

  /// No description provided for @homeDirectorInfo.
  ///
  /// In en, this message translates to:
  /// **'A director manages all programs and can assign admins.'**
  String get homeDirectorInfo;

  /// No description provided for @homeAdminMode.
  ///
  /// In en, this message translates to:
  /// **'Admin mode'**
  String get homeAdminMode;

  /// No description provided for @homeAdminInfo.
  ///
  /// In en, this message translates to:
  /// **'After creating a program, share its UUID with participants.'**
  String get homeAdminInfo;

  /// No description provided for @homeJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a program'**
  String get homeJoinTitle;

  /// No description provided for @homeJoinSub.
  ///
  /// In en, this message translates to:
  /// **'Enter the UUID your leader gave you to join a program.'**
  String get homeJoinSub;

  /// No description provided for @homeUuidLabel.
  ///
  /// In en, this message translates to:
  /// **'Program UUID'**
  String get homeUuidLabel;

  /// No description provided for @homeJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get homeJoinButton;

  /// No description provided for @homeRecentPrograms.
  ///
  /// In en, this message translates to:
  /// **'Recently joined'**
  String get homeRecentPrograms;

  /// No description provided for @homeRemoveFromList.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get homeRemoveFromList;

  /// No description provided for @homeBecomeLeader.
  ///
  /// In en, this message translates to:
  /// **'Are you a leader? Switch to leader mode'**
  String get homeBecomeLeader;

  /// No description provided for @homeLeaderCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapter leader check'**
  String get homeLeaderCheckTitle;

  /// No description provided for @homeLeaderCheckBody.
  ///
  /// In en, this message translates to:
  /// **'The email you signed in with ({email}) is registered as the leader of this chapter:'**
  String homeLeaderCheckBody(String email);

  /// No description provided for @homeLeaderContinent.
  ///
  /// In en, this message translates to:
  /// **'Continent: {value}'**
  String homeLeaderContinent(String value);

  /// No description provided for @homeLeaderNation.
  ///
  /// In en, this message translates to:
  /// **'Country: {value}'**
  String homeLeaderNation(String value);

  /// No description provided for @homeLeaderChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter: {value}'**
  String homeLeaderChapter(String value);

  /// No description provided for @homeLeaderCheckPrompt.
  ///
  /// In en, this message translates to:
  /// **'Would you like to register as a chapter leader?'**
  String get homeLeaderCheckPrompt;

  /// No description provided for @homeLeaderDeclineParticipant.
  ///
  /// In en, this message translates to:
  /// **'No, continue as participant'**
  String get homeLeaderDeclineParticipant;

  /// No description provided for @homeLeaderConfirmRegister.
  ///
  /// In en, this message translates to:
  /// **'Yes, register as leader'**
  String get homeLeaderConfirmRegister;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// No description provided for @commonErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String commonErrorDetail(String error);

  /// No description provided for @sectionDisabled.
  ///
  /// In en, this message translates to:
  /// **'This section is disabled'**
  String get sectionDisabled;

  /// No description provided for @flightSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Flight input skipped'**
  String get flightSkipTitle;

  /// No description provided for @flightSkipBody.
  ///
  /// In en, this message translates to:
  /// **'You live in the host country, so {dir} flight input is skipped. If you are flying, add it below.'**
  String flightSkipBody(String dir);

  /// No description provided for @flightSkipAdd.
  ///
  /// In en, this message translates to:
  /// **'Add flight info'**
  String get flightSkipAdd;

  /// No description provided for @flightSkipCollapse.
  ///
  /// In en, this message translates to:
  /// **'Skip flight'**
  String get flightSkipCollapse;

  /// No description provided for @regTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get regTitle;

  /// No description provided for @regInvalidProgram.
  ///
  /// In en, this message translates to:
  /// **'Invalid program UUID'**
  String get regInvalidProgram;

  /// No description provided for @regScheduleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Program schedule'**
  String get regScheduleTooltip;

  /// No description provided for @regSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get regSaveDraft;

  /// No description provided for @regReviewSummary.
  ///
  /// In en, this message translates to:
  /// **'Review summary'**
  String get regReviewSummary;

  /// No description provided for @regStepPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal info'**
  String get regStepPersonal;

  /// No description provided for @regStepArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival flight'**
  String get regStepArrival;

  /// No description provided for @regStepDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure flight'**
  String get regStepDeparture;

  /// No description provided for @regStepFood.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get regStepFood;

  /// No description provided for @regStepOptions.
  ///
  /// In en, this message translates to:
  /// **'Tours / options'**
  String get regStepOptions;

  /// No description provided for @regStepRoommate.
  ///
  /// In en, this message translates to:
  /// **'Roommate'**
  String get regStepRoommate;

  /// No description provided for @regStepVolunteer.
  ///
  /// In en, this message translates to:
  /// **'Volunteering'**
  String get regStepVolunteer;

  /// No description provided for @roommateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is there someone you\'d like to room with?'**
  String get roommateQuestion;

  /// No description provided for @roommateHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the name (Bible name or real name) of the person you\'d like to room with.\nWe\'ll do our best to accommodate it.'**
  String get roommateHelp;

  /// No description provided for @roommateFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Roommate preference (optional)'**
  String get roommateFieldLabel;

  /// No description provided for @roommateFieldHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Peter, John (same room)\nor enter \"None\"'**
  String get roommateFieldHint;

  /// No description provided for @roommateNotice.
  ///
  /// In en, this message translates to:
  /// **'Roommate assignments may be adjusted at the leader\'s discretion.'**
  String get roommateNotice;

  /// No description provided for @optionsNone.
  ///
  /// In en, this message translates to:
  /// **'This program has no special options'**
  String get optionsNone;

  /// No description provided for @optionsSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select the programs you\'ll join (multiple allowed)'**
  String get optionsSelectPrompt;

  /// No description provided for @optionsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get optionsFree;

  /// No description provided for @optionsSelectedTotal.
  ///
  /// In en, this message translates to:
  /// **'Selected options total'**
  String get optionsSelectedTotal;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @regContinent.
  ///
  /// In en, this message translates to:
  /// **'Continent *'**
  String get regContinent;

  /// No description provided for @regContinentHint.
  ///
  /// In en, this message translates to:
  /// **'Select a continent'**
  String get regContinentHint;

  /// No description provided for @regNation.
  ///
  /// In en, this message translates to:
  /// **'Country *'**
  String get regNation;

  /// No description provided for @regNationHint.
  ///
  /// In en, this message translates to:
  /// **'Select a country'**
  String get regNationHint;

  /// No description provided for @regNationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Select a continent first'**
  String get regNationDisabled;

  /// No description provided for @regChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter *'**
  String get regChapter;

  /// No description provided for @regChapterHint.
  ///
  /// In en, this message translates to:
  /// **'Select a chapter'**
  String get regChapterHint;

  /// No description provided for @regChapterNoneHint.
  ///
  /// In en, this message translates to:
  /// **'No chapters are registered for this country. Please enter it manually below.'**
  String get regChapterNoneHint;

  /// No description provided for @regChapterManualHint.
  ///
  /// In en, this message translates to:
  /// **'If not listed, enter it manually below'**
  String get regChapterManualHint;

  /// No description provided for @regBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch name *'**
  String get regBranch;

  /// No description provided for @regBranchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tokyo, Chicago'**
  String get regBranchHint;

  /// No description provided for @regRealName.
  ///
  /// In en, this message translates to:
  /// **'Real name *'**
  String get regRealName;

  /// No description provided for @regBibleName.
  ///
  /// In en, this message translates to:
  /// **'Bible name'**
  String get regBibleName;

  /// No description provided for @regBibleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Peter, Mary'**
  String get regBibleNameHint;

  /// No description provided for @regGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get regGender;

  /// No description provided for @regAge.
  ///
  /// In en, this message translates to:
  /// **'Age *'**
  String get regAge;

  /// No description provided for @foodMedicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical conditions'**
  String get foodMedicalTitle;

  /// No description provided for @foodMedicalHint.
  ///
  /// In en, this message translates to:
  /// **'Enter any conditions such as diabetes, hypertension, allergies (leave blank if none)'**
  String get foodMedicalHint;

  /// No description provided for @foodRestrictionTitle.
  ///
  /// In en, this message translates to:
  /// **'Foods you cannot eat'**
  String get foodRestrictionTitle;

  /// No description provided for @foodRestrictionHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose below or enter your own'**
  String get foodRestrictionHelp;

  /// No description provided for @foodRestrictionInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter foods you cannot eat'**
  String get foodRestrictionInputHint;

  /// No description provided for @foodVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get foodVegetarian;

  /// No description provided for @foodVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get foodVegan;

  /// No description provided for @foodHalal.
  ///
  /// In en, this message translates to:
  /// **'Halal'**
  String get foodHalal;

  /// No description provided for @foodKosher.
  ///
  /// In en, this message translates to:
  /// **'Kosher'**
  String get foodKosher;

  /// No description provided for @foodGluten.
  ///
  /// In en, this message translates to:
  /// **'Gluten intolerance'**
  String get foodGluten;

  /// No description provided for @foodPeanut.
  ///
  /// In en, this message translates to:
  /// **'Peanut allergy'**
  String get foodPeanut;

  /// No description provided for @foodDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy allergy'**
  String get foodDairy;

  /// No description provided for @foodSeafood.
  ///
  /// In en, this message translates to:
  /// **'Seafood allergy'**
  String get foodSeafood;

  /// No description provided for @foodNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get foodNone;

  /// No description provided for @foodBreakfastTitle.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get foodBreakfastTitle;

  /// No description provided for @foodSkipBreakfast.
  ///
  /// In en, this message translates to:
  /// **'I usually skip breakfast'**
  String get foodSkipBreakfast;

  /// No description provided for @foodSkipBreakfastSub.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate meal headcount'**
  String get foodSkipBreakfastSub;

  /// No description provided for @flightArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get flightArrival;

  /// No description provided for @flightDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get flightDeparture;

  /// No description provided for @flightInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'{dir} flight info'**
  String flightInfoTitle(String dir);

  /// No description provided for @flightDateLabel.
  ///
  /// In en, this message translates to:
  /// **'{dir} date *'**
  String flightDateLabel(String dir);

  /// No description provided for @flightAirportLabel.
  ///
  /// In en, this message translates to:
  /// **'{dir} airport'**
  String flightAirportLabel(String dir);

  /// No description provided for @flightTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'{dir} scheduled time'**
  String flightTimeLabel(String dir);

  /// No description provided for @flightPickDate.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get flightPickDate;

  /// No description provided for @flightPickTime.
  ///
  /// In en, this message translates to:
  /// **'Select the time (local time at the airport)'**
  String get flightPickTime;

  /// No description provided for @flightNumber.
  ///
  /// In en, this message translates to:
  /// **'Flight number'**
  String get flightNumber;

  /// No description provided for @flightNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. KE123, OZ456'**
  String get flightNumberHint;

  /// No description provided for @flightAutoSearch.
  ///
  /// In en, this message translates to:
  /// **'Look up flight automatically'**
  String get flightAutoSearch;

  /// No description provided for @flightNotFound.
  ///
  /// In en, this message translates to:
  /// **'Flight information not found. Please enter it manually.'**
  String get flightNotFound;

  /// No description provided for @flightStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {value}'**
  String flightStatus(String value);

  /// No description provided for @flightAutoFillHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled when you search by flight number'**
  String get flightAutoFillHint;

  /// No description provided for @volQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can you help with the program?'**
  String get volQuestion;

  /// No description provided for @volHelp.
  ///
  /// In en, this message translates to:
  /// **'Select all that apply. (Optional)'**
  String get volHelp;

  /// No description provided for @volOtherLabel.
  ///
  /// In en, this message translates to:
  /// **'Other ways you can help (optional)'**
  String get volOtherLabel;

  /// No description provided for @volOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Write any talents or resources not listed above'**
  String get volOtherHint;

  /// No description provided for @volPiano.
  ///
  /// In en, this message translates to:
  /// **'Piano'**
  String get volPiano;

  /// No description provided for @volGuitar.
  ///
  /// In en, this message translates to:
  /// **'Guitar'**
  String get volGuitar;

  /// No description provided for @volBass.
  ///
  /// In en, this message translates to:
  /// **'Bass'**
  String get volBass;

  /// No description provided for @volDrums.
  ///
  /// In en, this message translates to:
  /// **'Drums'**
  String get volDrums;

  /// No description provided for @volViolin.
  ///
  /// In en, this message translates to:
  /// **'Violin'**
  String get volViolin;

  /// No description provided for @volWorshipLead.
  ///
  /// In en, this message translates to:
  /// **'Worship leading'**
  String get volWorshipLead;

  /// No description provided for @volVocals.
  ///
  /// In en, this message translates to:
  /// **'Vocals'**
  String get volVocals;

  /// No description provided for @volTranslation.
  ///
  /// In en, this message translates to:
  /// **'Interpretation/Translation'**
  String get volTranslation;

  /// No description provided for @volPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photo/Video'**
  String get volPhotography;

  /// No description provided for @volSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get volSound;

  /// No description provided for @volDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get volDesign;

  /// No description provided for @volIt.
  ///
  /// In en, this message translates to:
  /// **'IT/Tech'**
  String get volIt;

  /// No description provided for @volChildcare.
  ///
  /// In en, this message translates to:
  /// **'Childcare'**
  String get volChildcare;

  /// No description provided for @volCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking/Kitchen'**
  String get volCooking;

  /// No description provided for @volDriving.
  ///
  /// In en, this message translates to:
  /// **'Driving'**
  String get volDriving;

  /// No description provided for @volMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical/First aid'**
  String get volMedical;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration summary'**
  String get summaryTitle;

  /// No description provided for @summarySectionProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get summarySectionProgram;

  /// No description provided for @summaryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get summaryName;

  /// No description provided for @summaryLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get summaryLocation;

  /// No description provided for @summaryPeriod.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get summaryPeriod;

  /// No description provided for @summaryCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get summaryCountry;

  /// No description provided for @summaryBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get summaryBranch;

  /// No description provided for @summaryRealName.
  ///
  /// In en, this message translates to:
  /// **'Real name'**
  String get summaryRealName;

  /// No description provided for @summaryBibleName.
  ///
  /// In en, this message translates to:
  /// **'Bible name'**
  String get summaryBibleName;

  /// No description provided for @summaryAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get summaryAge;

  /// No description provided for @summaryFlightNo.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get summaryFlightNo;

  /// No description provided for @summaryArrAirport.
  ///
  /// In en, this message translates to:
  /// **'Arrival airport'**
  String get summaryArrAirport;

  /// No description provided for @summaryArrTime.
  ///
  /// In en, this message translates to:
  /// **'Arrival time'**
  String get summaryArrTime;

  /// No description provided for @summaryDepAirport.
  ///
  /// In en, this message translates to:
  /// **'Departure airport'**
  String get summaryDepAirport;

  /// No description provided for @summaryDepTime.
  ///
  /// In en, this message translates to:
  /// **'Departure time'**
  String get summaryDepTime;

  /// No description provided for @summarySectionFood.
  ///
  /// In en, this message translates to:
  /// **'Dietary needs'**
  String get summarySectionFood;

  /// No description provided for @summarySectionOptions.
  ///
  /// In en, this message translates to:
  /// **'Selected programs'**
  String get summarySectionOptions;

  /// No description provided for @summarySectionRoommate.
  ///
  /// In en, this message translates to:
  /// **'Roommate preference'**
  String get summarySectionRoommate;

  /// No description provided for @summaryTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total payment'**
  String get summaryTotalCost;

  /// Under the total on the summary: another person registered this participant as their companion, so the cost is paid in that registration.
  ///
  /// In en, this message translates to:
  /// **'Paid together in {name}\'s registration'**
  String summaryCoveredBy(String name);

  /// No description provided for @summaryNoPaidOptions.
  ///
  /// In en, this message translates to:
  /// **'No paid options selected'**
  String get summaryNoPaidOptions;

  /// No description provided for @summaryViewImmigration.
  ///
  /// In en, this message translates to:
  /// **'View immigration card'**
  String get summaryViewImmigration;

  /// No description provided for @summarySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get summarySubmit;

  /// No description provided for @summaryEditBtn.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get summaryEditBtn;

  /// No description provided for @summarySubmitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to submit your registration?\nEditing may be restricted after submission.'**
  String get summarySubmitConfirm;

  /// No description provided for @summarySubmitDone.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get summarySubmitDone;

  /// No description provided for @summarySubmitDoneMsg.
  ///
  /// In en, this message translates to:
  /// **'Your registration was submitted successfully.\nAn organizer will contact you after review.'**
  String get summarySubmitDoneMsg;

  /// No description provided for @summarySubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Submission failed: {error}'**
  String summarySubmitFailed(String error);

  /// No description provided for @commonNoName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get commonNoName;

  /// No description provided for @unitPeople.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String unitPeople(int count);

  /// No description provided for @unitCases.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String unitCases(int count);

  /// No description provided for @dashTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashTitle;

  /// No description provided for @dashExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get dashExport;

  /// No description provided for @dashExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get dashExportExcel;

  /// No description provided for @dashExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export to CSV'**
  String get dashExportCsv;

  /// No description provided for @dashEditSettings.
  ///
  /// In en, this message translates to:
  /// **'Edit program settings'**
  String get dashEditSettings;

  /// No description provided for @dashSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Define rooms and Bible study groups (pre-assignment step)'**
  String get dashSetupSubtitle;

  /// No description provided for @dashPendingPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments to confirm'**
  String get dashPendingPayments;

  /// No description provided for @dashViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get dashViewAll;

  /// No description provided for @dashNoPendingPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments awaiting confirmation'**
  String get dashNoPendingPayments;

  /// No description provided for @dashAttendeeList.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get dashAttendeeList;

  /// No description provided for @dashNoAttendees.
  ///
  /// In en, this message translates to:
  /// **'No participants registered yet'**
  String get dashNoAttendees;

  /// No description provided for @dashSendNotice.
  ///
  /// In en, this message translates to:
  /// **'Send group announcement'**
  String get dashSendNotice;

  /// No description provided for @dashNoStats.
  ///
  /// In en, this message translates to:
  /// **'No statistics'**
  String get dashNoStats;

  /// No description provided for @dashStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total registered'**
  String get dashStatTotal;

  /// Dashboard card label under the registration count. Companions registered together are counted apart from registrations.
  ///
  /// In en, this message translates to:
  /// **'Registered · plus {count} companions'**
  String dashStatTotalWithCompanions(int count);

  /// No description provided for @dashStatSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get dashStatSubmitted;

  /// No description provided for @dashStatFoodRestriction.
  ///
  /// In en, this message translates to:
  /// **'Dietary needs'**
  String get dashStatFoodRestriction;

  /// No description provided for @dashStatPendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get dashStatPendingPayment;

  /// No description provided for @dashStatArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival flights'**
  String get dashStatArrival;

  /// No description provided for @dashStatConfirmedPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get dashStatConfirmedPayment;

  /// No description provided for @dashPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get dashPaymentPending;

  /// No description provided for @dashStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dashStatusDone;

  /// No description provided for @dashStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get dashStatusInProgress;

  /// No description provided for @pcTitle.
  ///
  /// In en, this message translates to:
  /// **'Program created'**
  String get pcTitle;

  /// No description provided for @pcHeading.
  ///
  /// In en, this message translates to:
  /// **'Your program has been created!'**
  String get pcHeading;

  /// No description provided for @pcShareUuid.
  ///
  /// In en, this message translates to:
  /// **'Share the UUID below with participants'**
  String get pcShareUuid;

  /// No description provided for @pcCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get pcCopy;

  /// No description provided for @pcCopied.
  ///
  /// In en, this message translates to:
  /// **'UUID copied'**
  String get pcCopied;

  /// No description provided for @pcInfo.
  ///
  /// In en, this message translates to:
  /// **'Participants can register by entering this UUID in the app.'**
  String get pcInfo;

  /// No description provided for @pcGoDashboard.
  ///
  /// In en, this message translates to:
  /// **'Go to dashboard'**
  String get pcGoDashboard;

  /// No description provided for @pcGoHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get pcGoHome;

  /// No description provided for @cpProgramType.
  ///
  /// In en, this message translates to:
  /// **'Program type'**
  String get cpProgramType;

  /// No description provided for @cpTypeLocal.
  ///
  /// In en, this message translates to:
  /// **'Local retreat'**
  String get cpTypeLocal;

  /// No description provided for @cpTypeInternational.
  ///
  /// In en, this message translates to:
  /// **'International retreat'**
  String get cpTypeInternational;

  /// No description provided for @cpLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Local retreat: flight and tour sections are disabled automatically'**
  String get cpLocalNote;

  /// No description provided for @cpBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic info'**
  String get cpBasicInfo;

  /// No description provided for @cpNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Program name *'**
  String get cpNameLabel;

  /// No description provided for @cpNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2025 Summer Retreat'**
  String get cpNameHint;

  /// No description provided for @cpNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a program name'**
  String get cpNameRequired;

  /// No description provided for @cpLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location *'**
  String get cpLocationLabel;

  /// No description provided for @cpLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Jeju International Convention Center'**
  String get cpLocationHint;

  /// No description provided for @cpLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a location'**
  String get cpLocationRequired;

  /// No description provided for @cpStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select start date'**
  String get cpStartDate;

  /// No description provided for @cpEndDate.
  ///
  /// In en, this message translates to:
  /// **'Select end date'**
  String get cpEndDate;

  /// No description provided for @cpPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select period (start ~ end)'**
  String get cpPeriod;

  /// No description provided for @cpHostCountry.
  ///
  /// In en, this message translates to:
  /// **'Host country'**
  String get cpHostCountry;

  /// No description provided for @cpHostCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Search and select a country'**
  String get cpHostCountryHint;

  /// No description provided for @cpHostCountryHelp.
  ///
  /// In en, this message translates to:
  /// **'Participants living in the host country skip flight input'**
  String get cpHostCountryHelp;

  /// No description provided for @cpImmigrationInfo.
  ///
  /// In en, this message translates to:
  /// **'Immigration guide info'**
  String get cpImmigrationInfo;

  /// No description provided for @cpImmigrationDesc.
  ///
  /// In en, this message translates to:
  /// **'Info participants can show to an immigration officer on arrival (optional)'**
  String get cpImmigrationDesc;

  /// No description provided for @cpNearestAirport.
  ///
  /// In en, this message translates to:
  /// **'Nearest airport'**
  String get cpNearestAirport;

  /// No description provided for @cpAirportHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Incheon Intl (ICN)'**
  String get cpAirportHint;

  /// No description provided for @cpContacts.
  ///
  /// In en, this message translates to:
  /// **'On-site contacts (2)'**
  String get cpContacts;

  /// No description provided for @cpName1.
  ///
  /// In en, this message translates to:
  /// **'Name 1'**
  String get cpName1;

  /// No description provided for @cpName1Hint.
  ///
  /// In en, this message translates to:
  /// **'John Doe'**
  String get cpName1Hint;

  /// No description provided for @cpPhone1.
  ///
  /// In en, this message translates to:
  /// **'Phone 1'**
  String get cpPhone1;

  /// No description provided for @cpName2.
  ///
  /// In en, this message translates to:
  /// **'Name 2'**
  String get cpName2;

  /// No description provided for @cpName2Hint.
  ///
  /// In en, this message translates to:
  /// **'Jane Doe'**
  String get cpName2Hint;

  /// No description provided for @cpPhone2.
  ///
  /// In en, this message translates to:
  /// **'Phone 2'**
  String get cpPhone2;

  /// No description provided for @cpSectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable registration sections'**
  String get cpSectionsTitle;

  /// No description provided for @cpSectionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose which items participants will see'**
  String get cpSectionsDesc;

  /// No description provided for @cpSecVolunteer.
  ///
  /// In en, this message translates to:
  /// **'Program help resources (instruments, translation, etc.)'**
  String get cpSecVolunteer;

  /// No description provided for @cpSpecialOptions.
  ///
  /// In en, this message translates to:
  /// **'Special programs / tour options'**
  String get cpSpecialOptions;

  /// No description provided for @cpOptionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Set a cost per option so participants can choose'**
  String get cpOptionsDesc;

  /// No description provided for @cpOptionCost.
  ///
  /// In en, this message translates to:
  /// **'Cost: {value}'**
  String cpOptionCost(String value);

  /// No description provided for @cpOptionName.
  ///
  /// In en, this message translates to:
  /// **'Option name'**
  String get cpOptionName;

  /// No description provided for @cpOptionNameHint.
  ///
  /// In en, this message translates to:
  /// **'Jeju Tour Course A'**
  String get cpOptionNameHint;

  /// No description provided for @cpOptionCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cpOptionCostLabel;

  /// No description provided for @cpCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create program (issue UUID)'**
  String get cpCreateButton;

  /// No description provided for @cpDupTitle.
  ///
  /// In en, this message translates to:
  /// **'Program already exists'**
  String get cpDupTitle;

  /// No description provided for @cpDupBody.
  ///
  /// In en, this message translates to:
  /// **'A program with the same name and start date already exists.\nGo to the existing program\'s UUID screen?'**
  String get cpDupBody;

  /// No description provided for @cpDupGoExisting.
  ///
  /// In en, this message translates to:
  /// **'Go to existing program'**
  String get cpDupGoExisting;

  /// No description provided for @cpCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create program: {error}'**
  String cpCreateFailed(String error);

  /// No description provided for @epSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get epSaved;

  /// No description provided for @epNotFound.
  ///
  /// In en, this message translates to:
  /// **'Program not found'**
  String get epNotFound;

  /// No description provided for @epTourLocked.
  ///
  /// In en, this message translates to:
  /// **'The retreat has already started, so tour options cannot be edited'**
  String get epTourLocked;

  /// No description provided for @epOptionContact.
  ///
  /// In en, this message translates to:
  /// **'Contact: {value}'**
  String epOptionContact(String value);

  /// No description provided for @epAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get epAddOption;

  /// No description provided for @epEditOption.
  ///
  /// In en, this message translates to:
  /// **'Edit option'**
  String get epEditOption;

  /// No description provided for @epSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get epSaveChanges;

  /// No description provided for @epOptionNameReq.
  ///
  /// In en, this message translates to:
  /// **'Option name *'**
  String get epOptionNameReq;

  /// No description provided for @epOptionCostNum.
  ///
  /// In en, this message translates to:
  /// **'Cost (number)'**
  String get epOptionCostNum;

  /// No description provided for @epOptionContactName.
  ///
  /// In en, this message translates to:
  /// **'Contact name'**
  String get epOptionContactName;

  /// No description provided for @epOptionDesc.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get epOptionDesc;

  /// No description provided for @epPickDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get epPickDate;

  /// No description provided for @epPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos ({count}/6)'**
  String epPhotos(int count);

  /// No description provided for @epPhotoUrlTitle.
  ///
  /// In en, this message translates to:
  /// **'Add photo URL'**
  String get epPhotoUrlTitle;

  /// No description provided for @epPhotoUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get epPhotoUrlLabel;

  /// No description provided for @epCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get epCapacity;

  /// No description provided for @epSignupDeadline.
  ///
  /// In en, this message translates to:
  /// **'Signup deadline'**
  String get epSignupDeadline;

  /// No description provided for @epBrochureUrl.
  ///
  /// In en, this message translates to:
  /// **'Brochure link'**
  String get epBrochureUrl;

  /// No description provided for @epVideoUrl.
  ///
  /// In en, this message translates to:
  /// **'Intro video link'**
  String get epVideoUrl;

  /// No description provided for @tourCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Spots remaining'**
  String get tourCapacityLabel;

  /// No description provided for @tourRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} / {capacity}'**
  String tourRemaining(int remaining, int capacity);

  /// No description provided for @tourFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get tourFull;

  /// No description provided for @tourClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tourClosed;

  /// No description provided for @tourDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {date}'**
  String tourDeadline(String date);

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @blTitle.
  ///
  /// In en, this message translates to:
  /// **'Register as leader'**
  String get blTitle;

  /// No description provided for @blInfo.
  ///
  /// In en, this message translates to:
  /// **'Registering as a leader lets you create retreat programs and manage participants.'**
  String get blInfo;

  /// No description provided for @blLoginAccount.
  ///
  /// In en, this message translates to:
  /// **'Signed-in account'**
  String get blLoginAccount;

  /// No description provided for @blLeaderName.
  ///
  /// In en, this message translates to:
  /// **'Leader name *'**
  String get blLeaderName;

  /// No description provided for @blLeaderNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name shown to participants'**
  String get blLeaderNameHint;

  /// No description provided for @blRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Register and create an event'**
  String get blRegisterButton;

  /// No description provided for @blLeaderRegFailed.
  ///
  /// In en, this message translates to:
  /// **'Leader registration failed: {error}'**
  String blLeaderRegFailed(String error);

  /// No description provided for @sosTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS'**
  String get sosTitle;

  /// No description provided for @sosHealth.
  ///
  /// In en, this message translates to:
  /// **'🚑 Health/Medical emergency'**
  String get sosHealth;

  /// No description provided for @sosSafety.
  ///
  /// In en, this message translates to:
  /// **'🆘 Personal safety threat'**
  String get sosSafety;

  /// No description provided for @sosLost.
  ///
  /// In en, this message translates to:
  /// **'🗺️ I\'m lost'**
  String get sosLost;

  /// No description provided for @sosGpsOff.
  ///
  /// In en, this message translates to:
  /// **'GPS is off. Please enable it in settings.'**
  String get sosGpsOff;

  /// No description provided for @sosPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Sending SOS without location.'**
  String get sosPermDenied;

  /// No description provided for @sosLocationError.
  ///
  /// In en, this message translates to:
  /// **'Could not get location: {error}'**
  String sosLocationError(String error);

  /// No description provided for @sosSentTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS sent'**
  String get sosSentTitle;

  /// No description provided for @sosSentMsg.
  ///
  /// In en, this message translates to:
  /// **'An emergency alert has been sent to the organizers.\nPlease wait a moment.'**
  String get sosSentMsg;

  /// No description provided for @sosSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send: {error}'**
  String sosSendFailed(String error);

  /// No description provided for @sosBanner.
  ///
  /// In en, this message translates to:
  /// **'An alert is sent to organizers immediately.\nUse only in an emergency.'**
  String get sosBanner;

  /// No description provided for @sosSelectType.
  ///
  /// In en, this message translates to:
  /// **'Select the type of situation'**
  String get sosSelectType;

  /// No description provided for @sosMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional message (optional)'**
  String get sosMessageLabel;

  /// No description provided for @sosMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe your current situation'**
  String get sosMessageHint;

  /// No description provided for @sosGpsConfirmed.
  ///
  /// In en, this message translates to:
  /// **'GPS location confirmed {value}'**
  String sosGpsConfirmed(String value);

  /// No description provided for @sosGpsChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking GPS location...'**
  String get sosGpsChecking;

  /// No description provided for @sosSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sosSending;

  /// No description provided for @sosSend.
  ///
  /// In en, this message translates to:
  /// **'Send SOS'**
  String get sosSend;

  /// No description provided for @sosFabConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send an emergency alert to the organizers?'**
  String get sosFabConfirm;

  /// No description provided for @schLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load schedule: {error}'**
  String schLoadFailed(String error);

  /// No description provided for @schAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get schAddTitle;

  /// No description provided for @schTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get schTitleLabel;

  /// No description provided for @schTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Opening worship'**
  String get schTitleHint;

  /// No description provided for @schDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get schDescLabel;

  /// No description provided for @schPickTime.
  ///
  /// In en, this message translates to:
  /// **'Select time'**
  String get schPickTime;

  /// No description provided for @schTimezone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get schTimezone;

  /// No description provided for @schTzAuto.
  ///
  /// In en, this message translates to:
  /// **'Set automatically to your device time zone'**
  String get schTzAuto;

  /// No description provided for @schTzReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to device time zone'**
  String get schTzReset;

  /// No description provided for @schAllRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter title, date, and time'**
  String get schAllRequired;

  /// No description provided for @schAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add: {error}'**
  String schAddFailed(String error);

  /// No description provided for @schTzChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change time zone'**
  String get schTzChangeTitle;

  /// No description provided for @schTzUseDevice.
  ///
  /// In en, this message translates to:
  /// **'Use my device time zone'**
  String get schTzUseDevice;

  /// No description provided for @schTzExamples.
  ///
  /// In en, this message translates to:
  /// **'e.g. Asia/Seoul, America/New_York, Europe/London'**
  String get schTzExamples;

  /// No description provided for @schTzChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change time zone: {error}'**
  String schTzChangeFailed(String error);

  /// No description provided for @schDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete event'**
  String get schDeleteTitle;

  /// No description provided for @schDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this event?'**
  String get schDeleteConfirm;

  /// No description provided for @schDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete: {error}'**
  String schDeleteFailed(String error);

  /// No description provided for @schEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events scheduled'**
  String get schEmpty;

  /// No description provided for @immTitle.
  ///
  /// In en, this message translates to:
  /// **'Immigration guide card'**
  String get immTitle;

  /// No description provided for @immFullscreenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen (show to officer)'**
  String get immFullscreenTooltip;

  /// No description provided for @immNotFound.
  ///
  /// In en, this message translates to:
  /// **'Program information not found.'**
  String get immNotFound;

  /// No description provided for @immBanner.
  ///
  /// In en, this message translates to:
  /// **'Tap the fullscreen button at the top right to show it to the officer.'**
  String get immBanner;

  /// No description provided for @immCardPurpose.
  ///
  /// In en, this message translates to:
  /// **'PURPOSE OF VISIT'**
  String get immCardPurpose;

  /// No description provided for @immCardConference.
  ///
  /// In en, this message translates to:
  /// **'Religious Conference'**
  String get immCardConference;

  /// No description provided for @immCardVenue.
  ///
  /// In en, this message translates to:
  /// **'VENUE'**
  String get immCardVenue;

  /// No description provided for @immCardDate.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get immCardDate;

  /// No description provided for @immCardAirport.
  ///
  /// In en, this message translates to:
  /// **'NEAREST AIRPORT'**
  String get immCardAirport;

  /// No description provided for @immCardContact.
  ///
  /// In en, this message translates to:
  /// **'ON-SITE CONTACT'**
  String get immCardContact;

  /// No description provided for @immCardFooter.
  ///
  /// In en, this message translates to:
  /// **'I am attending the above religious conference as a participant.'**
  String get immCardFooter;

  /// No description provided for @immExitHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to exit fullscreen'**
  String get immExitHint;

  /// No description provided for @setupRoomsMade.
  ///
  /// In en, this message translates to:
  /// **'Rooms created · {count}'**
  String setupRoomsMade(int count);

  /// No description provided for @setupRoomsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet.\nUse the button at the bottom right to bulk-add rooms.'**
  String get setupRoomsEmpty;

  /// No description provided for @setupBulkAddRooms.
  ///
  /// In en, this message translates to:
  /// **'Bulk-add rooms'**
  String get setupBulkAddRooms;

  /// No description provided for @setupRoomsAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {count} rooms'**
  String setupRoomsAdded(int count);

  /// No description provided for @setupReconcileTitle.
  ///
  /// In en, this message translates to:
  /// **'Registered vs capacity'**
  String get setupReconcileTitle;

  /// No description provided for @setupMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get setupMale;

  /// No description provided for @setupFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get setupFemale;

  /// No description provided for @setupMixedSeats.
  ///
  /// In en, this message translates to:
  /// **'Couple/family rooms: {count} beds (assigned by family)'**
  String setupMixedSeats(int count);

  /// No description provided for @setupRegVsSeats.
  ///
  /// In en, this message translates to:
  /// **'Registered {regs} · Capacity {seats}'**
  String setupRegVsSeats(int regs, int seats);

  /// No description provided for @setupSeatShortage.
  ///
  /// In en, this message translates to:
  /// **'{count} beds short'**
  String setupSeatShortage(int count);

  /// No description provided for @setupRoomCapacity.
  ///
  /// In en, this message translates to:
  /// **'{count}-person'**
  String setupRoomCapacity(int count);

  /// No description provided for @setupCouple.
  ///
  /// In en, this message translates to:
  /// **'Couple room'**
  String get setupCouple;

  /// No description provided for @setupCoupleSub.
  ///
  /// In en, this message translates to:
  /// **'2 ppl · mixed'**
  String get setupCoupleSub;

  /// No description provided for @setupFamily.
  ///
  /// In en, this message translates to:
  /// **'Family room'**
  String get setupFamily;

  /// No description provided for @setupFamilySub.
  ///
  /// In en, this message translates to:
  /// **'3–4 ppl · mixed'**
  String get setupFamilySub;

  /// No description provided for @setupDorm.
  ///
  /// In en, this message translates to:
  /// **'Dormitory'**
  String get setupDorm;

  /// No description provided for @setupDormSub.
  ///
  /// In en, this message translates to:
  /// **'5+ · single gender'**
  String get setupDormSub;

  /// No description provided for @setupMixed.
  ///
  /// In en, this message translates to:
  /// **'Family (mixed)'**
  String get setupMixed;

  /// No description provided for @setupRoomType.
  ///
  /// In en, this message translates to:
  /// **'Room type'**
  String get setupRoomType;

  /// No description provided for @setupNameRule.
  ///
  /// In en, this message translates to:
  /// **'Name pattern'**
  String get setupNameRule;

  /// No description provided for @setupNameRuleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3F 3##'**
  String get setupNameRuleHint;

  /// No description provided for @setupStartNum.
  ///
  /// In en, this message translates to:
  /// **'Start#'**
  String get setupStartNum;

  /// No description provided for @setupCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get setupCount;

  /// No description provided for @setupCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get setupCapacity;

  /// No description provided for @setupFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor (optional)'**
  String get setupFloor;

  /// No description provided for @setupMixedNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Mixed not allowed'**
  String get setupMixedNotAllowed;

  /// No description provided for @setupFamilyAuto.
  ///
  /// In en, this message translates to:
  /// **'Family unit (mixed) — automatic'**
  String get setupFamilyAuto;

  /// No description provided for @setupBulkValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the name pattern, count, and capacity'**
  String get setupBulkValidation;

  /// No description provided for @setupGroupsMade.
  ///
  /// In en, this message translates to:
  /// **'Groups created · {count}'**
  String setupGroupsMade(int count);

  /// No description provided for @setupGroupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No groups yet.\nUse the button at the bottom right to create groups.'**
  String get setupGroupsEmpty;

  /// No description provided for @setupMakeGroups.
  ///
  /// In en, this message translates to:
  /// **'Create groups'**
  String get setupMakeGroups;

  /// No description provided for @setupMakeGroupsPrompt.
  ///
  /// In en, this message translates to:
  /// **'How many groups? (Group 1, Group 2 … auto-generated)'**
  String get setupMakeGroupsPrompt;

  /// No description provided for @setupGroupCount.
  ///
  /// In en, this message translates to:
  /// **'Number of groups'**
  String get setupGroupCount;

  /// No description provided for @setupGroupCountSuffix.
  ///
  /// In en, this message translates to:
  /// **''**
  String get setupGroupCountSuffix;

  /// No description provided for @setupMake.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get setupMake;

  /// No description provided for @setupGroupsCreated.
  ///
  /// In en, this message translates to:
  /// **'Created {count} groups'**
  String setupGroupsCreated(int count);

  /// No description provided for @setupMakeGroupsFirst.
  ///
  /// In en, this message translates to:
  /// **'Please create groups first'**
  String get setupMakeGroupsFirst;

  /// No description provided for @setupEvenPerGroup.
  ///
  /// In en, this message translates to:
  /// **'About {count} per group, evenly'**
  String setupEvenPerGroup(int count);

  /// No description provided for @setupUnevenPerGroup.
  ///
  /// In en, this message translates to:
  /// **'{remCount} groups have {bigger}, the rest have {base}'**
  String setupUnevenPerGroup(int remCount, int bigger, int base);

  /// No description provided for @setupGroupSummary.
  ///
  /// In en, this message translates to:
  /// **'Group summary'**
  String get setupGroupSummary;

  /// No description provided for @setupRegAndGroups.
  ///
  /// In en, this message translates to:
  /// **'{total} registered · {groups} groups'**
  String setupRegAndGroups(int total, int groups);

  /// No description provided for @setupBalancePreview.
  ///
  /// In en, this message translates to:
  /// **'With age/gender balance — {preview}'**
  String setupBalancePreview(String preview);

  /// No description provided for @setupLeaderless.
  ///
  /// In en, this message translates to:
  /// **'{count} without a leader'**
  String setupLeaderless(int count);

  /// No description provided for @setupNoPassageLocation.
  ///
  /// In en, this message translates to:
  /// **'No passage/location set'**
  String get setupNoPassageLocation;

  /// No description provided for @setupNoLeader.
  ///
  /// In en, this message translates to:
  /// **'No leader assigned'**
  String get setupNoLeader;

  /// No description provided for @setupEditGroupMenu.
  ///
  /// In en, this message translates to:
  /// **'Edit leader/passage/location'**
  String get setupEditGroupMenu;

  /// No description provided for @setupEditGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String setupEditGroupTitle(String name);

  /// No description provided for @setupGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get setupGroupName;

  /// No description provided for @setupLeaderName.
  ///
  /// In en, this message translates to:
  /// **'Leader (shepherd) name'**
  String get setupLeaderName;

  /// No description provided for @setupLeaderPhone.
  ///
  /// In en, this message translates to:
  /// **'Leader phone'**
  String get setupLeaderPhone;

  /// No description provided for @setupPassage.
  ///
  /// In en, this message translates to:
  /// **'Passage (e.g. John 10)'**
  String get setupPassage;

  /// No description provided for @setupLocation.
  ///
  /// In en, this message translates to:
  /// **'Meeting place'**
  String get setupLocation;

  /// No description provided for @expColNo.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get expColNo;

  /// No description provided for @expArrFlight.
  ///
  /// In en, this message translates to:
  /// **'Arrival flight'**
  String get expArrFlight;

  /// No description provided for @expArrTime.
  ///
  /// In en, this message translates to:
  /// **'Arrival time'**
  String get expArrTime;

  /// No description provided for @expDepFlight.
  ///
  /// In en, this message translates to:
  /// **'Departure flight'**
  String get expDepFlight;

  /// No description provided for @expDepTime.
  ///
  /// In en, this message translates to:
  /// **'Departure time'**
  String get expDepTime;

  /// No description provided for @expOptions.
  ///
  /// In en, this message translates to:
  /// **'Selected options'**
  String get expOptions;

  /// No description provided for @expTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get expTotalCost;

  /// No description provided for @expPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get expPaymentStatus;

  /// No description provided for @expSubmittedCol.
  ///
  /// In en, this message translates to:
  /// **'Registration complete'**
  String get expSubmittedCol;

  /// No description provided for @expUnregistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered'**
  String get expUnregistered;

  /// No description provided for @expIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get expIncomplete;

  /// No description provided for @expRoster.
  ///
  /// In en, this message translates to:
  /// **'Participant roster'**
  String get expRoster;

  /// No description provided for @regStepCompanion.
  ///
  /// In en, this message translates to:
  /// **'Companions'**
  String get regStepCompanion;

  /// No description provided for @regStepBuddy.
  ///
  /// In en, this message translates to:
  /// **'Buddy requests'**
  String get regStepBuddy;

  /// No description provided for @buddyTitle.
  ///
  /// In en, this message translates to:
  /// **'People you\'d like to be with'**
  String get buddyTitle;

  /// No description provided for @buddyDesc.
  ///
  /// In en, this message translates to:
  /// **'When you pick someone, a request is sent. It\'s confirmed only when they accept.'**
  String get buddyDesc;

  /// No description provided for @buddyRoommateSection.
  ///
  /// In en, this message translates to:
  /// **'Roommate requests'**
  String get buddyRoommateSection;

  /// No description provided for @buddyGroupSection.
  ///
  /// In en, this message translates to:
  /// **'Bible study group requests'**
  String get buddyGroupSection;

  /// No description provided for @buddySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or Bible name…'**
  String get buddySearchHint;

  /// No description provided for @buddySendRoommate.
  ///
  /// In en, this message translates to:
  /// **'Request as roommate'**
  String get buddySendRoommate;

  /// No description provided for @buddySendGroup.
  ///
  /// In en, this message translates to:
  /// **'Request same group'**
  String get buddySendGroup;

  /// No description provided for @buddySentSection.
  ///
  /// In en, this message translates to:
  /// **'Requests you sent'**
  String get buddySentSection;

  /// No description provided for @buddyReceivedSection.
  ///
  /// In en, this message translates to:
  /// **'Requests you received'**
  String get buddyReceivedSection;

  /// No description provided for @buddyStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get buddyStatusPending;

  /// No description provided for @buddyStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get buddyStatusAccepted;

  /// No description provided for @buddyStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get buddyStatusDeclined;

  /// No description provided for @buddyAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get buddyAccept;

  /// No description provided for @buddyDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get buddyDecline;

  /// No description provided for @buddyKindRoommate.
  ///
  /// In en, this message translates to:
  /// **'Roommate'**
  String get buddyKindRoommate;

  /// No description provided for @buddyKindGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get buddyKindGroup;

  /// No description provided for @buddyReqSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get buddyReqSent;

  /// No description provided for @buddyRoommateSameGenderNote.
  ///
  /// In en, this message translates to:
  /// **'Roommate requests can only be sent to the same gender, or to family travelling with you.'**
  String get buddyRoommateSameGenderNote;

  /// No description provided for @buddyReceivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests received'**
  String get buddyReceivedEmpty;

  /// No description provided for @buddyNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No other participants to pick yet'**
  String get buddyNoCandidates;

  /// No description provided for @buddyRequestLine.
  ///
  /// In en, this message translates to:
  /// **'{kind} request'**
  String buddyRequestLine(String kind);

  /// No description provided for @companionTitle.
  ///
  /// In en, this message translates to:
  /// **'Companions (couple/family)'**
  String get companionTitle;

  /// No description provided for @companionDesc.
  ///
  /// In en, this message translates to:
  /// **'If you\'re coming with a spouse or family, add them here. Each counts toward headcount and pickup.'**
  String get companionDesc;

  /// No description provided for @companionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add companion'**
  String get companionAdd;

  /// No description provided for @companionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if you\'re attending alone.'**
  String get companionEmpty;

  /// No description provided for @companionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get companionLanguage;

  /// No description provided for @companionSameFlight.
  ///
  /// In en, this message translates to:
  /// **'Same flight as me'**
  String get companionSameFlight;

  /// No description provided for @companionArrivalFlightNo.
  ///
  /// In en, this message translates to:
  /// **'Companion\'s arrival flight'**
  String get companionArrivalFlightNo;

  /// No description provided for @companionDepartureFlightNo.
  ///
  /// In en, this message translates to:
  /// **'Companion\'s departure flight'**
  String get companionDepartureFlightNo;

  /// No description provided for @companionNeedsPickup.
  ///
  /// In en, this message translates to:
  /// **'Needs pickup'**
  String get companionNeedsPickup;

  /// No description provided for @companionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} companion(s)'**
  String companionCount(int count);

  /// No description provided for @companionAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add companion'**
  String get companionAddTitle;

  /// No description provided for @companionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit companion'**
  String get companionEditTitle;

  /// No description provided for @asnTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get asnTitle;

  /// No description provided for @asnAutoAssign.
  ///
  /// In en, this message translates to:
  /// **'Auto-assign'**
  String get asnAutoAssign;

  /// No description provided for @asnAutoRoomsDone.
  ///
  /// In en, this message translates to:
  /// **'Rooms auto-assigned — {count} placed'**
  String asnAutoRoomsDone(int count);

  /// No description provided for @asnAutoGroupsDone.
  ///
  /// In en, this message translates to:
  /// **'Groups auto-assigned — {count} placed'**
  String asnAutoGroupsDone(int count);

  /// No description provided for @asnUnplaced.
  ///
  /// In en, this message translates to:
  /// **'{count} could not be placed'**
  String asnUnplaced(int count);

  /// No description provided for @asnUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get asnUnassigned;

  /// No description provided for @asnUnassignedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unassigned'**
  String asnUnassignedCount(int count);

  /// No description provided for @asnPickRoom.
  ///
  /// In en, this message translates to:
  /// **'Choose a room'**
  String get asnPickRoom;

  /// No description provided for @asnPickGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose a group'**
  String get asnPickGroup;

  /// No description provided for @asnNoRooms.
  ///
  /// In en, this message translates to:
  /// **'Create rooms in Setup first'**
  String get asnNoRooms;

  /// No description provided for @asnNoGroups.
  ///
  /// In en, this message translates to:
  /// **'Create groups in Setup first'**
  String get asnNoGroups;

  /// No description provided for @asnAllAssigned.
  ///
  /// In en, this message translates to:
  /// **'Everyone is assigned'**
  String get asnAllAssigned;

  /// No description provided for @dashAssignSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assign rooms and Bible study groups'**
  String get dashAssignSubtitle;

  /// No description provided for @dashDispatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Driver roster and auto van dispatch'**
  String get dashDispatchSubtitle;

  /// No description provided for @dspTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get dspTitle;

  /// No description provided for @dspTabArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival pickup'**
  String get dspTabArrival;

  /// No description provided for @dspTabDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure drop-off'**
  String get dspTabDeparture;

  /// No description provided for @dspAddVan.
  ///
  /// In en, this message translates to:
  /// **'Add van'**
  String get dspAddVan;

  /// No description provided for @dspAutoDispatch.
  ///
  /// In en, this message translates to:
  /// **'Auto dispatch'**
  String get dspAutoDispatch;

  /// No description provided for @dspNoRuns.
  ///
  /// In en, this message translates to:
  /// **'Register a van (driver & capacity) first'**
  String get dspNoRuns;

  /// No description provided for @dspAutoDone.
  ///
  /// In en, this message translates to:
  /// **'{assigned} assigned · {unassigned} unassigned'**
  String dspAutoDone(int assigned, int unassigned);

  /// No description provided for @dspUnassignedCount.
  ///
  /// In en, this message translates to:
  /// **'Unassigned {count}'**
  String dspUnassignedCount(int count);

  /// No description provided for @dspAllAssigned.
  ///
  /// In en, this message translates to:
  /// **'Everyone is assigned'**
  String get dspAllAssigned;

  /// No description provided for @dspPickVan.
  ///
  /// In en, this message translates to:
  /// **'Choose a van'**
  String get dspPickVan;

  /// No description provided for @dspDriverUnset.
  ///
  /// In en, this message translates to:
  /// **'No driver'**
  String get dspDriverUnset;

  /// No description provided for @dspNewVan.
  ///
  /// In en, this message translates to:
  /// **'New van'**
  String get dspNewVan;

  /// No description provided for @dspEditVan.
  ///
  /// In en, this message translates to:
  /// **'Edit van'**
  String get dspEditVan;

  /// No description provided for @dspAirport.
  ///
  /// In en, this message translates to:
  /// **'Airport'**
  String get dspAirport;

  /// No description provided for @dspVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get dspVehicle;

  /// No description provided for @dspDriverName.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get dspDriverName;

  /// No description provided for @dspDriverPhone.
  ///
  /// In en, this message translates to:
  /// **'Driver phone'**
  String get dspDriverPhone;

  /// No description provided for @dspCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get dspCapacityLabel;

  /// No description provided for @dspMeetPoint.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get dspMeetPoint;

  /// No description provided for @dspDeleteVan.
  ///
  /// In en, this message translates to:
  /// **'Delete van'**
  String get dspDeleteVan;

  /// No description provided for @mtrTitle.
  ///
  /// In en, this message translates to:
  /// **'My transport'**
  String get mtrTitle;

  /// No description provided for @mtrArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival pickup'**
  String get mtrArrival;

  /// No description provided for @mtrDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure drop-off'**
  String get mtrDeparture;

  /// No description provided for @mtrArrivalRoute.
  ///
  /// In en, this message translates to:
  /// **'{airport} → Venue'**
  String mtrArrivalRoute(String airport);

  /// No description provided for @mtrDepartureRoute.
  ///
  /// In en, this message translates to:
  /// **'Venue → {airport}'**
  String mtrDepartureRoute(String airport);

  /// No description provided for @mtrPending.
  ///
  /// In en, this message translates to:
  /// **'Transport will be arranged soon'**
  String get mtrPending;

  /// No description provided for @mtrAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get mtrAssigned;

  /// No description provided for @mtrPendingBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get mtrPendingBadge;

  /// No description provided for @mtrVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get mtrVehicle;

  /// No description provided for @mtrDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get mtrDriver;

  /// No description provided for @mtrCoPassengers.
  ///
  /// In en, this message translates to:
  /// **'With'**
  String get mtrCoPassengers;

  /// No description provided for @mtrMeetPoint.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get mtrMeetPoint;

  /// No description provided for @mtrSelfDrive.
  ///
  /// In en, this message translates to:
  /// **'I\'ll drive myself'**
  String get mtrSelfDrive;

  /// No description provided for @mtrSelfDriveDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn off if you don\'t need pickup'**
  String get mtrSelfDriveDesc;

  /// Shown when the attendee lives in the host country of an international conference and is therefore left off the pickup list
  ///
  /// In en, this message translates to:
  /// **'No airport pickup for you'**
  String get mtrHostCountryTitle;

  /// No description provided for @mtrHostCountryDesc.
  ///
  /// In en, this message translates to:
  /// **'You are attending from the host country, so you are not on the airport pickup list.'**
  String get mtrHostCountryDesc;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get rdyTitle;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'What is blocked and who to contact'**
  String get rdySubtitle;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Readiness items'**
  String get rdySectionItems;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Domestic and overseas attendees'**
  String get rdySectionCohorts;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'People to contact'**
  String get rdySectionBlocked;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Lodging'**
  String get rdyLodging;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Pickup vans'**
  String get rdyTransport;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Missing flights'**
  String get rdyFlights;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get rdyMeals;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get rdyPayment;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Church roles'**
  String get rdyRoles;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Domestic'**
  String get rdyDomestic;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Overseas'**
  String get rdyOverseas;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get rdySkipped;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Unspecified'**
  String get rdyUnspecified;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Personal info'**
  String get rdyStuckPersonal;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get rdyStuckMeals;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get rdyStuckFlight;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Lodging'**
  String get rdyStuckLodging;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get rdyStuckPayment;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get rdyStatusOk;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get rdyStatusWarn;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get rdyStatusStop;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get rdyStatusIdle;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Everyone is on track'**
  String get rdyNoBlocked;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'More than half have no role recorded'**
  String get rdyRolesUnreliable;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'View readiness'**
  String get rdyOpenCard;

  /// A003 readiness screen
  ///
  /// In en, this message translates to:
  /// **'Blockers and who to contact at a glance'**
  String get rdyOpenCardSub;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'How your information is used'**
  String get privacyTitle;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'What you enter here is used only to run the conference.'**
  String get privacySummary;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'What we collect'**
  String get privacyWhatTitle;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Name, Bible name, gender, age, country of residence and chapter; flight details; dietary restrictions; medical conditions; roommate preference; payment status. If you use SOS, your location at that moment is sent as well.'**
  String get privacyWhat;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get privacyWhyTitle;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'To assign rooms and groups, arrange airport pickup, prepare meals, and respond to emergencies. Nothing else.'**
  String get privacyWhy;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Who can see it'**
  String get privacyWhoTitle;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Conference organizers. Other participants see only what you choose to share through QR sharing — your verse, prayer topics and the contacts you switch on. Medical information is never shared with participants; it is not shown in lists, an organizer opens it per person when needed, and that access is logged.'**
  String get privacyWho;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Where it is stored'**
  String get privacyWhereTitle;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Data is stored in a cloud database located in the United States. This means it leaves your country of residence.'**
  String get privacyWhere;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get privacyKeepTitle;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Kept for up to one year after the conference ends, then deleted.'**
  String get privacyKeep;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get privacyRightsTitle;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'You can change what you entered at any time. For QR sharing you can switch each item off, cut off anyone who saved your card, or make a new QR so old codes stop working. To have your data deleted, ask an organizer.'**
  String get privacyRights;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'I have read this'**
  String get privacyAgree;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get privacyMore;

  /// Privacy notice on the registration flow
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get privacyLess;

  /// No description provided for @regStepFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get regStepFee;

  /// No description provided for @feePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose a fee tier.'**
  String get feePrompt;

  /// No description provided for @feeTierBasic.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get feeTierBasic;

  /// No description provided for @feeTierPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get feeTierPremium;

  /// No description provided for @feeNotSet.
  ///
  /// In en, this message translates to:
  /// **'The fee has not been set yet.'**
  String get feeNotSet;

  /// No description provided for @discountTitle.
  ///
  /// In en, this message translates to:
  /// **'Discount request'**
  String get discountTitle;

  /// No description provided for @discountPrompt.
  ///
  /// In en, this message translates to:
  /// **'If one of these applies to you, choose it.'**
  String get discountPrompt;

  /// No description provided for @discountNone.
  ///
  /// In en, this message translates to:
  /// **'No discount request'**
  String get discountNone;

  /// No description provided for @discountReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional note (optional)'**
  String get discountReasonLabel;

  /// No description provided for @discountReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Anything the organizers should know'**
  String get discountReasonHint;

  /// No description provided for @discountStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the organizers to review.'**
  String get discountStatusPending;

  /// No description provided for @discountStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved — {amount} off'**
  String discountStatusApproved(String amount);

  /// No description provided for @discountStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved.'**
  String get discountStatusRejected;

  /// No description provided for @discountAdminNote.
  ///
  /// In en, this message translates to:
  /// **'Organizer note: {note}'**
  String discountAdminNote(String note);

  /// No description provided for @cohortSection.
  ///
  /// In en, this message translates to:
  /// **'Bible study teams'**
  String get cohortSection;

  /// No description provided for @cohortHint.
  ///
  /// In en, this message translates to:
  /// **'Teams are split by language first, then by age. Adulto 20+ · Junior 19 and under.'**
  String get cohortHint;

  /// No description provided for @cohortMinSize.
  ///
  /// In en, this message translates to:
  /// **'Minimum team size'**
  String get cohortMinSize;

  /// No description provided for @cohortKeep.
  ///
  /// In en, this message translates to:
  /// **'Leave as is'**
  String get cohortKeep;

  /// No description provided for @cohortKeepSub.
  ///
  /// In en, this message translates to:
  /// **'If no team fits, they stay unassigned for you to place'**
  String get cohortKeepSub;

  /// No description provided for @cohortAbsorb.
  ///
  /// In en, this message translates to:
  /// **'Move up to the Adulto team in the same language'**
  String get cohortAbsorb;

  /// No description provided for @cohortAbsorbSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps everyone in a language they share'**
  String get cohortAbsorbSub;

  /// No description provided for @cohortMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge with the same age band in another language'**
  String get cohortMerge;

  /// No description provided for @cohortMergeSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps them with people their own age'**
  String get cohortMergeSub;

  /// No description provided for @studyLangTitle.
  ///
  /// In en, this message translates to:
  /// **'Which language will you study in?'**
  String get studyLangTitle;

  /// No description provided for @studyLangBody.
  ///
  /// In en, this message translates to:
  /// **'Bible study teams are formed by this language.'**
  String get studyLangBody;

  /// No description provided for @studyLangNote.
  ///
  /// In en, this message translates to:
  /// **'You can change this later from your registration.'**
  String get studyLangNote;

  /// No description provided for @regStepStudyLang.
  ///
  /// In en, this message translates to:
  /// **'Bible study'**
  String get regStepStudyLang;

  /// No description provided for @discountNoOptions.
  ///
  /// In en, this message translates to:
  /// **'This conference does not offer discount requests.'**
  String get discountNoOptions;

  /// No description provided for @discountDomesticOnly.
  ///
  /// In en, this message translates to:
  /// **'Discounts can only be requested by attendees coming from {country}.'**
  String discountDomesticOnly(String country);

  /// No description provided for @cpFeeSection.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get cpFeeSection;

  /// No description provided for @cpFeeBasic.
  ///
  /// In en, this message translates to:
  /// **'Standard fee'**
  String get cpFeeBasic;

  /// No description provided for @cpFeePremium.
  ///
  /// In en, this message translates to:
  /// **'Premium fee'**
  String get cpFeePremium;

  /// No description provided for @cpFeeBasicDesc.
  ///
  /// In en, this message translates to:
  /// **'What the standard fee covers'**
  String get cpFeeBasicDesc;

  /// No description provided for @cpFeePremiumDesc.
  ///
  /// In en, this message translates to:
  /// **'What the premium fee covers'**
  String get cpFeePremiumDesc;

  /// No description provided for @cpFeeHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if you do not offer that tier.'**
  String get cpFeeHint;

  /// No description provided for @cpFeeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of 0 or more.'**
  String get cpFeeInvalid;

  /// No description provided for @cpDiscountSection.
  ///
  /// In en, this message translates to:
  /// **'Discount options'**
  String get cpDiscountSection;

  /// No description provided for @cpDiscountHint.
  ///
  /// In en, this message translates to:
  /// **'Reasons attendees can pick when asking for a discount — for example \"Attending one day only\".'**
  String get cpDiscountHint;

  /// No description provided for @cpDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Wording shown to attendees'**
  String get cpDiscountLabel;

  /// No description provided for @cpDiscountAmount.
  ///
  /// In en, this message translates to:
  /// **'Discount amount (optional)'**
  String get cpDiscountAmount;

  /// No description provided for @cpDiscountAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to decide case by case.'**
  String get cpDiscountAmountHint;

  /// No description provided for @cpDiscountAdd.
  ///
  /// In en, this message translates to:
  /// **'Add discount option'**
  String get cpDiscountAdd;

  /// No description provided for @cpDiscountRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cpDiscountRemove;

  /// No description provided for @cpDiscountEmpty.
  ///
  /// In en, this message translates to:
  /// **'No discount options yet.'**
  String get cpDiscountEmpty;

  /// No description provided for @adDiscountTitle.
  ///
  /// In en, this message translates to:
  /// **'Discount requests'**
  String get adDiscountTitle;

  /// No description provided for @adDiscountNone.
  ///
  /// In en, this message translates to:
  /// **'No discount requests.'**
  String get adDiscountNone;

  /// No description provided for @adDiscountApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adDiscountApprove;

  /// No description provided for @adDiscountReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get adDiscountReject;

  /// No description provided for @adDiscountAmount.
  ///
  /// In en, this message translates to:
  /// **'Discount amount'**
  String get adDiscountAmount;

  /// No description provided for @adDiscountNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get adDiscountNote;

  /// No description provided for @adDiscountAmountReq.
  ///
  /// In en, this message translates to:
  /// **'An amount is required to approve.'**
  String get adDiscountAmountReq;

  /// No description provided for @adDiscountSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get adDiscountSaved;

  /// No description provided for @adDiscountPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get adDiscountPending;

  /// No description provided for @adDiscountApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get adDiscountApproved;

  /// No description provided for @adDiscountRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get adDiscountRejected;

  /// No description provided for @myProgramsTitle.
  ///
  /// In en, this message translates to:
  /// **'My programs'**
  String get myProgramsTitle;

  /// No description provided for @myProgramsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not created any conference yet.\nTap the button below to create one.'**
  String get myProgramsEmpty;

  /// No description provided for @myProgramsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get myProgramsEdit;

  /// No description provided for @myProgramsRegistered.
  ///
  /// In en, this message translates to:
  /// **'{count} registered'**
  String myProgramsRegistered(int count);

  /// No description provided for @cpCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get cpCurrency;

  /// No description provided for @cpCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'All attendees of this conference see amounts in this currency. No exchange-rate conversion is applied.'**
  String get cpCurrencyHint;

  /// No description provided for @cpCurrencyFixed.
  ///
  /// In en, this message translates to:
  /// **'International conferences are priced in {code}. Attendees come from many countries, so the currency is the same for everyone.'**
  String cpCurrencyFixed(String code);

  /// No description provided for @flightNotBookedYet.
  ///
  /// In en, this message translates to:
  /// **'I haven\'t booked my flight yet'**
  String get flightNotBookedYet;

  /// No description provided for @flightNotBookedYetHint.
  ///
  /// In en, this message translates to:
  /// **'Just put the date you expect. You can add the flight later.'**
  String get flightNotBookedYetHint;

  /// No description provided for @flightEstimatedNotice.
  ///
  /// In en, this message translates to:
  /// **'This is recorded as an estimate, not a confirmed flight. Please come back and add the flight once you book it.'**
  String get flightEstimatedNotice;

  /// No description provided for @expFlightEstimated.
  ///
  /// In en, this message translates to:
  /// **'(estimate — not booked)'**
  String get expFlightEstimated;

  /// No description provided for @buddyFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you travelling together?'**
  String get buddyFamilyTitle;

  /// No description provided for @buddyFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'This person is a different gender. Rooms are same-gender by default; you can share only if you are family travelling together (spouse, parent and child, and so on). They still have to accept.'**
  String get buddyFamilyBody;

  /// No description provided for @buddyFamilyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, we are family'**
  String get buddyFamilyConfirm;

  /// No description provided for @myProgramsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get myProgramsDelete;

  /// No description provided for @myProgramsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this conference?'**
  String get myProgramsDeleteTitle;

  /// No description provided for @myProgramsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will no longer appear to anyone. Registrations and assignments are kept, so ask an administrator if you need it back.'**
  String myProgramsDeleteBody(String name);

  /// No description provided for @myProgramsDeleteHasRegistrations.
  ///
  /// In en, this message translates to:
  /// **'{count} people have already registered. Type the conference name to confirm.'**
  String myProgramsDeleteHasRegistrations(int count);

  /// No description provided for @myProgramsDeleteTypeName.
  ///
  /// In en, this message translates to:
  /// **'Conference name'**
  String get myProgramsDeleteTypeName;

  /// No description provided for @myProgramsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get myProgramsDeleted;

  /// Readiness card: dietary restrictions
  ///
  /// In en, this message translates to:
  /// **'Dietary restrictions'**
  String get mealsTitle;

  /// No description provided for @mealsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who cannot eat what — for the kitchen'**
  String get mealsSubtitle;

  /// No description provided for @mealsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has reported a dietary restriction.'**
  String get mealsEmpty;

  /// No description provided for @mealsRestriction.
  ///
  /// In en, this message translates to:
  /// **'Cannot eat / notes'**
  String get mealsRestriction;

  /// No description provided for @mealsSkipsBreakfast.
  ///
  /// In en, this message translates to:
  /// **'skips breakfast'**
  String get mealsSkipsBreakfast;

  /// No description provided for @mealsSummary.
  ///
  /// In en, this message translates to:
  /// **'{restricted} of {total} attendees'**
  String mealsSummary(int restricted, int total);

  /// No description provided for @mealsPdfSummary.
  ///
  /// In en, this message translates to:
  /// **'{restricted} of {total} registered attendees reported a dietary restriction.'**
  String mealsPdfSummary(int restricted, int total);

  /// No description provided for @mealsPdfNote.
  ///
  /// In en, this message translates to:
  /// **'Compiled from what attendees entered themselves. Confirm with the person before assuming an allergy is mild.'**
  String get mealsPdfNote;

  /// No description provided for @mealsDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get mealsDownloadPdf;

  /// No description provided for @mealsHint.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to see who cannot eat what'**
  String get mealsHint;

  /// No description provided for @mealsNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'not submitted'**
  String get mealsNotSubmitted;

  /// No description provided for @mealsDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the PDF: {detail}'**
  String mealsDownloadFailed(String detail);

  /// No description provided for @regStepHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get regStepHotel;

  /// Registration step asking about hotel stay before/after the conference (028)
  ///
  /// In en, this message translates to:
  /// **'Staying before or after?'**
  String get hotelTitle;

  /// No description provided for @hotelBody.
  ///
  /// In en, this message translates to:
  /// **'If you arrive early or stay on after the tour, you will need a hotel. Pick the level you want and how many nights.'**
  String get hotelBody;

  /// No description provided for @hotelNoOptions.
  ///
  /// In en, this message translates to:
  /// **'The organisers have not set hotel levels yet. You can come back to this later.'**
  String get hotelNoOptions;

  /// No description provided for @hotelNone.
  ///
  /// In en, this message translates to:
  /// **'I don\'t need a hotel'**
  String get hotelNone;

  /// No description provided for @hotelPerNight.
  ///
  /// In en, this message translates to:
  /// **'{amount} / night'**
  String hotelPerNight(String amount);

  /// No description provided for @hotelPriceTbd.
  ///
  /// In en, this message translates to:
  /// **'To be announced'**
  String get hotelPriceTbd;

  /// No description provided for @hotelNightsBefore.
  ///
  /// In en, this message translates to:
  /// **'Nights before the conference'**
  String get hotelNightsBefore;

  /// No description provided for @hotelNightsAfter.
  ///
  /// In en, this message translates to:
  /// **'Nights after the tour'**
  String get hotelNightsAfter;

  /// No description provided for @hotelNightsCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String hotelNightsCount(int count);

  /// No description provided for @hotelEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated hotel cost'**
  String get hotelEstimate;

  /// No description provided for @hotelNotInFee.
  ///
  /// In en, this message translates to:
  /// **'Not included in your conference fee. You settle this separately.'**
  String get hotelNotInFee;

  /// No description provided for @hotelBeforeSelf.
  ///
  /// In en, this message translates to:
  /// **'I\'ll arrange my own stay before the conference (Airbnb, etc.)'**
  String get hotelBeforeSelf;

  /// No description provided for @hotelSelfNote.
  ///
  /// In en, this message translates to:
  /// **'No lodging fee is charged for those {nights} night(s).'**
  String hotelSelfNote(int nights);

  /// No description provided for @hotelBeforeSelfSummary.
  ///
  /// In en, this message translates to:
  /// **'{nights} night(s) before on your own · no lodging fee'**
  String hotelBeforeSelfSummary(int nights);

  /// No description provided for @rosterHotelBeforeSelf.
  ///
  /// In en, this message translates to:
  /// **'{n} before: own lodging'**
  String rosterHotelBeforeSelf(int n);

  /// No description provided for @hotelAfterSelf.
  ///
  /// In en, this message translates to:
  /// **'I\'ll arrange my own stay after the conference (Airbnb, etc.)'**
  String get hotelAfterSelf;

  /// No description provided for @hotelAfterSelfSummary.
  ///
  /// In en, this message translates to:
  /// **'{nights} night(s) after on your own · no lodging fee'**
  String hotelAfterSelfSummary(int nights);

  /// No description provided for @rosterHotelAfterSelf.
  ///
  /// In en, this message translates to:
  /// **'{n} after: own lodging'**
  String rosterHotelAfterSelf(int n);

  /// No description provided for @hotelSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Hotel levels (before / after)'**
  String get hotelSectionTitle;

  /// No description provided for @hotelSectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Only attendees coming from abroad see these. They pick a level and the number of nights.'**
  String get hotelSectionHelp;

  /// No description provided for @hotelLevelKo.
  ///
  /// In en, this message translates to:
  /// **'Level (Korean)'**
  String get hotelLevelKo;

  /// No description provided for @hotelLevelEn.
  ///
  /// In en, this message translates to:
  /// **'Level (English)'**
  String get hotelLevelEn;

  /// No description provided for @hotelLevelEs.
  ///
  /// In en, this message translates to:
  /// **'Level (Spanish)'**
  String get hotelLevelEs;

  /// No description provided for @hotelPricePerNightLabel.
  ///
  /// In en, this message translates to:
  /// **'Price per night'**
  String get hotelPricePerNightLabel;

  /// No description provided for @hotelAddLevel.
  ///
  /// In en, this message translates to:
  /// **'Add level'**
  String get hotelAddLevel;

  /// No description provided for @hotelNoLevelsYet.
  ///
  /// In en, this message translates to:
  /// **'No levels added yet'**
  String get hotelNoLevelsYet;

  /// No description provided for @summarySectionHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel before / after'**
  String get summarySectionHotel;

  /// No description provided for @summaryHotelNights.
  ///
  /// In en, this message translates to:
  /// **'{before} night(s) before · {after} night(s) after'**
  String summaryHotelNights(int before, int after);

  /// No description provided for @hotelComputed.
  ///
  /// In en, this message translates to:
  /// **'You need {before} night(s) before the conference and {after} night(s) after.'**
  String hotelComputed(int before, int after);

  /// No description provided for @hotelComputedBeforeOnly.
  ///
  /// In en, this message translates to:
  /// **'You need {before} night(s) before the conference. We could not work out the nights after — your return flight is not entered yet.'**
  String hotelComputedBeforeOnly(int before);

  /// No description provided for @hotelComputedAfterOnly.
  ///
  /// In en, this message translates to:
  /// **'You need {after} night(s) after. We could not work out the nights before — your arrival flight is not entered yet.'**
  String hotelComputedAfterOnly(int after);

  /// No description provided for @hotelComputedNone.
  ///
  /// In en, this message translates to:
  /// **'Your flights arrive and leave within the conference, so you do not need a hotel around it.'**
  String get hotelComputedNone;

  /// No description provided for @hotelNoFlightYet.
  ///
  /// In en, this message translates to:
  /// **'Enter your flights and we will work out how many nights you need. You can also set them yourself below.'**
  String get hotelNoFlightYet;

  /// No description provided for @hotelPickPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please choose the option you want:'**
  String get hotelPickPrompt;

  /// No description provided for @hotelAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Counted from your flights and the conference dates. Adjust below if it is wrong.'**
  String get hotelAdjustHint;

  /// No description provided for @hotelRecalc.
  ///
  /// In en, this message translates to:
  /// **'Recalculate from my flights'**
  String get hotelRecalc;

  /// No description provided for @pcInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get pcInviteLink;

  /// No description provided for @pcInviteLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Send this instead of the UUID. Opening it takes the person straight to this conference — no code to type in.'**
  String get pcInviteLinkHelp;

  /// No description provided for @pcCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get pcCopyLink;

  /// No description provided for @pcLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied'**
  String get pcLinkCopied;

  /// No description provided for @tgSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Telegram notifications'**
  String get tgSectionTitle;

  /// No description provided for @tgSectionHelp.
  ///
  /// In en, this message translates to:
  /// **'New sign-ups and edits for this conference are sent to your Telegram. Leave blank to use the default bot.'**
  String get tgSectionHelp;

  /// No description provided for @tgBotToken.
  ///
  /// In en, this message translates to:
  /// **'Bot token'**
  String get tgBotToken;

  /// No description provided for @tgBotTokenHint.
  ///
  /// In en, this message translates to:
  /// **'123456789:AA…  (from @BotFather)'**
  String get tgBotTokenHint;

  /// No description provided for @tgChatId.
  ///
  /// In en, this message translates to:
  /// **'Chat ID'**
  String get tgChatId;

  /// No description provided for @tgChatIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. -1001234567890 (group) or your user ID'**
  String get tgChatIdHint;

  /// No description provided for @tgConfigured.
  ///
  /// In en, this message translates to:
  /// **'A bot is set for this conference'**
  String get tgConfigured;

  /// No description provided for @tgTokenHidden.
  ///
  /// In en, this message translates to:
  /// **'The saved token is never shown again. Leave blank to keep it; type a new one to replace it.'**
  String get tgTokenHidden;

  /// No description provided for @tgClearToken.
  ///
  /// In en, this message translates to:
  /// **'Remove the bot'**
  String get tgClearToken;

  /// No description provided for @tgInvalidToken.
  ///
  /// In en, this message translates to:
  /// **'That does not look like a bot token (e.g. 123456789:AA…)'**
  String get tgInvalidToken;

  /// No description provided for @tgHowTo.
  ///
  /// In en, this message translates to:
  /// **'In Telegram, talk to @BotFather → /newbot → copy the token. Add the bot to your group and use that group\'s chat ID.'**
  String get tgHowTo;

  /// No description provided for @hotelLevelPt.
  ///
  /// In en, this message translates to:
  /// **'Level (Portuguese)'**
  String get hotelLevelPt;

  /// No description provided for @libTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libTitle;

  /// No description provided for @libSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Materials shared during the conference — open them any time'**
  String get libSubtitle;

  /// No description provided for @libEmpty.
  ///
  /// In en, this message translates to:
  /// **'No materials yet.'**
  String get libEmpty;

  /// No description provided for @libEmptyAdmin.
  ///
  /// In en, this message translates to:
  /// **'No materials yet. Use the button below to add a PDF.'**
  String get libEmptyAdmin;

  /// No description provided for @libOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get libOpen;

  /// No description provided for @libAdd.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get libAdd;

  /// No description provided for @libPickPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get libPickPdf;

  /// No description provided for @libPickOnWeb.
  ///
  /// In en, this message translates to:
  /// **'PDFs can be added from a computer browser. Open ubf.coolsistema.com and sign in there.'**
  String get libPickOnWeb;

  /// No description provided for @libItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get libItemTitle;

  /// No description provided for @libItemTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lesson 1 — John 10'**
  String get libItemTitleHint;

  /// No description provided for @libItemDesc.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get libItemDesc;

  /// No description provided for @libPublished.
  ///
  /// In en, this message translates to:
  /// **'Visible to participants'**
  String get libPublished;

  /// No description provided for @libHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get libHidden;

  /// No description provided for @libUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get libUploading;

  /// No description provided for @libUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {detail}'**
  String libUploadFailed(String detail);

  /// No description provided for @libDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this material?'**
  String get libDeleteTitle;

  /// No description provided for @libDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed for everyone, and the file is deleted.'**
  String libDeleteBody(String title);

  /// No description provided for @libSize.
  ///
  /// In en, this message translates to:
  /// **'{kb} KB'**
  String libSize(int kb);

  /// No description provided for @libOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file: {detail}'**
  String libOpenFailed(String detail);

  /// No description provided for @libTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get libTitleRequired;

  /// No description provided for @dashLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share lesson PDFs with participants'**
  String get dashLibrarySubtitle;

  /// No description provided for @homeLibrary.
  ///
  /// In en, this message translates to:
  /// **'Conference library'**
  String get homeLibrary;

  /// No description provided for @photoPick.
  ///
  /// In en, this message translates to:
  /// **'Choose from device'**
  String get photoPick;

  /// No description provided for @photoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get photoUploading;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the photo: {detail}'**
  String photoUploadFailed(String detail);

  /// No description provided for @photoOrUrl.
  ///
  /// In en, this message translates to:
  /// **'or paste an image address'**
  String get photoOrUrl;

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'My card'**
  String get cardTitle;

  /// No description provided for @cardShareTitle.
  ///
  /// In en, this message translates to:
  /// **'QR sharing'**
  String get cardShareTitle;

  /// No description provided for @cardShareIntro.
  ///
  /// In en, this message translates to:
  /// **'Swap verses, prayer topics and contacts with people you meet.'**
  String get cardShareIntro;

  /// No description provided for @cardPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get cardPhoto;

  /// No description provided for @cardChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get cardChangePhoto;

  /// No description provided for @cardVerseRef.
  ///
  /// In en, this message translates to:
  /// **'Life verse'**
  String get cardVerseRef;

  /// No description provided for @cardVerseRefHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. John 10:10'**
  String get cardVerseRefHint;

  /// No description provided for @cardVerseText.
  ///
  /// In en, this message translates to:
  /// **'Verse text (optional)'**
  String get cardVerseText;

  /// No description provided for @cardPrayerTopics.
  ///
  /// In en, this message translates to:
  /// **'Prayer topics · up to 3'**
  String get cardPrayerTopics;

  /// No description provided for @cardPrayerHint.
  ///
  /// In en, this message translates to:
  /// **'One per line'**
  String get cardPrayerHint;

  /// No description provided for @cardContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts — only what you turn on is shown'**
  String get cardContacts;

  /// No description provided for @cardChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get cardChannels;

  /// No description provided for @cardEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get cardEmail;

  /// No description provided for @cardWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get cardWhatsapp;

  /// No description provided for @cardPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get cardPhone;

  /// No description provided for @cardInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get cardInstagram;

  /// No description provided for @cardX.
  ///
  /// In en, this message translates to:
  /// **'X'**
  String get cardX;

  /// No description provided for @cardYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get cardYoutube;

  /// No description provided for @cardJuniorLocked.
  ///
  /// In en, this message translates to:
  /// **'You are 19 or under, so contact details stay off. You can still share your verse, prayer topics and channels.'**
  String get cardJuniorLocked;

  /// No description provided for @cardShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show my QR'**
  String get cardShowQr;

  /// No description provided for @cardScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR'**
  String get cardScan;

  /// No description provided for @cardQrHint.
  ///
  /// In en, this message translates to:
  /// **'When someone scans this, your card opens.'**
  String get cardQrHint;

  /// No description provided for @cardQrRotate.
  ///
  /// In en, this message translates to:
  /// **'Make a new QR'**
  String get cardQrRotate;

  /// No description provided for @cardQrRotateWarn.
  ///
  /// In en, this message translates to:
  /// **'The old code stops working right away. People you already saved stay in your list.'**
  String get cardQrRotateWarn;

  /// No description provided for @cardQrRotated.
  ///
  /// In en, this message translates to:
  /// **'A new QR was created'**
  String get cardQrRotated;

  /// No description provided for @cardScanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Scanning needs a camera. Use your phone, or open the site in a browser.'**
  String get cardScanUnsupported;

  /// No description provided for @cardScanPoint.
  ///
  /// In en, this message translates to:
  /// **'Point at the other person\'s QR'**
  String get cardScanPoint;

  /// No description provided for @cardSaveFriend.
  ///
  /// In en, this message translates to:
  /// **'Save as friend'**
  String get cardSaveFriend;

  /// No description provided for @cardDontSave.
  ///
  /// In en, this message translates to:
  /// **'Don\'t save'**
  String get cardDontSave;

  /// No description provided for @cardSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your friends'**
  String get cardSaved;

  /// No description provided for @cardAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Already in your friends'**
  String get cardAlreadySaved;

  /// No description provided for @cardSelfScan.
  ///
  /// In en, this message translates to:
  /// **'That is your own card'**
  String get cardSelfScan;

  /// No description provided for @cardExpiredCode.
  ///
  /// In en, this message translates to:
  /// **'That code has expired or does not exist'**
  String get cardExpiredCode;

  /// No description provided for @friendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing friends'**
  String get friendsTitle;

  /// No description provided for @friendsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet. Scan someone\'s QR after you have talked.'**
  String get friendsEmpty;

  /// No description provided for @friendsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or country…'**
  String get friendsSearch;

  /// No description provided for @friendsMetOn.
  ///
  /// In en, this message translates to:
  /// **'Met on {date}'**
  String friendsMetOn(String date);

  /// No description provided for @friendsNote.
  ///
  /// In en, this message translates to:
  /// **'My note (only you see this)'**
  String get friendsNote;

  /// No description provided for @friendsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from my list'**
  String get friendsRemove;

  /// No description provided for @friendsOtherPrograms.
  ///
  /// In en, this message translates to:
  /// **'Other conferences'**
  String get friendsOtherPrograms;

  /// No description provided for @cardPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing settings'**
  String get cardPrivacyTitle;

  /// No description provided for @cardWhoCanSee.
  ///
  /// In en, this message translates to:
  /// **'Who can open my card'**
  String get cardWhoCanSee;

  /// No description provided for @cardVisToken.
  ///
  /// In en, this message translates to:
  /// **'People who scan my QR'**
  String get cardVisToken;

  /// No description provided for @cardVisProgram.
  ///
  /// In en, this message translates to:
  /// **'Everyone at the same conference'**
  String get cardVisProgram;

  /// No description provided for @cardVisProgramNote.
  ///
  /// In en, this message translates to:
  /// **'With this on, people can open your card from the participant list without a QR. It is off by default.'**
  String get cardVisProgramNote;

  /// No description provided for @cardSavedBy.
  ///
  /// In en, this message translates to:
  /// **'People who saved my card · {count}'**
  String cardSavedBy(int count);

  /// No description provided for @cardSavedByEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has saved your card yet.'**
  String get cardSavedByEmpty;

  /// No description provided for @cardRevoke.
  ///
  /// In en, this message translates to:
  /// **'Cut off'**
  String get cardRevoke;

  /// No description provided for @cardRevokeDone.
  ///
  /// In en, this message translates to:
  /// **'They can no longer see your card'**
  String get cardRevokeDone;

  /// No description provided for @cardSaveBack.
  ///
  /// In en, this message translates to:
  /// **'Save them too'**
  String get cardSaveBack;

  /// No description provided for @cardOpenWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get cardOpenWhatsapp;

  /// No description provided for @cardOpenEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get cardOpenEmail;

  /// No description provided for @cardNoContacts.
  ///
  /// In en, this message translates to:
  /// **'This person did not share contact details.'**
  String get cardNoContacts;

  /// No description provided for @homeQrShare.
  ///
  /// In en, this message translates to:
  /// **'QR sharing'**
  String get homeQrShare;

  /// No description provided for @homeQrShareSub.
  ///
  /// In en, this message translates to:
  /// **'Your card, your QR, and the people you met'**
  String get homeQrShareSub;

  /// No description provided for @companionSameBranch.
  ///
  /// In en, this message translates to:
  /// **'Same chapter as me'**
  String get companionSameBranch;

  /// No description provided for @companionSameBranchSub.
  ///
  /// In en, this message translates to:
  /// **'Turn off if they belong to a different chapter'**
  String get companionSameBranchSub;

  /// No description provided for @companionMustRegister.
  ///
  /// In en, this message translates to:
  /// **'Family flying in with you on the same flight is fully registered in this table. One person per row.'**
  String get companionMustRegister;

  /// No description provided for @companionWhy.
  ///
  /// In en, this message translates to:
  /// **'Just enter name, age, gender, room and study group. The combined cost is shown below. Choose \"Registers on their own\" only for someone who will sign up with their own account.'**
  String get companionWhy;

  /// No description provided for @homeAlsoAttending.
  ///
  /// In en, this message translates to:
  /// **'I\'m attending too'**
  String get homeAlsoAttending;

  /// No description provided for @homeAlsoAttendingSub.
  ///
  /// In en, this message translates to:
  /// **'Register yourself, or open the registration you already filled in'**
  String get homeAlsoAttendingSub;

  /// No description provided for @homePickMyProgram.
  ///
  /// In en, this message translates to:
  /// **'Go straight to one of my conferences'**
  String get homePickMyProgram;

  /// No description provided for @homeOrEnterUuid.
  ///
  /// In en, this message translates to:
  /// **'Or enter a UUID for someone else\'s conference'**
  String get homeOrEnterUuid;

  /// No description provided for @chapterNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your chapter leader {leader} has created a conference'**
  String chapterNoticeTitle(String leader);

  /// No description provided for @chapterNoticeAsk.
  ///
  /// In en, this message translates to:
  /// **'Would you like to attend?'**
  String get chapterNoticeAsk;

  /// No description provided for @chapterNoticeJoin.
  ///
  /// In en, this message translates to:
  /// **'Yes, register'**
  String get chapterNoticeJoin;

  /// No description provided for @chapterNoticeLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get chapterNoticeLater;

  /// No description provided for @cpFeeDescHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. shared room, 3 meals a day'**
  String get cpFeeDescHint;

  /// No description provided for @cpFeeDescLooksLikeAmount.
  ///
  /// In en, this message translates to:
  /// **'This looks like an amount. Put the number in the fee box on the left — this box is for what the fee covers.'**
  String get cpFeeDescLooksLikeAmount;

  /// No description provided for @cpFeeNoneWarning.
  ///
  /// In en, this message translates to:
  /// **'No fee is set, so attendees never see the fee step. Leave it empty only if this conference is free.'**
  String get cpFeeNoneWarning;

  /// No description provided for @rdyFeeTier.
  ///
  /// In en, this message translates to:
  /// **'Fee tier'**
  String get rdyFeeTier;

  /// No description provided for @feeBackfillTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} people have not picked a fee tier'**
  String feeBackfillTitle(int count);

  /// No description provided for @feeBackfillWhy.
  ///
  /// In en, this message translates to:
  /// **'They registered before the fee was set, so they never saw the fee step. Their total does not include the conference fee.'**
  String get feeBackfillWhy;

  /// No description provided for @feeBackfillAction.
  ///
  /// In en, this message translates to:
  /// **'Set them all to…'**
  String get feeBackfillAction;

  /// No description provided for @feeBackfillConfirm.
  ///
  /// In en, this message translates to:
  /// **'Set {count} people to {tier} and recalculate their totals? People who already picked a tier are not touched.'**
  String feeBackfillConfirm(int count, String tier);

  /// No description provided for @feeBackfillDone.
  ///
  /// In en, this message translates to:
  /// **'{count} people updated'**
  String feeBackfillDone(int count);

  /// No description provided for @feeBackfillNotSet.
  ///
  /// In en, this message translates to:
  /// **'That tier has no amount yet. Set the fee first.'**
  String get feeBackfillNotSet;

  /// No description provided for @studyLangMulti.
  ///
  /// In en, this message translates to:
  /// **'Pick every language you can study in'**
  String get studyLangMulti;

  /// No description provided for @studyLangPrimary.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get studyLangPrimary;

  /// No description provided for @studyLangPrimaryNote.
  ///
  /// In en, this message translates to:
  /// **'The first one you pick is your main language — your Bible study team is formed by it. The others help us place you when a team is too small.'**
  String get studyLangPrimaryNote;

  /// No description provided for @regStepPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get regStepPickup;

  /// No description provided for @pickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you need a ride to the venue?'**
  String get pickupTitle;

  /// No description provided for @pickupBody.
  ///
  /// In en, this message translates to:
  /// **'You are coming from within the host country, so we do not need your flight. We only need to know whether to pick you up, and from where.'**
  String get pickupBody;

  /// No description provided for @pickupNeed.
  ///
  /// In en, this message translates to:
  /// **'I need a ride'**
  String get pickupNeed;

  /// No description provided for @pickupNeedNo.
  ///
  /// In en, this message translates to:
  /// **'I\'ll get there myself'**
  String get pickupNeedNo;

  /// No description provided for @pickupFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Where should we pick you up?'**
  String get pickupFromLabel;

  /// No description provided for @pickupFromHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Retiro bus terminal, in front of the chapter'**
  String get pickupFromHint;

  /// No description provided for @pickupFromRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write where we should pick you up'**
  String get pickupFromRequired;

  /// No description provided for @cpFeeMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'The fee amounts are in the description boxes'**
  String get cpFeeMoveTitle;

  /// No description provided for @cpFeeMoveBody.
  ///
  /// In en, this message translates to:
  /// **'Because the amount boxes are empty, attendees never see the fee step. Move them?'**
  String get cpFeeMoveBody;

  /// No description provided for @cpFeeMoveAction.
  ///
  /// In en, this message translates to:
  /// **'Move to the fee boxes'**
  String get cpFeeMoveAction;

  /// No description provided for @cpFeeMoveDone.
  ///
  /// In en, this message translates to:
  /// **'Moved. Press Save to keep it.'**
  String get cpFeeMoveDone;

  /// No description provided for @tblTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tblTitle;

  /// No description provided for @tblCount.
  ///
  /// In en, this message translates to:
  /// **'{count} rows'**
  String tblCount(int count);

  /// No description provided for @tblEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show.'**
  String get tblEmpty;

  /// No description provided for @tblExportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get tblExportPdf;

  /// No description provided for @tblExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get tblExportExcel;

  /// No description provided for @tblExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export: {detail}'**
  String tblExportFailed(String detail);

  /// No description provided for @tblHint.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to see the list'**
  String get tblHint;

  /// No description provided for @colGenderAge.
  ///
  /// In en, this message translates to:
  /// **'Sex / Age'**
  String get colGenderAge;

  /// No description provided for @colStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get colStatus;

  /// No description provided for @colFlight.
  ///
  /// In en, this message translates to:
  /// **'Arrival flight'**
  String get colFlight;

  /// No description provided for @colPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get colPayment;

  /// No description provided for @colFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get colFee;

  /// No description provided for @colLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get colLanguages;

  /// No description provided for @tblAllAttendees.
  ///
  /// In en, this message translates to:
  /// **'All attendees'**
  String get tblAllAttendees;

  /// No description provided for @epPlanDocs.
  ///
  /// In en, this message translates to:
  /// **'Plan documents ({count})'**
  String epPlanDocs(int count);

  /// No description provided for @epPlanUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF'**
  String get epPlanUpload;

  /// No description provided for @epPlanName.
  ///
  /// In en, this message translates to:
  /// **'What is this document?'**
  String get epPlanName;

  /// No description provided for @epPlanNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Itinerary, Costs, Application'**
  String get epPlanNameHint;

  /// No description provided for @epPlanRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this document'**
  String get epPlanRemove;

  /// No description provided for @epPlanFull.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} documents.'**
  String epPlanFull(int max);

  /// No description provided for @tourPlanOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tourPlanOpen;

  /// No description provided for @tourOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open it, so the link was copied instead.'**
  String get tourOpenFailed;

  /// No description provided for @dashStatTours.
  ///
  /// In en, this message translates to:
  /// **'Tour signups'**
  String get dashStatTours;

  /// No description provided for @tblTourSignups.
  ///
  /// In en, this message translates to:
  /// **'Tour signups'**
  String get tblTourSignups;

  /// No description provided for @colTour.
  ///
  /// In en, this message translates to:
  /// **'Tour'**
  String get colTour;

  /// No description provided for @colSignups.
  ///
  /// In en, this message translates to:
  /// **'Signed up'**
  String get colSignups;

  /// No description provided for @colRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get colRemaining;

  /// No description provided for @colDeadline.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get colDeadline;

  /// No description provided for @tourNoLimit.
  ///
  /// In en, this message translates to:
  /// **'no limit'**
  String get tourNoLimit;

  /// No description provided for @tourNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody has signed up yet'**
  String get tourNobody;

  /// No description provided for @tourSignupSummary.
  ///
  /// In en, this message translates to:
  /// **'{signed} signed up'**
  String tourSignupSummary(int signed);

  /// No description provided for @tblUnfinishedNote.
  ///
  /// In en, this message translates to:
  /// **'A cream row means they have not finished registering.'**
  String get tblUnfinishedNote;

  /// No description provided for @asnTabService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get asnTabService;

  /// No description provided for @svcNeeded.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {needed}'**
  String svcNeeded(int filled, int needed);

  /// No description provided for @svcNoLimit.
  ///
  /// In en, this message translates to:
  /// **'{filled} · no target'**
  String svcNoLimit(int filled);

  /// No description provided for @svcShort.
  ///
  /// In en, this message translates to:
  /// **'{count} still needed'**
  String svcShort(int count);

  /// No description provided for @svcNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get svcNobody;

  /// No description provided for @svcNominate.
  ///
  /// In en, this message translates to:
  /// **'Ask someone'**
  String get svcNominate;

  /// No description provided for @svcPickPerson.
  ///
  /// In en, this message translates to:
  /// **'Who should we ask?'**
  String get svcPickPerson;

  /// No description provided for @svcAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked {name}'**
  String svcAsked(String name);

  /// No description provided for @svcSetLead.
  ///
  /// In en, this message translates to:
  /// **'Make lead'**
  String get svcSetLead;

  /// No description provided for @svcLead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get svcLead;

  /// No description provided for @svcConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get svcConfirm;

  /// No description provided for @svcReject.
  ///
  /// In en, this message translates to:
  /// **'Turn down'**
  String get svcReject;

  /// No description provided for @svcEditRoles.
  ///
  /// In en, this message translates to:
  /// **'Add roles · set numbers'**
  String get svcEditRoles;

  /// No description provided for @svcAddRole.
  ///
  /// In en, this message translates to:
  /// **'Add a role'**
  String get svcAddRole;

  /// No description provided for @svcRoleName.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get svcRoleName;

  /// No description provided for @svcRoleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bus guide for Iguazú'**
  String get svcRoleNameHint;

  /// No description provided for @svcNeedCount.
  ///
  /// In en, this message translates to:
  /// **'How many?'**
  String get svcNeedCount;

  /// No description provided for @svcNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'Needs approval'**
  String get svcNeedsApproval;

  /// No description provided for @svcStatusInvited.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a reply'**
  String get svcStatusInvited;

  /// No description provided for @svcStatusApplied.
  ///
  /// In en, this message translates to:
  /// **'Volunteered'**
  String get svcStatusApplied;

  /// No description provided for @svcStatusApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get svcStatusApproval;

  /// No description provided for @svcStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get svcStatusConfirmed;

  /// No description provided for @svcStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Turned down'**
  String get svcStatusRejected;

  /// No description provided for @svcStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Said no'**
  String get svcStatusDeclined;

  /// No description provided for @svcRoleSpecialSong.
  ///
  /// In en, this message translates to:
  /// **'Special song'**
  String get svcRoleSpecialSong;

  /// No description provided for @svcRoleMc.
  ///
  /// In en, this message translates to:
  /// **'MC'**
  String get svcRoleMc;

  /// No description provided for @svcRolePickup.
  ///
  /// In en, this message translates to:
  /// **'Airport pickup'**
  String get svcRolePickup;

  /// No description provided for @svcRoleCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get svcRoleCleaning;

  /// No description provided for @svcRoleTourGuide.
  ///
  /// In en, this message translates to:
  /// **'Tour guide'**
  String get svcRoleTourGuide;

  /// No description provided for @svcRoleMealPrep.
  ///
  /// In en, this message translates to:
  /// **'Meal prep'**
  String get svcRoleMealPrep;

  /// No description provided for @svcRoleLodgingBackup.
  ///
  /// In en, this message translates to:
  /// **'Lodging backup'**
  String get svcRoleLodgingBackup;

  /// No description provided for @svcRoleRegistrationDesk.
  ///
  /// In en, this message translates to:
  /// **'Registration desk'**
  String get svcRoleRegistrationDesk;

  /// No description provided for @svcRoleInterpreter.
  ///
  /// In en, this message translates to:
  /// **'Interpreter'**
  String get svcRoleInterpreter;

  /// No description provided for @svcRolePhotoVideo.
  ///
  /// In en, this message translates to:
  /// **'Photo and video'**
  String get svcRolePhotoVideo;

  /// No description provided for @svcRoleMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get svcRoleMedical;

  /// No description provided for @svcRoleGroupStudyLeader.
  ///
  /// In en, this message translates to:
  /// **'Bible study group leader'**
  String get svcRoleGroupStudyLeader;

  /// No description provided for @svcRoleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get svcRoleOther;

  /// No description provided for @svcInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'A request for you'**
  String get svcInviteTitle;

  /// No description provided for @svcInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Could you take care of {role}?'**
  String svcInviteBody(String role);

  /// No description provided for @svcAccept.
  ///
  /// In en, this message translates to:
  /// **'Yes, I can'**
  String get svcAccept;

  /// No description provided for @svcDecline.
  ///
  /// In en, this message translates to:
  /// **'Sorry, I cannot'**
  String get svcDecline;

  /// No description provided for @svcThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get svcThanks;

  /// No description provided for @admTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can manage this'**
  String get admTitle;

  /// No description provided for @admSubtitle.
  ///
  /// In en, this message translates to:
  /// **'They see the dashboard, the roster and the assignment screens.'**
  String get admSubtitle;

  /// No description provided for @admOwner.
  ///
  /// In en, this message translates to:
  /// **'Created it'**
  String get admOwner;

  /// No description provided for @admAdd.
  ///
  /// In en, this message translates to:
  /// **'Add someone'**
  String get admAdd;

  /// No description provided for @admPickPerson.
  ///
  /// In en, this message translates to:
  /// **'Pick from the roster'**
  String get admPickPerson;

  /// No description provided for @admByEmail.
  ///
  /// In en, this message translates to:
  /// **'Not on the list? Use their email'**
  String get admByEmail;

  /// No description provided for @admEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'The email they sign in with'**
  String get admEmailLabel;

  /// No description provided for @admRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get admRemove;

  /// No description provided for @admRemoveAsk.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the managers?'**
  String admRemoveAsk(String name);

  /// No description provided for @admAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} can manage this now'**
  String admAdded(String name);

  /// No description provided for @admOwnerLocked.
  ///
  /// In en, this message translates to:
  /// **'The person who created it cannot be removed.'**
  String get admOwnerLocked;

  /// No description provided for @dashAdmins.
  ///
  /// In en, this message translates to:
  /// **'Managers'**
  String get dashAdmins;

  /// No description provided for @dashAdminsSub.
  ///
  /// In en, this message translates to:
  /// **'Let someone else see the roster and assignments'**
  String get dashAdminsSub;

  /// No description provided for @svcRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Roles for this conference'**
  String get svcRolesTitle;

  /// No description provided for @svcRoleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} roles'**
  String svcRoleCount(int count, int max);

  /// No description provided for @svcSectionCustom.
  ///
  /// In en, this message translates to:
  /// **'Roles you made'**
  String get svcSectionCustom;

  /// No description provided for @svcSectionBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Ready-made roles'**
  String get svcSectionBuiltIn;

  /// No description provided for @svcRoleFull.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} roles.'**
  String svcRoleFull(int max);

  /// No description provided for @svcDeleteRole.
  ///
  /// In en, this message translates to:
  /// **'Delete this role'**
  String get svcDeleteRole;

  /// No description provided for @svcNeedShort.
  ///
  /// In en, this message translates to:
  /// **'need'**
  String get svcNeedShort;

  /// No description provided for @dashMoreCount.
  ///
  /// In en, this message translates to:
  /// **'See the other {count} →'**
  String dashMoreCount(int count);

  /// No description provided for @dashSeeAll.
  ///
  /// In en, this message translates to:
  /// **'Open the table →'**
  String get dashSeeAll;

  /// No description provided for @dashByTour.
  ///
  /// In en, this message translates to:
  /// **'See it tour by tour →'**
  String get dashByTour;

  /// No description provided for @dashPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get dashPreviewEmpty;

  /// No description provided for @dashTourNobody.
  ///
  /// In en, this message translates to:
  /// **'nobody yet'**
  String get dashTourNobody;

  /// No description provided for @dashTourRoom.
  ///
  /// In en, this message translates to:
  /// **'room left'**
  String get dashTourRoom;

  /// No description provided for @dashTourFull.
  ///
  /// In en, this message translates to:
  /// **'full'**
  String get dashTourFull;

  /// No description provided for @dashUnitPeopleShort.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String dashUnitPeopleShort(int count);

  /// No description provided for @epContacts.
  ///
  /// In en, this message translates to:
  /// **'On-site contacts ({count})'**
  String epContacts(int count);

  /// No description provided for @epAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add a contact'**
  String get epAddContact;

  /// No description provided for @epContactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get epContactName;

  /// No description provided for @epContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get epContactPhone;

  /// No description provided for @epRemoveContact.
  ///
  /// In en, this message translates to:
  /// **'Remove this contact'**
  String get epRemoveContact;

  /// No description provided for @epContactsFull.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} contacts.'**
  String epContactsFull(int max);

  /// No description provided for @epPaymentWhen.
  ///
  /// In en, this message translates to:
  /// **'When is it paid?'**
  String get epPaymentWhen;

  /// No description provided for @epFeeWhen.
  ///
  /// In en, this message translates to:
  /// **'Conference fee'**
  String get epFeeWhen;

  /// No description provided for @epTourWhen.
  ///
  /// In en, this message translates to:
  /// **'Tour fee'**
  String get epTourWhen;

  /// No description provided for @epPrepaid.
  ///
  /// In en, this message translates to:
  /// **'In advance'**
  String get epPrepaid;

  /// No description provided for @epOnsite.
  ///
  /// In en, this message translates to:
  /// **'On arrival'**
  String get epOnsite;

  /// No description provided for @epPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'If both are paid on arrival, the payment card is hidden from the dashboard.'**
  String get epPaymentNote;

  /// No description provided for @dashStatPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get dashStatPayments;

  /// No description provided for @dashPayConfirmed.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get dashPayConfirmed;

  /// No description provided for @dashPayPending.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get dashPayPending;

  /// No description provided for @dashPayNone.
  ///
  /// In en, this message translates to:
  /// **'not yet'**
  String get dashPayNone;

  /// No description provided for @tblPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get tblPayments;

  /// No description provided for @setupExtraBed.
  ///
  /// In en, this message translates to:
  /// **'Spare spot'**
  String get setupExtraBed;

  /// No description provided for @setupExtraBedHint.
  ///
  /// In en, this message translates to:
  /// **'One more person can squeeze in. Used only when the normal beds run out.'**
  String get setupExtraBedHint;

  /// No description provided for @asnRoomWithExtra.
  ///
  /// In en, this message translates to:
  /// **'{used}/{cap} (+{extra})'**
  String asnRoomWithExtra(int used, int cap, int extra);

  /// No description provided for @setupExtraSeats.
  ///
  /// In en, this message translates to:
  /// **'spare {count}'**
  String setupExtraSeats(int count);

  /// No description provided for @dashStatVolunteers.
  ///
  /// In en, this message translates to:
  /// **'Volunteers'**
  String get dashStatVolunteers;

  /// No description provided for @dashRoleFilled.
  ///
  /// In en, this message translates to:
  /// **'{filled}/{needed}'**
  String dashRoleFilled(int filled, int needed);

  /// No description provided for @dashOpenService.
  ///
  /// In en, this message translates to:
  /// **'Open the service board →'**
  String get dashOpenService;

  /// No description provided for @dashStatRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms · {count} rooms'**
  String dashStatRooms(int count);

  /// No description provided for @dashOpenRooms.
  ///
  /// In en, this message translates to:
  /// **'Open room assignment →'**
  String get dashOpenRooms;

  /// No description provided for @dashStatGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups · {count} groups'**
  String dashStatGroups(int count);

  /// No description provided for @dashOpenGroups.
  ///
  /// In en, this message translates to:
  /// **'Open group assignment →'**
  String get dashOpenGroups;

  /// No description provided for @svcOffered.
  ///
  /// In en, this message translates to:
  /// **'Offered to help ({count})'**
  String svcOffered(int count);

  /// No description provided for @svcOfferedNote.
  ///
  /// In en, this message translates to:
  /// **'What they said they can do. Choosing who does what is still yours.'**
  String get svcOfferedNote;

  /// No description provided for @svcCanDo.
  ///
  /// In en, this message translates to:
  /// **'can do'**
  String get svcCanDo;

  /// No description provided for @svcCallSend.
  ///
  /// In en, this message translates to:
  /// **'Ask everyone for help'**
  String get svcCallSend;

  /// No description provided for @svcCallSent.
  ///
  /// In en, this message translates to:
  /// **'Asked · {short} still open'**
  String svcCallSent(int short);

  /// No description provided for @svcCallClose.
  ///
  /// In en, this message translates to:
  /// **'Stop asking'**
  String get svcCallClose;

  /// No description provided for @svcCallDone.
  ///
  /// In en, this message translates to:
  /// **'Sent to everyone'**
  String get svcCallDone;

  /// No description provided for @svcCallTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Already asked recently. Give it a few hours.'**
  String get svcCallTooSoon;

  /// No description provided for @svcCallFilled.
  ///
  /// In en, this message translates to:
  /// **'This one is already covered.'**
  String get svcCallFilled;

  /// No description provided for @svcCallNoTarget.
  ///
  /// In en, this message translates to:
  /// **'Set how many you need first.'**
  String get svcCallNoTarget;

  /// No description provided for @svcOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Help is needed'**
  String get svcOpenTitle;

  /// No description provided for @svcOpenBody.
  ///
  /// In en, this message translates to:
  /// **'{role} — {short} still open'**
  String svcOpenBody(String role, int short);

  /// No description provided for @svcIllDoIt.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do it'**
  String get svcIllDoIt;

  /// No description provided for @svcAppliedThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The organizer will confirm.'**
  String get svcAppliedThanks;

  /// No description provided for @annTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a message'**
  String get annTitle;

  /// No description provided for @annSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reaches phones directly, not just the group chat'**
  String get annSubtitle;

  /// No description provided for @annBody.
  ///
  /// In en, this message translates to:
  /// **'What do you want to say?'**
  String get annBody;

  /// No description provided for @annSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get annSend;

  /// No description provided for @annTo.
  ///
  /// In en, this message translates to:
  /// **'Who gets it'**
  String get annTo;

  /// No description provided for @annToAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get annToAll;

  /// No description provided for @annToRoom.
  ///
  /// In en, this message translates to:
  /// **'One room'**
  String get annToRoom;

  /// No description provided for @annToGroup.
  ///
  /// In en, this message translates to:
  /// **'One study group'**
  String get annToGroup;

  /// No description provided for @annToUnsub.
  ///
  /// In en, this message translates to:
  /// **'Not finished registering'**
  String get annToUnsub;

  /// No description provided for @annToUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get annToUnpaid;

  /// No description provided for @annPickRoom.
  ///
  /// In en, this message translates to:
  /// **'Which room?'**
  String get annPickRoom;

  /// No description provided for @annPickGroup.
  ///
  /// In en, this message translates to:
  /// **'Which group?'**
  String get annPickGroup;

  /// No description provided for @annSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {count} people'**
  String annSent(int count);

  /// No description provided for @annPast.
  ///
  /// In en, this message translates to:
  /// **'Sent before'**
  String get annPast;

  /// No description provided for @annNoneYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing sent yet'**
  String get annNoneYet;

  /// No description provided for @dashAnnounce.
  ///
  /// In en, this message translates to:
  /// **'Message participants'**
  String get dashAnnounce;

  /// No description provided for @dashAnnounceSub.
  ///
  /// In en, this message translates to:
  /// **'Everyone, or just one room or group'**
  String get dashAnnounceSub;

  /// No description provided for @dspPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'What is needed'**
  String get dspPlanTitle;

  /// No description provided for @dspPlanNeed.
  ///
  /// In en, this message translates to:
  /// **'{need} needed · {add} short'**
  String dspPlanNeed(int need, int add);

  /// No description provided for @dspPlanOk.
  ///
  /// In en, this message translates to:
  /// **'{have} · covered'**
  String dspPlanOk(int have);

  /// No description provided for @dspPlanPeople.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String dspPlanPeople(int count);

  /// No description provided for @dspMakeVans.
  ///
  /// In en, this message translates to:
  /// **'Make {count} van(s)'**
  String dspMakeVans(int count);

  /// No description provided for @dspPlanNone.
  ///
  /// In en, this message translates to:
  /// **'No arrival times yet'**
  String get dspPlanNone;

  /// No description provided for @dspUnassignedFlight.
  ///
  /// In en, this message translates to:
  /// **'no van yet'**
  String get dspUnassignedFlight;

  /// No description provided for @schServiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Service needed for this (optional)'**
  String get schServiceLabel;

  /// No description provided for @schServiceNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get schServiceNone;

  /// No description provided for @schServiceHint.
  ///
  /// In en, this message translates to:
  /// **'The reminder will say how many are still needed, and only when some are.'**
  String get schServiceHint;

  /// 자원자 명단에서 사람을 눌렀을 때의 역할 고르기 제목
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to help with'**
  String svcAssignTo(String name);

  /// 적어 낸 자원과 어울리는 역할이라는 표시
  ///
  /// In en, this message translates to:
  /// **'matches what they offered'**
  String get svcSuggested;

  /// 자원했지만 아직 어느 역할도 맡지 않은 사람
  ///
  /// In en, this message translates to:
  /// **'not assigned yet'**
  String get dashNotAssigned;

  /// 자원자가 맡은 역할 수
  ///
  /// In en, this message translates to:
  /// **'assigned to {count}'**
  String dashAssignedCount(int count);

  /// 아직 방장을 세우지 않은 숙소
  ///
  /// In en, this message translates to:
  /// **'no room leader yet'**
  String get asnNoRoomLeader;

  /// 숙소의 방장
  ///
  /// In en, this message translates to:
  /// **'Room leader: {name}'**
  String asnRoomLeaderIs(String name);

  /// 아직 조장이 없는 말씀조
  ///
  /// In en, this message translates to:
  /// **'no leader yet'**
  String get asnNoGroupLeader;

  /// 말씀조의 조장
  ///
  /// In en, this message translates to:
  /// **'Leader: {name}'**
  String asnGroupLeaderIs(String name);

  /// 조장이 없는 조 카드에서, 조원 이름을 누르면 조장이 된다는 안내
  ///
  /// In en, this message translates to:
  /// **'no leader yet · tap a member\'s name to make them leader'**
  String get asnGroupLeaderTapHint;

  /// 조 편집 창에서 조장은 분반 편성 화면에서 고른다는 안내
  ///
  /// In en, this message translates to:
  /// **'Choose the leader on the group assignment screen by tapping a member\'s name.'**
  String get setupLeaderPickHint;

  /// 참가자 홈에서 자기가 맡은 봉사 목록의 제목
  ///
  /// In en, this message translates to:
  /// **'What I am helping with'**
  String get svcMineTitle;

  /// 텔레그램 연결 권유
  ///
  /// In en, this message translates to:
  /// **'Get messages on Telegram too'**
  String get tgOffer;

  /// 봇 대화를 여는 버튼
  ///
  /// In en, this message translates to:
  /// **'Open Telegram'**
  String get tgOpen;

  /// /start 를 눌렀는지 확인하는 버튼
  ///
  /// In en, this message translates to:
  /// **'I did it'**
  String get tgCheck;

  /// 연결됨
  ///
  /// In en, this message translates to:
  /// **'Telegram is connected'**
  String get tgLinked;

  /// 아직 /start 가 오지 않았을 때
  ///
  /// In en, this message translates to:
  /// **'Not connected yet — open the link and press Start, then try again'**
  String get tgNotYet;

  /// 연결 해제
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get tgUnlink;

  /// 고른 역할 수만큼 한 번에 부탁하는 버튼
  ///
  /// In en, this message translates to:
  /// **'Ask ({count})'**
  String svcAskThem(int count);

  /// 가까운 공항 외의 도착 경로 목록 제목
  ///
  /// In en, this message translates to:
  /// **'Other ways to get here'**
  String get epRoutes;

  /// 왜 적는지
  ///
  /// In en, this message translates to:
  /// **'Not everyone flies into the same airport. Say what the other routes are.'**
  String get epRoutesDesc;

  /// 경로 한 줄의 공항 칸
  ///
  /// In en, this message translates to:
  /// **'Airport'**
  String get epRouteAirport;

  /// 경로 한 줄의 설명 칸
  ///
  /// In en, this message translates to:
  /// **'How they get here from there'**
  String get epRouteNote;

  /// 설명 칸 예시
  ///
  /// In en, this message translates to:
  /// **'e.g. Buenos Aires, then 4 hours by bus'**
  String get epRouteNoteHint;

  /// 경로 한 줄 더하기 (+)
  ///
  /// In en, this message translates to:
  /// **'Add a route'**
  String get epAddRoute;

  /// 경로 한 줄 지우기
  ///
  /// In en, this message translates to:
  /// **'Remove this route'**
  String get epRemoveRoute;

  /// 참가자가 항공편에 덧붙이는 설명
  ///
  /// In en, this message translates to:
  /// **'Anything to add (optional)'**
  String get flightNoteLabel;

  /// 그 예시
  ///
  /// In en, this message translates to:
  /// **'e.g. landing at EZE, taking the bus from there'**
  String get flightNoteHint;

  /// 입국 안내 카드의 다른 도착 경로 줄. 감사관이 읽으므로 영문을 함께 둔다.
  ///
  /// In en, this message translates to:
  /// **'OTHER ROUTE / 다른 경로'**
  String get immCardOtherRoute;

  /// 자원한 일이라 곧바로 확정된다는 표시
  ///
  /// In en, this message translates to:
  /// **'they offered this — assigned right away'**
  String get svcWillConfirm;

  /// 자원하지 않은 일이라 본인에게 묻는다는 표시
  ///
  /// In en, this message translates to:
  /// **'they did not offer this — we will ask them'**
  String get svcWillAsk;

  /// 말씀조의 공부 언어 선택 제목
  ///
  /// In en, this message translates to:
  /// **'Language this group studies in'**
  String get setupGroupLanguage;

  /// 언어를 정하지 않은 조 (아무나 받는 조)
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get setupAnyLanguage;

  /// 편성 준비의 왼쪽 칸 제목
  ///
  /// In en, this message translates to:
  /// **'Couple · family rooms'**
  String get setupCoupleRooms;

  /// 편성 준비의 오른쪽 칸 제목
  ///
  /// In en, this message translates to:
  /// **'Shared rooms'**
  String get setupDormRooms;

  /// 방 수정에서 이름 칸
  ///
  /// In en, this message translates to:
  /// **'Room name'**
  String get setupRoomsMadeName;

  /// 조 정원을 비워 두었을 때의 뜻
  ///
  /// In en, this message translates to:
  /// **'Leave blank to let the auto-assigner spread people evenly'**
  String get setupGroupCapacityHint;

  /// 그 사람이 내야 할 금액
  ///
  /// In en, this message translates to:
  /// **'Amount owed'**
  String get tblAmountDue;

  /// 등록 완료를 담당자가 켜는 경우
  ///
  /// In en, this message translates to:
  /// **'Turn on if you took their form on paper'**
  String get tblSubmittedHint;

  /// 공지 대상: 특정 봉사팀
  ///
  /// In en, this message translates to:
  /// **'One service team'**
  String get annToService;

  /// 봉사팀 고르기 제목
  ///
  /// In en, this message translates to:
  /// **'Which team?'**
  String get annPickService;

  /// 입금 상태: 아무것도 받지 못함
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get payUnpaid;

  /// 입금 상태: 일부만 받음
  ///
  /// In en, this message translates to:
  /// **'Part paid'**
  String get payPartial;

  /// 입금 상태: 낼 돈을 다 채움
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get payPaid;

  /// 입금 상태: 냈다고 알려 왔으나 확인 전
  ///
  /// In en, this message translates to:
  /// **'Awaiting check'**
  String get payPending;

  /// 담당자가 적는, 실제로 받은 금액
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get tblAmountPaid;

  /// 명단 옆 셈: 참가하려는 사람 수
  ///
  /// In en, this message translates to:
  /// **'Coming'**
  String get sumWanting;

  /// 명단 옆 셈: 확인된 입금 총액
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get sumCollected;

  /// 명단 옆 셈: 아직 받지 못한 총액
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get sumRemaining;

  /// No description provided for @ledgerTitle.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get ledgerTitle;

  /// No description provided for @ledgerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an entry'**
  String get ledgerAdd;

  /// No description provided for @ledgerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing written down yet'**
  String get ledgerEmpty;

  /// No description provided for @ledgerIncome.
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get ledgerIncome;

  /// No description provided for @ledgerExpense.
  ///
  /// In en, this message translates to:
  /// **'Went out'**
  String get ledgerExpense;

  /// No description provided for @ledgerWhat.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get ledgerWhat;

  /// No description provided for @ledgerAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get ledgerAmount;

  /// No description provided for @ledgerNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get ledgerNote;

  /// No description provided for @ledgerCollected.
  ///
  /// In en, this message translates to:
  /// **'Fees collected'**
  String get ledgerCollected;

  /// No description provided for @ledgerSupport.
  ///
  /// In en, this message translates to:
  /// **'Support received'**
  String get ledgerSupport;

  /// No description provided for @ledgerSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get ledgerSpent;

  /// No description provided for @ledgerBalance.
  ///
  /// In en, this message translates to:
  /// **'In hand'**
  String get ledgerBalance;

  /// No description provided for @ledgerExpected.
  ///
  /// In en, this message translates to:
  /// **'If everyone pays'**
  String get ledgerExpected;

  /// 아직 못 받은 참가비
  ///
  /// In en, this message translates to:
  /// **'Fees still owed: {amount}'**
  String ledgerOwedNote(String amount);

  /// No description provided for @dashLedgerSub.
  ///
  /// In en, this message translates to:
  /// **'Support, spending and what is left'**
  String get dashLedgerSub;

  /// No description provided for @ledgerAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Record spending'**
  String get ledgerAddExpense;

  /// No description provided for @ledgerAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Record support'**
  String get ledgerAddIncome;

  /// 장부 줄 수
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String ledgerCount(int count);

  /// 현지 통화 금액 칸
  ///
  /// In en, this message translates to:
  /// **'Amount in {code}'**
  String ledgerLocalAmount(String code);

  /// 환율 칸
  ///
  /// In en, this message translates to:
  /// **'{code} per 1 {base}'**
  String ledgerRate(String code, String base);

  /// No description provided for @ledgerRateBlue.
  ///
  /// In en, this message translates to:
  /// **'today\'s blue rate — change it if you got another'**
  String get ledgerRateBlue;

  /// No description provided for @ledgerRateMarket.
  ///
  /// In en, this message translates to:
  /// **'today\'s rate — change it if you got another'**
  String get ledgerRateMarket;

  /// No description provided for @ledgerRateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch a rate. Type the one you used.'**
  String get ledgerRateUnavailable;

  /// Roster row for someone who submitted without a name
  ///
  /// In en, this message translates to:
  /// **'Name not filled in'**
  String get rosterNoName;

  /// Fallback name taken from the sign-in account
  ///
  /// In en, this message translates to:
  /// **'{name} (from their account)'**
  String rosterAccountName(String name);

  /// Helper under the name field when prefilled from the sign-in account
  ///
  /// In en, this message translates to:
  /// **'Filled in from your account — change it if it is not right'**
  String get regNameFromAccount;

  /// Heading of the country breakdown in the roster side panel
  ///
  /// In en, this message translates to:
  /// **'BY COUNTRY'**
  String get statByCountry;

  /// Heading of the gender breakdown
  ///
  /// In en, this message translates to:
  /// **'BY GENDER'**
  String get statByGender;

  /// Heading of the age breakdown
  ///
  /// In en, this message translates to:
  /// **'BY AGE'**
  String get statByAge;

  /// No description provided for @statByStudyLang.
  ///
  /// In en, this message translates to:
  /// **'BY STUDY LANGUAGE'**
  String get statByStudyLang;

  /// No description provided for @studyLangPick.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get studyLangPick;

  /// Row for people who did not fill this in
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get statUnknown;

  /// Age band below 10
  ///
  /// In en, this message translates to:
  /// **'Under 10'**
  String get statAgeUnder10;

  /// Age band label, e.g. 30–39
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}'**
  String statAgeDecade(int from, int to);

  /// Placeholder of the roster name search box
  ///
  /// In en, this message translates to:
  /// **'Find a name'**
  String get tblFindName;

  /// Button that clears every chip filter
  ///
  /// In en, this message translates to:
  /// **'Show everyone'**
  String get statShowAll;

  /// Tooltip on the clear-search button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @scopeTransport.
  ///
  /// In en, this message translates to:
  /// **'Pickup and transport'**
  String get scopeTransport;

  /// No description provided for @scopeTransportHint.
  ///
  /// In en, this message translates to:
  /// **'Vans, airport arrivals and departures, pickup requests'**
  String get scopeTransportHint;

  /// No description provided for @scopeRooms.
  ///
  /// In en, this message translates to:
  /// **'Lodging'**
  String get scopeRooms;

  /// No description provided for @scopeRoomsHint.
  ///
  /// In en, this message translates to:
  /// **'Rooms and capacity, assignment, room leaders'**
  String get scopeRoomsHint;

  /// No description provided for @scopeGroups.
  ///
  /// In en, this message translates to:
  /// **'Bible study'**
  String get scopeGroups;

  /// No description provided for @scopeGroupsHint.
  ///
  /// In en, this message translates to:
  /// **'Groups, language and capacity, assignment'**
  String get scopeGroupsHint;

  /// No description provided for @scopeLedger.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get scopeLedger;

  /// No description provided for @scopeLedgerHint.
  ///
  /// In en, this message translates to:
  /// **'Ledger, fees received, approving payments and discounts'**
  String get scopeLedgerHint;

  /// No description provided for @scopeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get scopeService;

  /// No description provided for @scopeServiceHint.
  ///
  /// In en, this message translates to:
  /// **'Service teams, asking people, volunteer list'**
  String get scopeServiceHint;

  /// No description provided for @scopeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get scopeRegistration;

  /// No description provided for @scopeRegistrationHint.
  ///
  /// In en, this message translates to:
  /// **'Roster, marking someone registered, filling a form for them'**
  String get scopeRegistrationHint;

  /// No description provided for @scopeComms.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get scopeComms;

  /// No description provided for @scopeCommsHint.
  ///
  /// In en, this message translates to:
  /// **'Announcements and the library'**
  String get scopeCommsHint;

  /// No description provided for @scopeSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scopeSchedule;

  /// No description provided for @scopeScheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Programme and times'**
  String get scopeScheduleHint;

  /// No description provided for @scopeMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical and safety'**
  String get scopeMedical;

  /// No description provided for @scopeMedicalHint.
  ///
  /// In en, this message translates to:
  /// **'SOS alerts and health notes. The most private thing here.'**
  String get scopeMedicalHint;

  /// No description provided for @scopeAll.
  ///
  /// In en, this message translates to:
  /// **'Everything — the same view as mine'**
  String get scopeAll;

  /// No description provided for @scopeAllHint.
  ///
  /// In en, this message translates to:
  /// **'No need to pick one by one. Editing and deleting the conference stays with whoever created it.'**
  String get scopeAllHint;

  /// No description provided for @scopeTitle.
  ///
  /// In en, this message translates to:
  /// **'What do they look after?'**
  String get scopeTitle;

  /// No description provided for @scopeSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. They will be told.'**
  String get scopeSaved;

  /// No description provided for @scopeNone.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one area'**
  String get scopeNone;

  /// No description provided for @scopeEdit.
  ///
  /// In en, this message translates to:
  /// **'Change areas'**
  String get scopeEdit;

  /// Shown if someone deep-links into an area they were not given
  ///
  /// In en, this message translates to:
  /// **'This area is not yours to look after'**
  String get scopeNotYours;

  /// No description provided for @epTourLodging.
  ///
  /// In en, this message translates to:
  /// **'Lodging is part of the tour price'**
  String get epTourLodging;

  /// No description provided for @epTourLodgingOn.
  ///
  /// In en, this message translates to:
  /// **'Nights during this tour are already paid for'**
  String get epTourLodgingOn;

  /// No description provided for @epTourLodgingOff.
  ///
  /// In en, this message translates to:
  /// **'Those nights are charged as hotel'**
  String get epTourLodgingOff;

  /// No description provided for @colHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get colHotel;

  /// No description provided for @rosterHotelNights.
  ///
  /// In en, this message translates to:
  /// **'{n} night(s)'**
  String rosterHotelNights(int n);

  /// No description provided for @epTourNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not covered by the tour price'**
  String get epTourNotIncluded;

  /// No description provided for @epTourNotIncludedHelp.
  ///
  /// In en, this message translates to:
  /// **'Tick what participants pay for separately, and roughly how much. Leave the amount blank if you do not know it yet — blank means \"to be confirmed\", not \"nothing\".'**
  String get epTourNotIncludedHelp;

  /// No description provided for @epTourNoMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals not included'**
  String get epTourNoMeals;

  /// No description provided for @epTourNoLodging.
  ///
  /// In en, this message translates to:
  /// **'Hotel nights not included'**
  String get epTourNoLodging;

  /// No description provided for @epTourNoAirfare.
  ///
  /// In en, this message translates to:
  /// **'Airfare not included'**
  String get epTourNoAirfare;

  /// No description provided for @epTourEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get epTourEstimate;

  /// No description provided for @epTourEstimateUnknown.
  ///
  /// In en, this message translates to:
  /// **'to be confirmed'**
  String get epTourEstimateUnknown;

  /// No description provided for @regExtrasTitle.
  ///
  /// In en, this message translates to:
  /// **'Not covered by the tour price'**
  String get regExtrasTitle;

  /// No description provided for @regExtrasMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get regExtrasMeals;

  /// No description provided for @regExtrasLodging.
  ///
  /// In en, this message translates to:
  /// **'Hotel nights'**
  String get regExtrasLodging;

  /// No description provided for @regExtrasAirfare.
  ///
  /// In en, this message translates to:
  /// **'Airfare'**
  String get regExtrasAirfare;

  /// No description provided for @regExtrasTbd.
  ///
  /// In en, this message translates to:
  /// **'to be confirmed'**
  String get regExtrasTbd;

  /// No description provided for @summaryPlusEstimated.
  ///
  /// In en, this message translates to:
  /// **'Plus about {amount} you pay separately'**
  String summaryPlusEstimated(String amount);

  /// No description provided for @summaryPlusEstimatedSome.
  ///
  /// In en, this message translates to:
  /// **'Plus about {amount} you pay separately, and more still to be confirmed'**
  String summaryPlusEstimatedSome(String amount);

  /// No description provided for @summaryPlusUnknownOnly.
  ///
  /// In en, this message translates to:
  /// **'There is more to pay separately — the amount is not confirmed yet'**
  String get summaryPlusUnknownOnly;

  /// No description provided for @summaryExtrasHelp.
  ///
  /// In en, this message translates to:
  /// **'Estimates only, and not part of the fee you send us. Bring enough for these.'**
  String get summaryExtrasHelp;

  /// No description provided for @epTourYesMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals included'**
  String get epTourYesMeals;

  /// No description provided for @epTourYesLodging.
  ///
  /// In en, this message translates to:
  /// **'Hotel nights included'**
  String get epTourYesLodging;

  /// No description provided for @epTourYesAirfare.
  ///
  /// In en, this message translates to:
  /// **'Airfare included'**
  String get epTourYesAirfare;

  /// No description provided for @regExtrasCoverage.
  ///
  /// In en, this message translates to:
  /// **'What the tour price covers'**
  String get regExtrasCoverage;

  /// No description provided for @epTourAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get epTourAddItem;

  /// No description provided for @epTourItemName.
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get epTourItemName;

  /// No description provided for @epTourItemHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Park entrance fee'**
  String get epTourItemHint;

  /// No description provided for @epTourItemRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this item'**
  String get epTourItemRemove;

  /// No description provided for @epTourItemsFull.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} items'**
  String epTourItemsFull(int max);

  /// No description provided for @optionsWhoSignedUp.
  ///
  /// In en, this message translates to:
  /// **'Who has signed up'**
  String get optionsWhoSignedUp;

  /// No description provided for @optionsNobodyYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet — you would be first'**
  String get optionsNobodyYet;

  /// No description provided for @optionsSignupsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list'**
  String get optionsSignupsFailed;

  /// No description provided for @epTourMinSignups.
  ///
  /// In en, this message translates to:
  /// **'Runs from'**
  String get epTourMinSignups;

  /// No description provided for @epTourMinSignupsHelp.
  ///
  /// In en, this message translates to:
  /// **'People needed for this tour to go ahead. 1 means it always runs.'**
  String get epTourMinSignupsHelp;

  /// No description provided for @optionsNeedsMore.
  ///
  /// In en, this message translates to:
  /// **'Needs {min} people to run — {now} so far'**
  String optionsNeedsMore(int min, int now);

  /// No description provided for @optionsWillRun.
  ///
  /// In en, this message translates to:
  /// **'Going ahead ({now} signed up)'**
  String optionsWillRun(int now);

  /// No description provided for @flightStaleTitle.
  ///
  /// In en, this message translates to:
  /// **'You still have flight details saved, though you are not flying in.'**
  String get flightStaleTitle;

  /// No description provided for @flightStaleClear.
  ///
  /// In en, this message translates to:
  /// **'Remove them'**
  String get flightStaleClear;

  /// No description provided for @flightStaleDone.
  ///
  /// In en, this message translates to:
  /// **'Flight details removed'**
  String get flightStaleDone;

  /// No description provided for @hotelMustPick.
  ///
  /// In en, this message translates to:
  /// **'You are staying {nights} night(s) outside the retreat, so a room must be chosen.'**
  String hotelMustPick(int nights);

  /// No description provided for @hotelDefaultNote.
  ///
  /// In en, this message translates to:
  /// **'The lowest-priced room is chosen for you. Pick another if you prefer.'**
  String get hotelDefaultNote;

  /// No description provided for @regStepOverview.
  ///
  /// In en, this message translates to:
  /// **'This conference'**
  String get regStepOverview;

  /// No description provided for @ovTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you register'**
  String get ovTitle;

  /// No description provided for @ovSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check the dates and the fee before you continue.'**
  String get ovSubtitle;

  /// No description provided for @ovNights.
  ///
  /// In en, this message translates to:
  /// **'{count} nights'**
  String ovNights(int count);

  /// No description provided for @feeUpgradePremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to premium'**
  String get feeUpgradePremium;

  /// No description provided for @feeUpgradeExtra.
  ///
  /// In en, this message translates to:
  /// **'+{amount}'**
  String feeUpgradeExtra(String amount);

  /// No description provided for @feeUpgradeTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount}'**
  String feeUpgradeTotal(String amount);

  /// No description provided for @costBarDue.
  ///
  /// In en, this message translates to:
  /// **'Payable to us so far'**
  String get costBarDue;

  /// No description provided for @costBarLodgingPending.
  ///
  /// In en, this message translates to:
  /// **'Lodging is added once you pick a room level'**
  String get costBarLodgingPending;

  /// No description provided for @cpVenueUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Venue website'**
  String get cpVenueUrlLabel;

  /// No description provided for @cpVenueUrlHelp.
  ///
  /// In en, this message translates to:
  /// **'Participants open this when they tap the venue. A hotel page, a map, anything.'**
  String get cpVenueUrlHelp;

  /// No description provided for @costBarPlus.
  ///
  /// In en, this message translates to:
  /// **'+ about {amount}'**
  String costBarPlus(String amount);

  /// No description provided for @costBarExtraKindMeals.
  ///
  /// In en, this message translates to:
  /// **'meals'**
  String get costBarExtraKindMeals;

  /// No description provided for @costBarExtraKindLodging.
  ///
  /// In en, this message translates to:
  /// **'lodging'**
  String get costBarExtraKindLodging;

  /// No description provided for @costBarExtraKindAirfare.
  ///
  /// In en, this message translates to:
  /// **'airfare'**
  String get costBarExtraKindAirfare;

  /// No description provided for @costBarExtraKindOther.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get costBarExtraKindOther;

  /// No description provided for @costBarExtraNote.
  ///
  /// In en, this message translates to:
  /// **'Not covered by the tour price: {kinds}. You pay these yourself.'**
  String costBarExtraNote(String kinds);

  /// No description provided for @summaryExtrasTitle.
  ///
  /// In en, this message translates to:
  /// **'Not covered by the tour price'**
  String get summaryExtrasTitle;

  /// No description provided for @summaryExtrasItem.
  ///
  /// In en, this message translates to:
  /// **'{tour} · {what}'**
  String summaryExtrasItem(String tour, String what);

  /// No description provided for @hotelPriceMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Per night, lowest'**
  String get hotelPriceMinLabel;

  /// No description provided for @hotelPriceMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Highest (optional)'**
  String get hotelPriceMaxLabel;

  /// No description provided for @hotelPriceRangeHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave the second box empty if the rate is fixed.'**
  String get hotelPriceRangeHelp;

  /// No description provided for @hotelPerNightRange.
  ///
  /// In en, this message translates to:
  /// **'per night {low} – {high}'**
  String hotelPerNightRange(String low, String high);

  /// No description provided for @costBarRange.
  ///
  /// In en, this message translates to:
  /// **'{low} – {high}'**
  String costBarRange(String low, String high);

  /// No description provided for @hotelNeedAsk.
  ///
  /// In en, this message translates to:
  /// **'Do you need a hotel outside the conference dates?'**
  String get hotelNeedAsk;

  /// No description provided for @hotelNeedNo.
  ///
  /// In en, this message translates to:
  /// **'No, I go home'**
  String get hotelNeedNo;

  /// No description provided for @hotelNeedYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, I need a room'**
  String get hotelNeedYes;

  /// No description provided for @hotelNightsSelfNote.
  ///
  /// In en, this message translates to:
  /// **'You are not flying, so enter the nights yourself.'**
  String get hotelNightsSelfNote;

  /// No description provided for @costBarLodgingNeedsFlight.
  ///
  /// In en, this message translates to:
  /// **'Lodging is added once you enter your return flight'**
  String get costBarLodgingNeedsFlight;

  /// No description provided for @cpThemeTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Conference message'**
  String get cpThemeTitleLabel;

  /// No description provided for @cpThemeTitleHint.
  ///
  /// In en, this message translates to:
  /// **'You are the light of the world'**
  String get cpThemeTitleHint;

  /// No description provided for @cpThemeVerseLabel.
  ///
  /// In en, this message translates to:
  /// **'Bible passage'**
  String get cpThemeVerseLabel;

  /// No description provided for @cpThemeVerseHint.
  ///
  /// In en, this message translates to:
  /// **'Matthew 5:14-16'**
  String get cpThemeVerseHint;

  /// No description provided for @regPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get regPhone;

  /// No description provided for @regPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'+54 9 11 1234 5678'**
  String get regPhoneHint;

  /// No description provided for @regPhoneFromBefore.
  ///
  /// In en, this message translates to:
  /// **'From what you entered before — change it if it has changed'**
  String get regPhoneFromBefore;

  /// No description provided for @companionRegistersQ.
  ///
  /// In en, this message translates to:
  /// **'How will this person register?'**
  String get companionRegistersQ;

  /// No description provided for @companionRegistersYes.
  ///
  /// In en, this message translates to:
  /// **'Registers on their own'**
  String get companionRegistersYes;

  /// No description provided for @companionRegistersNo.
  ///
  /// In en, this message translates to:
  /// **'Register here with me'**
  String get companionRegistersNo;

  /// No description provided for @companionRegistersHint.
  ///
  /// In en, this message translates to:
  /// **'Registered here, this entry is their registration — they count for rooms, meals and study groups, and their cost is added to yours. If you choose \"on their own\", they must sign up with their own account.'**
  String get companionRegistersHint;

  /// No description provided for @companionBedQ.
  ///
  /// In en, this message translates to:
  /// **'Does this person need a bed?'**
  String get companionBedQ;

  /// No description provided for @companionBedYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get companionBedYes;

  /// No description provided for @companionBedNo.
  ///
  /// In en, this message translates to:
  /// **'No — shares with me'**
  String get companionBedNo;

  /// No description provided for @companionBedHint.
  ///
  /// In en, this message translates to:
  /// **'Whether they take a place in the room. Preset from age; change it if you like.'**
  String get companionBedHint;

  /// No description provided for @rosterWithCompanion.
  ///
  /// In en, this message translates to:
  /// **'with {names}'**
  String rosterWithCompanion(String names);

  /// No description provided for @expCompanionsCol.
  ///
  /// In en, this message translates to:
  /// **'Companions'**
  String get expCompanionsCol;

  /// No description provided for @mealsPlusCompanions.
  ///
  /// In en, this message translates to:
  /// **'plus {count} children travelling with them'**
  String mealsPlusCompanions(int count);

  /// No description provided for @annTranslated.
  ///
  /// In en, this message translates to:
  /// **'auto-translated · {langs}'**
  String annTranslated(String langs);

  /// No description provided for @annNotTranslated.
  ///
  /// In en, this message translates to:
  /// **'sent as written'**
  String get annNotTranslated;

  /// No description provided for @cpThemeVerseWhy.
  ///
  /// In en, this message translates to:
  /// **'Type this one yourself in each language — a machine turns \"1Pedro 5:2a\" into nonsense.'**
  String get cpThemeVerseWhy;

  /// No description provided for @companionFeeBand.
  ///
  /// In en, this message translates to:
  /// **'Ages {min}–{max} pay {pct}% of the conference fee.'**
  String companionFeeBand(int min, int max, int pct);

  /// No description provided for @companionFeeNone.
  ///
  /// In en, this message translates to:
  /// **'No conference fee at this age.'**
  String get companionFeeNone;

  /// No description provided for @companionFeeShare.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of the conference fee — {amount}'**
  String companionFeeShare(int pct, String amount);

  /// No description provided for @companionFeeSharePending.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of the conference fee. Pick a fee level to see the amount.'**
  String companionFeeSharePending(int pct);

  /// No description provided for @companionFeeFull.
  ///
  /// In en, this message translates to:
  /// **'Full conference fee — {amount}'**
  String companionFeeFull(String amount);

  /// No description provided for @companionFeeFullPending.
  ///
  /// In en, this message translates to:
  /// **'Full conference fee. Pick a fee level to see the amount.'**
  String get companionFeeFullPending;

  /// No description provided for @cpChildFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Children\'s fee'**
  String get cpChildFeeTitle;

  /// No description provided for @cpChildFeeHint.
  ///
  /// In en, this message translates to:
  /// **'Children in this age range pay a share of the fee level their guardian picks. Younger pay nothing; older pay in full.'**
  String get cpChildFeeHint;

  /// No description provided for @cpChildFeeFrom.
  ///
  /// In en, this message translates to:
  /// **'From (age)'**
  String get cpChildFeeFrom;

  /// No description provided for @cpChildFeeTo.
  ///
  /// In en, this message translates to:
  /// **'To (age)'**
  String get cpChildFeeTo;

  /// No description provided for @cpChildFeePct.
  ///
  /// In en, this message translates to:
  /// **'Pays'**
  String get cpChildFeePct;

  /// No description provided for @cpChildFeeBandInvalid.
  ///
  /// In en, this message translates to:
  /// **'Must be at least the starting age'**
  String get cpChildFeeBandInvalid;

  /// No description provided for @cpChildFeePctInvalid.
  ///
  /// In en, this message translates to:
  /// **'100 or less'**
  String get cpChildFeePctInvalid;

  /// No description provided for @cpChildFeeBand.
  ///
  /// In en, this message translates to:
  /// **'Ages {min}–{max} pay {pct}% of the fee.'**
  String cpChildFeeBand(int min, int max, int pct);

  /// No description provided for @cpChildFeeNone.
  ///
  /// In en, this message translates to:
  /// **'Ages {min}–{max} pay nothing.'**
  String cpChildFeeNone(int min, int max);

  /// No description provided for @cpChildFeePreview.
  ///
  /// In en, this message translates to:
  /// **'Ages {min}–{max} pay {pct}% — {amount} at the basic level.'**
  String cpChildFeePreview(int min, int max, int pct, String amount);

  /// No description provided for @cpChildFeeFullFrom.
  ///
  /// In en, this message translates to:
  /// **'From age {age}, the full adult fee.'**
  String cpChildFeeFullFrom(int age);

  /// No description provided for @summaryChildFee.
  ///
  /// In en, this message translates to:
  /// **'Children\'s fee ({count})'**
  String summaryChildFee(int count);

  /// No description provided for @costBarChildFee.
  ///
  /// In en, this message translates to:
  /// **'Includes {amount} for {count} accompanying children'**
  String costBarChildFee(int count, String amount);

  /// International conference headcount: total first, then how many come from outside the host country. base is an already formatted count such as "12 registered"
  ///
  /// In en, this message translates to:
  /// **'{base} ({foreign} from abroad)'**
  String withForeign(String base, int foreign);

  /// 참가자·담당자가 참석을 취소하는 버튼 (076)
  ///
  /// In en, this message translates to:
  /// **'Cancel my attendance'**
  String get cancelAttend;

  /// 취소 확인 창에서 취소하지 않고 닫는 버튼. '취소'라는 말이 두 번 나오면 헷갈려 따로 둔다
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get cancelAttendKeep;

  /// 참가자 본인 취소 확인 창 본문
  ///
  /// In en, this message translates to:
  /// **'Your bed, study group and ride will be released for someone else. What you filled in is kept — if you can come after all, just submit again. Money already paid is not returned automatically; the organizer will contact you.'**
  String get cancelAttendConfirm;

  /// 취소 이유 입력칸
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get cancelAttendReason;

  /// 취소 완료 안내
  ///
  /// In en, this message translates to:
  /// **'Your attendance was cancelled.'**
  String get cancelAttendDone;

  /// 취소한 사람이 요약 화면을 열었을 때 맨 위 안내
  ///
  /// In en, this message translates to:
  /// **'You cancelled your attendance. If you can come after all, submit again below.'**
  String get cancelledBanner;

  /// 담당자가 대신 취소할 때 확인 창
  ///
  /// In en, this message translates to:
  /// **'Cancel {name}\'s attendance? Their bed, study group and ride will be released. Their form and payments are kept, and you can restore them later.'**
  String cancelAdminConfirm(String name);

  /// 명단 화면의 취소자 목록 제목
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledListTitle;

  /// 취소자 목록이 비었을 때
  ///
  /// In en, this message translates to:
  /// **'No one has cancelled.'**
  String get cancelledListEmpty;

  /// 취소를 되돌리는 버튼. 방·조·차량 자리는 돌아오지 않는다
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get cancelRestore;

  /// 취소자 목록 위 안내
  ///
  /// In en, this message translates to:
  /// **'Restored people go back on the list, but need a bed, group and ride again.'**
  String get cancelRestoreHint;

  /// 누가 취소했는지 — 본인
  ///
  /// In en, this message translates to:
  /// **'Cancelled themselves'**
  String get cancelledBySelf;

  /// 누가 취소했는지 — 담당자
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {name}'**
  String cancelledBy(String name);

  /// 취소자가 이미 돈을 냈을 때. amount 는 통화 기호가 붙은 문자열
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} — check refund'**
  String cancelledPaid(String amount);

  /// No description provided for @travelEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit flights & lodging'**
  String get travelEdit;

  /// No description provided for @travelEstimated.
  ///
  /// In en, this message translates to:
  /// **'Not booked yet (expected date)'**
  String get travelEstimated;

  /// No description provided for @travelRemoveFlight.
  ///
  /// In en, this message translates to:
  /// **'Remove this flight'**
  String get travelRemoveFlight;

  /// No description provided for @travelNoFlight.
  ///
  /// In en, this message translates to:
  /// **'No flight'**
  String get travelNoFlight;

  /// No description provided for @travelAddFlight.
  ///
  /// In en, this message translates to:
  /// **'Add flight'**
  String get travelAddFlight;

  /// No description provided for @travelSelfBefore.
  ///
  /// In en, this message translates to:
  /// **'Arranges their own lodging before the conference'**
  String get travelSelfBefore;

  /// No description provided for @travelSelfAfter.
  ///
  /// In en, this message translates to:
  /// **'Arranges their own lodging after the conference'**
  String get travelSelfAfter;

  /// No description provided for @travelNightsFromFlights.
  ///
  /// In en, this message translates to:
  /// **'Nights and the amount due are recalculated from the flights when you save.'**
  String get travelNightsFromFlights;

  /// No description provided for @travelSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved · before {before} nights · after {after} nights · due {total}'**
  String travelSaved(int before, int after, String total);

  /// No description provided for @travelHotelDropped.
  ///
  /// In en, this message translates to:
  /// **'The chosen lodging level could not be used and was cleared. Check their country of residence or the level.'**
  String get travelHotelDropped;

  /// No description provided for @travelTimeNone.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get travelTimeNone;

  /// No description provided for @companionRoomQ.
  ///
  /// In en, this message translates to:
  /// **'Will they share your room?'**
  String get companionRoomQ;

  /// No description provided for @companionRoomSame.
  ///
  /// In en, this message translates to:
  /// **'Yes, same room'**
  String get companionRoomSame;

  /// No description provided for @companionRoomOther.
  ///
  /// In en, this message translates to:
  /// **'No, another room'**
  String get companionRoomOther;

  /// No description provided for @companionRoomHint.
  ///
  /// In en, this message translates to:
  /// **'The cost is the same either way — lodging is priced per person per night. The organizers will arrange the other room.'**
  String get companionRoomHint;

  /// No description provided for @companionRoomSameTag.
  ///
  /// In en, this message translates to:
  /// **'Same room'**
  String get companionRoomSameTag;

  /// No description provided for @companionRoomOtherTag.
  ///
  /// In en, this message translates to:
  /// **'Another room'**
  String get companionRoomOtherTag;

  /// No description provided for @familyCostTitle.
  ///
  /// In en, this message translates to:
  /// **'Total for your group ({count} people)'**
  String familyCostTitle(int count);

  /// No description provided for @familyFeeRow.
  ///
  /// In en, this message translates to:
  /// **'You {self} + companions {others}'**
  String familyFeeRow(String self, String others);

  /// No description provided for @familyHotelTitle.
  ///
  /// In en, this message translates to:
  /// **'Lodging before/after ({heads} people)'**
  String familyHotelTitle(int heads);

  /// No description provided for @familyHotelPerNight.
  ///
  /// In en, this message translates to:
  /// **'{each} per night × {heads} = {all}'**
  String familyHotelPerNight(String each, int heads, String all);

  /// No description provided for @familyHotelNights.
  ///
  /// In en, this message translates to:
  /// **'{nights} nights: {total}'**
  String familyHotelNights(int nights, String total);

  /// No description provided for @familyHotelNoNights.
  ///
  /// In en, this message translates to:
  /// **'The number of nights is calculated once flights are entered.'**
  String get familyHotelNoNights;

  /// No description provided for @familyNow.
  ///
  /// In en, this message translates to:
  /// **'Total with your current choices'**
  String get familyNow;

  /// No description provided for @familySeparateNote.
  ///
  /// In en, this message translates to:
  /// **'Those who register separately ({count}) pay through their own registration.'**
  String familySeparateNote(int count);

  /// No description provided for @hotelEstimateHeads.
  ///
  /// In en, this message translates to:
  /// **'Estimated lodging ({count} people)'**
  String hotelEstimateHeads(int count);

  /// No description provided for @companionStudyQ.
  ///
  /// In en, this message translates to:
  /// **'Will they study in the same group as you?'**
  String get companionStudyQ;

  /// No description provided for @companionStudySame.
  ///
  /// In en, this message translates to:
  /// **'Same group'**
  String get companionStudySame;

  /// No description provided for @companionStudyOther.
  ///
  /// In en, this message translates to:
  /// **'Another group'**
  String get companionStudyOther;

  /// No description provided for @companionStudyNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get companionStudyNone;

  /// No description provided for @companionStudyHint.
  ///
  /// In en, this message translates to:
  /// **'Children aged 5 or under are preset to \"None\". For another group, the organizers will assign one.'**
  String get companionStudyHint;

  /// No description provided for @companionMore.
  ///
  /// In en, this message translates to:
  /// **'More details (Bible name, language, chapter, pickup)'**
  String get companionMore;

  /// No description provided for @companionColName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get companionColName;

  /// No description provided for @companionColAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get companionColAge;

  /// No description provided for @companionColRoom.
  ///
  /// In en, this message translates to:
  /// **'Same room'**
  String get companionColRoom;

  /// No description provided for @companionColBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get companionColBed;

  /// No description provided for @companionColStudy.
  ///
  /// In en, this message translates to:
  /// **'Bible study'**
  String get companionColStudy;

  /// No description provided for @companionColFlight.
  ///
  /// In en, this message translates to:
  /// **'Same flight'**
  String get companionColFlight;

  /// No description provided for @companionColFlightNo.
  ///
  /// In en, this message translates to:
  /// **'Arrival flight'**
  String get companionColFlightNo;

  /// No description provided for @companionColFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get companionColFee;

  /// No description provided for @companionSelfRow.
  ///
  /// In en, this message translates to:
  /// **'Me (main registrant)'**
  String get companionSelfRow;

  /// First row of the companion table: the main registrant, by name.
  ///
  /// In en, this message translates to:
  /// **'{name} (main registrant)'**
  String companionSelfRowNamed(String name);

  /// Shown in the main registrant row under Same room / Study group / Same flight: the others are compared to this person.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get companionReference;

  /// No description provided for @companionOwnRegistration.
  ///
  /// In en, this message translates to:
  /// **'Own registration'**
  String get companionOwnRegistration;

  /// Under a companion's name: this person has their own registration in this event (found by name).
  ///
  /// In en, this message translates to:
  /// **'Registered separately'**
  String get companionRegisteredSeparately;

  /// Under a companion's name: marked to register on their own, but no registration with this name exists yet.
  ///
  /// In en, this message translates to:
  /// **'Not registered yet'**
  String get companionNotRegisteredYet;

  /// No description provided for @companionMakeJoint.
  ///
  /// In en, this message translates to:
  /// **'Register together'**
  String get companionMakeJoint;

  /// No description provided for @companionMakeJointTitle.
  ///
  /// In en, this message translates to:
  /// **'Register {name} together with this registration?'**
  String companionMakeJointTitle(String name);

  /// No description provided for @companionMakeJointBody.
  ///
  /// In en, this message translates to:
  /// **'Only do this if this person has not registered on their own — if they have, they will be charged twice. After this you can edit their age, gender, room, study group and flight here, and their fee is added to this registration.'**
  String get companionMakeJointBody;

  /// No description provided for @companionMakeJointConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get companionMakeJointConfirm;

  /// No description provided for @companionRemoveRow.
  ///
  /// In en, this message translates to:
  /// **'Remove row'**
  String get companionRemoveRow;

  /// No description provided for @companionMaleShort.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get companionMaleShort;

  /// No description provided for @companionFemaleShort.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get companionFemaleShort;

  /// No description provided for @companionRoomSameShort.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get companionRoomSameShort;

  /// No description provided for @companionRoomOtherShort.
  ///
  /// In en, this message translates to:
  /// **'Separate'**
  String get companionRoomOtherShort;

  /// No description provided for @companionBedOwnRoom.
  ///
  /// In en, this message translates to:
  /// **'Own bed (separate room)'**
  String get companionBedOwnRoom;

  /// No description provided for @companionBedUses.
  ///
  /// In en, this message translates to:
  /// **'Own bed'**
  String get companionBedUses;

  /// No description provided for @companionBedShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get companionBedShares;

  /// No description provided for @companionFlightSame.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get companionFlightSame;

  /// No description provided for @companionFlightOther.
  ///
  /// In en, this message translates to:
  /// **'Different'**
  String get companionFlightOther;

  /// No description provided for @companionFeeNeedAge.
  ///
  /// In en, this message translates to:
  /// **'Enter age'**
  String get companionFeeNeedAge;

  /// No description provided for @companionFeeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get companionFeeFree;

  /// No description provided for @companionAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get companionAddRow;

  /// No description provided for @companionTableHint.
  ///
  /// In en, this message translates to:
  /// **'Press Enter on the last row to add another. Entering an age presets the bed, study group and fee. Changes are saved as you type.'**
  String get companionTableHint;

  /// No description provided for @tourCompanionsQ.
  ///
  /// In en, this message translates to:
  /// **'Are your companions joining this tour too?'**
  String get tourCompanionsQ;

  /// No description provided for @tourCompanionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tick only those who are going. The tour price is counted for each person going.'**
  String get tourCompanionsHint;

  /// No description provided for @tourCompanionsGoing.
  ///
  /// In en, this message translates to:
  /// **'Going with you: {names}'**
  String tourCompanionsGoing(String names);

  /// No description provided for @tourCompanionsNone.
  ///
  /// In en, this message translates to:
  /// **'No companions on this tour'**
  String get tourCompanionsNone;

  /// No description provided for @tourCompanionsChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get tourCompanionsChange;

  /// No description provided for @tourCompanionsAge.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String tourCompanionsAge(int age);

  /// No description provided for @tourCostTimes.
  ///
  /// In en, this message translates to:
  /// **'{price} × {count} people = {total}'**
  String tourCostTimes(String price, int count, String total);

  /// No description provided for @peTabBasic.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get peTabBasic;

  /// No description provided for @peTabCompanions.
  ///
  /// In en, this message translates to:
  /// **'Companions'**
  String get peTabCompanions;

  /// No description provided for @peTabTours.
  ///
  /// In en, this message translates to:
  /// **'Tours'**
  String get peTabTours;

  /// No description provided for @peTabTravel.
  ///
  /// In en, this message translates to:
  /// **'Flights & lodging'**
  String get peTabTravel;

  /// No description provided for @pePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment & status'**
  String get pePayment;

  /// No description provided for @peNothingChanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed'**
  String get peNothingChanged;

  /// No description provided for @peSavedTotal.
  ///
  /// In en, this message translates to:
  /// **'Saved — amount due {amount}'**
  String peSavedTotal(String amount);

  /// No description provided for @peTourCompanions.
  ///
  /// In en, this message translates to:
  /// **'Companions going'**
  String get peTourCompanions;

  /// No description provided for @peArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get peArrival;

  /// No description provided for @peDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get peDeparture;

  /// No description provided for @peLodging.
  ///
  /// In en, this message translates to:
  /// **'Extra lodging'**
  String get peLodging;

  /// No description provided for @peNights.
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get peNights;

  /// No description provided for @peNightsValue.
  ///
  /// In en, this message translates to:
  /// **'{before} before · {after} after the retreat'**
  String peNightsValue(int before, int after);

  /// No description provided for @peTotal.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get peTotal;

  /// No description provided for @peOpen.
  ///
  /// In en, this message translates to:
  /// **'Open to edit'**
  String get peOpen;

  /// No description provided for @regStepTourFlights.
  ///
  /// In en, this message translates to:
  /// **'Tour travel'**
  String get regStepTourFlights;

  /// No description provided for @tfIntro.
  ///
  /// In en, this message translates to:
  /// **'Your tours: {tours}. Please add the flights to and from the tour too. If you haven\'t bought the ticket yet, a date is enough. If the tour goes by bus, you can leave this empty.'**
  String tfIntro(String tours);

  /// No description provided for @tfKindOut.
  ///
  /// In en, this message translates to:
  /// **'Flight to the tour'**
  String get tfKindOut;

  /// No description provided for @tfKindReturn.
  ///
  /// In en, this message translates to:
  /// **'Flight back from the tour'**
  String get tfKindReturn;

  /// No description provided for @tfKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other flight'**
  String get tfKindOther;

  /// No description provided for @tfArrivalLeg.
  ///
  /// In en, this message translates to:
  /// **'Flight to the conference'**
  String get tfArrivalLeg;

  /// No description provided for @tfHomeLeg.
  ///
  /// In en, this message translates to:
  /// **'Flight home'**
  String get tfHomeLeg;

  /// No description provided for @tfHomeNextStep.
  ///
  /// In en, this message translates to:
  /// **'You\'ll enter it in the next step'**
  String get tfHomeNextStep;

  /// No description provided for @tfHomeFromTourHint.
  ///
  /// In en, this message translates to:
  /// **'In the next step, enter the flight leaving from the tour\'s airport'**
  String get tfHomeFromTourHint;

  /// No description provided for @tfNotEntered.
  ///
  /// In en, this message translates to:
  /// **'Not entered yet'**
  String get tfNotEntered;

  /// No description provided for @tfDirectHome.
  ///
  /// In en, this message translates to:
  /// **'I go home straight from the tour'**
  String get tfDirectHome;

  /// No description provided for @tfDirectHomeSub.
  ///
  /// In en, this message translates to:
  /// **'I won\'t come back to the conference city'**
  String get tfDirectHomeSub;

  /// No description provided for @tfAddOut.
  ///
  /// In en, this message translates to:
  /// **'Add flight to the tour'**
  String get tfAddOut;

  /// No description provided for @tfAddReturn.
  ///
  /// In en, this message translates to:
  /// **'Add flight back'**
  String get tfAddReturn;

  /// No description provided for @tfAddOther.
  ///
  /// In en, this message translates to:
  /// **'Add another flight (connection, domestic…)'**
  String get tfAddOther;

  /// No description provided for @tfConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get tfConfirmed;

  /// No description provided for @tfNoTicket.
  ///
  /// In en, this message translates to:
  /// **'No ticket yet'**
  String get tfNoTicket;

  /// No description provided for @tfTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get tfTapToEdit;

  /// No description provided for @tfSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get tfSheetTitle;

  /// No description provided for @tfWhichKind.
  ///
  /// In en, this message translates to:
  /// **'Which flight is this?'**
  String get tfWhichKind;

  /// No description provided for @tfTour.
  ///
  /// In en, this message translates to:
  /// **'Tour'**
  String get tfTour;

  /// No description provided for @tfDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get tfDate;

  /// No description provided for @tfTime.
  ///
  /// In en, this message translates to:
  /// **'Time (e.g. 08:10)'**
  String get tfTime;

  /// No description provided for @tfFrom.
  ///
  /// In en, this message translates to:
  /// **'From (airport)'**
  String get tfFrom;

  /// No description provided for @tfTo.
  ///
  /// In en, this message translates to:
  /// **'To (airport)'**
  String get tfTo;

  /// No description provided for @tfNotBooked.
  ///
  /// In en, this message translates to:
  /// **'I haven\'t bought the ticket yet — just the date for now'**
  String get tfNotBooked;

  /// No description provided for @tfNote.
  ///
  /// In en, this message translates to:
  /// **'Note (how you get from the airport, etc.)'**
  String get tfNote;

  /// No description provided for @tfWithCompanions.
  ///
  /// In en, this message translates to:
  /// **'My companions are on the same flight'**
  String get tfWithCompanions;

  /// No description provided for @tfDeleteLeg.
  ///
  /// In en, this message translates to:
  /// **'Remove flight'**
  String get tfDeleteLeg;

  /// No description provided for @tfNeedSomething.
  ///
  /// In en, this message translates to:
  /// **'Enter a date or a flight number'**
  String get tfNeedSomething;

  /// No description provided for @tfSaved.
  ///
  /// In en, this message translates to:
  /// **'Tour travel saved'**
  String get tfSaved;

  /// No description provided for @tfNoLegs.
  ///
  /// In en, this message translates to:
  /// **'No flights entered'**
  String get tfNoLegs;

  /// No description provided for @tfmTitle.
  ///
  /// In en, this message translates to:
  /// **'Tour travel schedule'**
  String get tfmTitle;

  /// No description provided for @tfmAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tfmAll;

  /// No description provided for @tfmDirect.
  ///
  /// In en, this message translates to:
  /// **'Home from tour'**
  String get tfmDirect;

  /// No description provided for @tfmMissing.
  ///
  /// In en, this message translates to:
  /// **'Of {total} people on tours, {ret} haven\'t entered the flight back and {home} haven\'t entered the flight home.'**
  String tfmMissing(int total, int ret, int home);

  /// No description provided for @tfmShowNames.
  ///
  /// In en, this message translates to:
  /// **'See who'**
  String get tfmShowNames;

  /// No description provided for @tfmDirectFrom.
  ///
  /// In en, this message translates to:
  /// **'Leaves from {airport} · no pickup'**
  String tfmDirectFrom(String airport);

  /// No description provided for @tfmDateOnly.
  ///
  /// In en, this message translates to:
  /// **'Date only · time unknown'**
  String get tfmDateOnly;

  /// No description provided for @tfmNoDate.
  ///
  /// In en, this message translates to:
  /// **'Date unknown'**
  String get tfmNoDate;

  /// No description provided for @tfmEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has entered a tour flight yet.'**
  String get tfmEmpty;

  /// No description provided for @tfmMissingReturn.
  ///
  /// In en, this message translates to:
  /// **'Missing flight back'**
  String get tfmMissingReturn;

  /// No description provided for @tfmMissingHome.
  ///
  /// In en, this message translates to:
  /// **'Missing flight home'**
  String get tfmMissingHome;

  /// No description provided for @dashRosterMenu.
  ///
  /// In en, this message translates to:
  /// **'Participants · edit details'**
  String get dashRosterMenu;

  /// No description provided for @dashRosterMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Open anyone to fix name, companions, tours and flights'**
  String get dashRosterMenuSub;

  /// No description provided for @peOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a name to edit their details'**
  String get peOpenHint;

  /// No description provided for @cxTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel your attendance?'**
  String get cxTitle;

  /// No description provided for @cxTitleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Cancel {name}\'s attendance?'**
  String cxTitleAdmin(String name);

  /// No description provided for @cxWho.
  ///
  /// In en, this message translates to:
  /// **'Who can\'t come?'**
  String get cxWho;

  /// No description provided for @cxWhoAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone ({count} people)'**
  String cxWhoAll(int count);

  /// No description provided for @cxWhoSome.
  ///
  /// In en, this message translates to:
  /// **'Only some of the companions'**
  String get cxWhoSome;

  /// No description provided for @cxWhoSomeHint.
  ///
  /// In en, this message translates to:
  /// **'If only some can\'t come, don\'t cancel — edit the registration and remove them. The total goes down too.'**
  String get cxWhoSomeHint;

  /// No description provided for @cxWhoSomeHintAdmin.
  ///
  /// In en, this message translates to:
  /// **'If only some can\'t come, don\'t cancel — remove them in the Companions tab.'**
  String get cxWhoSomeHintAdmin;

  /// No description provided for @cxGoEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the registration'**
  String get cxGoEdit;

  /// No description provided for @cxWhatHappens.
  ///
  /// In en, this message translates to:
  /// **'If you cancel'**
  String get cxWhatHappens;

  /// No description provided for @cxEffectSeats.
  ///
  /// In en, this message translates to:
  /// **'The rooms, Bible study group and vehicle seats held for you go to others.'**
  String get cxEffectSeats;

  /// No description provided for @cxEffectKeep.
  ///
  /// In en, this message translates to:
  /// **'What you entered stays. If you can come after all, just tap \"Attend again\".'**
  String get cxEffectKeep;

  /// No description provided for @cxEffectKeepAdmin.
  ///
  /// In en, this message translates to:
  /// **'The registration and payment record stay, and it can be restored later.'**
  String get cxEffectKeepAdmin;

  /// No description provided for @cxEffectMoney.
  ///
  /// In en, this message translates to:
  /// **'The {amount} you paid is not returned automatically. An organizer will contact you.'**
  String cxEffectMoney(String amount);

  /// No description provided for @cxEffectMoneyAdmin.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}. After returning it, tap \"Refunded\" under Cancelled.'**
  String cxEffectMoneyAdmin(String amount);

  /// No description provided for @cxReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get cxReasonTitle;

  /// No description provided for @cxReasonHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get cxReasonHealth;

  /// No description provided for @cxReasonSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule conflict'**
  String get cxReasonSchedule;

  /// No description provided for @cxReasonCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cxReasonCost;

  /// No description provided for @cxReasonVisa.
  ///
  /// In en, this message translates to:
  /// **'Visa / passport'**
  String get cxReasonVisa;

  /// No description provided for @cxReasonFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get cxReasonFamily;

  /// No description provided for @cxReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cxReasonOther;

  /// No description provided for @cxNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Message for the organizers'**
  String get cxNoteLabel;

  /// No description provided for @cxNoteLabelAdmin.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get cxNoteLabelAdmin;

  /// No description provided for @cxConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel for {count}'**
  String cxConfirm(int count);

  /// No description provided for @cxDoneAdmin.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {name}\'s attendance.'**
  String cxDoneAdmin(String name);

  /// No description provided for @myRegTitle.
  ///
  /// In en, this message translates to:
  /// **'My conferences'**
  String get myRegTitle;

  /// No description provided for @myRegSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get myRegSubmitted;

  /// No description provided for @myRegDraft.
  ///
  /// In en, this message translates to:
  /// **'Not submitted yet'**
  String get myRegDraft;

  /// No description provided for @myRegPayConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get myRegPayConfirmed;

  /// No description provided for @myRegPayPending.
  ///
  /// In en, this message translates to:
  /// **'Payment being checked'**
  String get myRegPayPending;

  /// No description provided for @myRegHeads.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String myRegHeads(int count);

  /// No description provided for @myRegOpen.
  ///
  /// In en, this message translates to:
  /// **'View · edit registration'**
  String get myRegOpen;

  /// No description provided for @myRegCantGo.
  ///
  /// In en, this message translates to:
  /// **'Can\'t make it?'**
  String get myRegCantGo;

  /// No description provided for @myRegCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled · {date}'**
  String myRegCancelled(String date);

  /// No description provided for @myRegReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String myRegReason(String reason);

  /// No description provided for @myRegRefundWaiting.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} — refund pending'**
  String myRegRefundWaiting(String amount);

  /// No description provided for @myRegRefunded.
  ///
  /// In en, this message translates to:
  /// **'{amount} refunded · {date}'**
  String myRegRefunded(String amount, String date);

  /// No description provided for @myRegRejoin.
  ///
  /// In en, this message translates to:
  /// **'Attend again'**
  String get myRegRejoin;

  /// No description provided for @myRegRejoinHint.
  ///
  /// In en, this message translates to:
  /// **'Your registration is submitted again as it was. The organizers will assign room, group and vehicle again.'**
  String get myRegRejoinHint;

  /// No description provided for @myRegRejoinDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re attending again.'**
  String get myRegRejoinDone;

  /// No description provided for @cxlToRefund.
  ///
  /// In en, this message translates to:
  /// **'To refund'**
  String get cxlToRefund;

  /// No description provided for @cxlToRefundSub.
  ///
  /// In en, this message translates to:
  /// **'{count} people left'**
  String cxlToRefundSub(int count);

  /// No description provided for @cxlFreed.
  ///
  /// In en, this message translates to:
  /// **'Places freed'**
  String get cxlFreed;

  /// No description provided for @cxlPaidWaiting.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} · not refunded'**
  String cxlPaidWaiting(String amount);

  /// No description provided for @cxlRefunded.
  ///
  /// In en, this message translates to:
  /// **'{amount} refunded · {date}'**
  String cxlRefunded(String amount, String date);

  /// No description provided for @cxlMarkRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get cxlMarkRefund;

  /// No description provided for @cxlMarkRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as refunded'**
  String get cxlMarkRefundTitle;

  /// No description provided for @cxlRefundAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount returned'**
  String get cxlRefundAmount;

  /// No description provided for @cxlUndoRefund.
  ///
  /// In en, this message translates to:
  /// **'Undo refund mark'**
  String get cxlUndoRefund;

  /// No description provided for @cxlLog.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get cxlLog;

  /// No description provided for @cxlLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get cxlLogEmpty;

  /// No description provided for @cxlActCancel.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get cxlActCancel;

  /// No description provided for @cxlActRestore.
  ///
  /// In en, this message translates to:
  /// **'restored'**
  String get cxlActRestore;

  /// No description provided for @cxlActResubmit.
  ///
  /// In en, this message translates to:
  /// **'submitted again'**
  String get cxlActResubmit;

  /// No description provided for @cxlActRefund.
  ///
  /// In en, this message translates to:
  /// **'marked refunded {amount}'**
  String cxlActRefund(String amount);

  /// No description provided for @cxlActRefundUndo.
  ///
  /// In en, this message translates to:
  /// **'removed refund mark'**
  String get cxlActRefundUndo;

  /// No description provided for @cxlRoleSelf.
  ///
  /// In en, this message translates to:
  /// **'themselves'**
  String get cxlRoleSelf;

  /// No description provided for @cxlRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'creator'**
  String get cxlRoleOwner;

  /// No description provided for @cxlRoleCoAdmin.
  ///
  /// In en, this message translates to:
  /// **'co-admin'**
  String get cxlRoleCoAdmin;

  /// No description provided for @cxlRoleDirector.
  ///
  /// In en, this message translates to:
  /// **'director'**
  String get cxlRoleDirector;

  /// No description provided for @dashCancelledMenu.
  ///
  /// In en, this message translates to:
  /// **'Cancelled · history'**
  String get dashCancelledMenu;

  /// No description provided for @dashCancelledMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Refunds, restores, and who cancelled'**
  String get dashCancelledMenuSub;

  /// No description provided for @arrSumTitle.
  ///
  /// In en, this message translates to:
  /// **'People arriving'**
  String get arrSumTitle;

  /// No description provided for @arrSumHeadsNote.
  ///
  /// In en, this message translates to:
  /// **'Counts companions on the same flight.'**
  String get arrSumHeadsNote;

  /// No description provided for @arrSumConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Ticket confirmed'**
  String get arrSumConfirmed;

  /// No description provided for @arrSumEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated (no ticket yet)'**
  String get arrSumEstimated;

  /// No description provided for @arrSumEstShort.
  ///
  /// In en, this message translates to:
  /// **'{count} est.'**
  String arrSumEstShort(int count);

  /// No description provided for @arrSumOtherFlight.
  ///
  /// In en, this message translates to:
  /// **'{count} companions come on another flight and are not counted.'**
  String arrSumOtherFlight(int count);

  /// No description provided for @arrSumByAirport.
  ///
  /// In en, this message translates to:
  /// **'By airport'**
  String get arrSumByAirport;

  /// No description provided for @arrSumByDay.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get arrSumByDay;

  /// No description provided for @arrSumNoAirport.
  ///
  /// In en, this message translates to:
  /// **'No airport'**
  String get arrSumNoAirport;

  /// No description provided for @arrSumNoDay.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get arrSumNoDay;

  /// No description provided for @sumWantingBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{regs} registrations · {companions} companions'**
  String sumWantingBreakdown(int regs, int companions);

  /// No description provided for @dashStatTotalInclCompanions.
  ///
  /// In en, this message translates to:
  /// **'{regs} registrations + {companions} companions'**
  String dashStatTotalInclCompanions(int regs, int companions);

  /// No description provided for @xlsMenuAll.
  ///
  /// In en, this message translates to:
  /// **'All tables in one Excel file'**
  String get xlsMenuAll;

  /// No description provided for @xlsMenuAllSub.
  ///
  /// In en, this message translates to:
  /// **'One sheet per table'**
  String get xlsMenuAllSub;

  /// No description provided for @xlsMenuOne.
  ///
  /// In en, this message translates to:
  /// **'One table at a time'**
  String get xlsMenuOne;

  /// No description provided for @xlsMaking.
  ///
  /// In en, this message translates to:
  /// **'Building the Excel file…'**
  String get xlsMaking;

  /// No description provided for @xlsSheetSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get xlsSheetSummary;

  /// No description provided for @xlsSheetCompanions.
  ///
  /// In en, this message translates to:
  /// **'Companions'**
  String get xlsSheetCompanions;

  /// No description provided for @xlsSheetServiceRoles.
  ///
  /// In en, this message translates to:
  /// **'Service roles'**
  String get xlsSheetServiceRoles;

  /// No description provided for @xlsSheetDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure flights'**
  String get xlsSheetDeparture;

  /// No description provided for @xlsColPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get xlsColPrimary;

  /// No description provided for @xlsColSeparate.
  ///
  /// In en, this message translates to:
  /// **'Registers separately'**
  String get xlsColSeparate;

  /// No description provided for @xlsColSameFlight.
  ///
  /// In en, this message translates to:
  /// **'Same flight'**
  String get xlsColSameFlight;

  /// No description provided for @xlsColPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get xlsColPaid;

  /// No description provided for @xlsColTour.
  ///
  /// In en, this message translates to:
  /// **'Tour'**
  String get xlsColTour;

  /// No description provided for @xlsColKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get xlsColKind;

  /// No description provided for @xlsKindSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get xlsKindSelf;

  /// No description provided for @xlsKindCompanion.
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get xlsKindCompanion;

  /// No description provided for @xlsColResources.
  ///
  /// In en, this message translates to:
  /// **'Can help with'**
  String get xlsColResources;

  /// No description provided for @xlsColNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get xlsColNote;

  /// No description provided for @xlsColRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get xlsColRole;

  /// No description provided for @xlsColStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get xlsColStatus;

  /// No description provided for @xlsColLead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get xlsColLead;

  /// No description provided for @xlsColHeads.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get xlsColHeads;

  /// No description provided for @xlsColFlight.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get xlsColFlight;

  /// No description provided for @xlsColAirport.
  ///
  /// In en, this message translates to:
  /// **'Airport'**
  String get xlsColAirport;

  /// No description provided for @xlsColAirportAsTyped.
  ///
  /// In en, this message translates to:
  /// **'Airport (as typed)'**
  String get xlsColAirportAsTyped;

  /// No description provided for @xlsColTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get xlsColTime;

  /// No description provided for @xlsColTicket.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get xlsColTicket;

  /// No description provided for @xlsColCancelledAt.
  ///
  /// In en, this message translates to:
  /// **'Cancelled on'**
  String get xlsColCancelledAt;

  /// No description provided for @xlsColCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by'**
  String get xlsColCancelledBy;

  /// No description provided for @xlsColReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get xlsColReason;

  /// No description provided for @xlsColRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get xlsColRefunded;

  /// No description provided for @xlsColItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get xlsColItem;

  /// No description provided for @xlsColValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get xlsColValue;

  /// No description provided for @xlsSumPeople.
  ///
  /// In en, this message translates to:
  /// **'Total people (incl. companions)'**
  String get xlsSumPeople;

  /// No description provided for @xlsSumRegs.
  ///
  /// In en, this message translates to:
  /// **'Registrations'**
  String get xlsSumRegs;

  /// No description provided for @xlsSumCompanions.
  ///
  /// In en, this message translates to:
  /// **'Companions coming along'**
  String get xlsSumCompanions;

  /// No description provided for @xlsSumForeign.
  ///
  /// In en, this message translates to:
  /// **'From abroad (incl. companions)'**
  String get xlsSumForeign;

  /// No description provided for @xlsYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get xlsYes;

  /// No description provided for @xlsSumTour.
  ///
  /// In en, this message translates to:
  /// **'Tour · {name}'**
  String xlsSumTour(String name);

  /// No description provided for @xlsSumArrAirport.
  ///
  /// In en, this message translates to:
  /// **'Arrival airport · {name}'**
  String xlsSumArrAirport(String name);

  /// No description provided for @xlsSumArrDay.
  ///
  /// In en, this message translates to:
  /// **'Arrival date · {name}'**
  String xlsSumArrDay(String name);

  /// No description provided for @rosterTitle.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get rosterTitle;

  /// No description provided for @rosterAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a registration'**
  String get rosterAddTitle;

  /// No description provided for @rosterAddBody.
  ///
  /// In en, this message translates to:
  /// **'Create a registration for someone who cannot use the app. Fill in country, branch, flights, companions and payment in the window that opens next.'**
  String get rosterAddBody;

  /// No description provided for @rosterAddEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get rosterAddEmail;

  /// No description provided for @rosterAddEmailHint.
  ///
  /// In en, this message translates to:
  /// **'If given, this registration joins their account when they sign in with this email.'**
  String get rosterAddEmailHint;

  /// No description provided for @rosterAddCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get rosterAddCreate;

  /// No description provided for @rosterAddDupTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is already registered'**
  String rosterAddDupTitle(String name);

  /// No description provided for @rosterAddDupBody.
  ///
  /// In en, this message translates to:
  /// **'Creating the same person again counts them and their fee twice. Create a new one only if this is a different person with the same name.'**
  String get rosterAddDupBody;

  /// No description provided for @rosterAddDupOpen.
  ///
  /// In en, this message translates to:
  /// **'Open that registration'**
  String get rosterAddDupOpen;

  /// No description provided for @rosterAddDupCreate.
  ///
  /// In en, this message translates to:
  /// **'Different person, create'**
  String get rosterAddDupCreate;

  /// No description provided for @rosterAddAccountExists.
  ///
  /// In en, this message translates to:
  /// **'The account with this email is already registered. Opening that registration.'**
  String get rosterAddAccountExists;

  /// No description provided for @rosterViewAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get rosterViewAll;

  /// No description provided for @rosterViewArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrivals'**
  String get rosterViewArrival;

  /// No description provided for @rosterViewDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departures'**
  String get rosterViewDeparture;

  /// No description provided for @rosterViewPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get rosterViewPayments;

  /// No description provided for @rosterViewMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get rosterViewMeals;

  /// No description provided for @depSumTitle.
  ///
  /// In en, this message translates to:
  /// **'People departing'**
  String get depSumTitle;

  /// No description provided for @rosterHostExcluded.
  ///
  /// In en, this message translates to:
  /// **'{count} from the host country ({country}) are left out of this table.'**
  String rosterHostExcluded(String country, int count);

  /// No description provided for @flxTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get flxTotal;

  /// No description provided for @flxColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get flxColDate;

  /// No description provided for @flxColAirports.
  ///
  /// In en, this message translates to:
  /// **'By airport'**
  String get flxColAirports;

  /// No description provided for @flxSheetBySlot.
  ///
  /// In en, this message translates to:
  /// **'By date and time'**
  String get flxSheetBySlot;

  /// No description provided for @flxColPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get flxColPeople;

  /// No description provided for @flxNoTime.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get flxNoTime;

  /// No description provided for @flxSheetList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get flxSheetList;

  /// No description provided for @annToCountry.
  ///
  /// In en, this message translates to:
  /// **'One country'**
  String get annToCountry;

  /// No description provided for @annPickCountry.
  ///
  /// In en, this message translates to:
  /// **'Which country?'**
  String get annPickCountry;

  /// No description provided for @annWhere.
  ///
  /// In en, this message translates to:
  /// **'Recipients read it under Announcements on the app home. A push also goes to phones that allow notifications.'**
  String get annWhere;

  /// No description provided for @annReadOf.
  ///
  /// In en, this message translates to:
  /// **'{read} of {total} read'**
  String annReadOf(int read, int total);

  /// No description provided for @annPushed.
  ///
  /// In en, this message translates to:
  /// **'push to {count} devices'**
  String annPushed(int count);

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get inboxTitle;

  /// No description provided for @inboxNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String inboxNew(int count);

  /// No description provided for @inboxMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get inboxMarkAll;

  /// No description provided for @inboxShowAll.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String inboxShowAll(int count);

  /// No description provided for @svcByTask.
  ///
  /// In en, this message translates to:
  /// **'By task'**
  String get svcByTask;

  /// No description provided for @svcByPerson.
  ///
  /// In en, this message translates to:
  /// **'By person'**
  String get svcByPerson;

  /// No description provided for @svcTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String svcTaskCount(int count);

  /// No description provided for @annStepWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get annStepWho;

  /// No description provided for @annStepWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get annStepWhat;

  /// No description provided for @annGroupEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get annGroupEveryone;

  /// No description provided for @annGroupPick.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get annGroupPick;

  /// No description provided for @annGroupTodo.
  ///
  /// In en, this message translates to:
  /// **'Still have something to do'**
  String get annGroupTodo;

  /// No description provided for @annWillReach.
  ///
  /// In en, this message translates to:
  /// **'{who} · goes to {count}'**
  String annWillReach(String who, int count);

  /// No description provided for @annPushNote.
  ///
  /// In en, this message translates to:
  /// **'{count} get a phone alert · the rest read it in the app\'s notices'**
  String annPushNote(int count);

  /// No description provided for @annNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody would receive this'**
  String get annNobody;

  /// No description provided for @annPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose where to send it'**
  String get annPickFirst;

  /// No description provided for @annAutoTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translated automatically into each reader\'s language'**
  String get annAutoTranslate;

  /// No description provided for @annPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'This is how it looks to them'**
  String get annPreviewTitle;

  /// No description provided for @annPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your notice appears here'**
  String get annPreviewEmpty;

  /// No description provided for @annPreviewFrom.
  ///
  /// In en, this message translates to:
  /// **'Mana · Notice · now'**
  String get annPreviewFrom;

  /// No description provided for @annSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {count}'**
  String annSendTo(int count);

  /// No description provided for @rtDday.
  ///
  /// In en, this message translates to:
  /// **'D-{days}'**
  String rtDday(int days);

  /// No description provided for @rtStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String rtStartsOn(String date);

  /// No description provided for @rtSeeYou.
  ///
  /// In en, this message translates to:
  /// **'See you soon'**
  String get rtSeeYou;

  /// No description provided for @rtDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String rtDayOf(int day);

  /// No description provided for @rtRoom.
  ///
  /// In en, this message translates to:
  /// **'My room'**
  String get rtRoom;

  /// No description provided for @rtGroup.
  ///
  /// In en, this message translates to:
  /// **'My group'**
  String get rtGroup;

  /// No description provided for @rtService.
  ///
  /// In en, this message translates to:
  /// **'My service'**
  String get rtService;

  /// No description provided for @rtNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get rtNotYet;

  /// No description provided for @rtRoommates.
  ///
  /// In en, this message translates to:
  /// **'Sharing the room'**
  String get rtRoommates;

  /// No description provided for @rtFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor {floor}'**
  String rtFloor(String floor);

  /// No description provided for @rtGroupMeetsAt.
  ///
  /// In en, this message translates to:
  /// **'Group meets at: {place}'**
  String rtGroupMeetsAt(String place);

  /// No description provided for @myHomeButton.
  ///
  /// In en, this message translates to:
  /// **'View my home screen'**
  String get myHomeButton;

  /// No description provided for @myHomeButtonSub.
  ///
  /// In en, this message translates to:
  /// **'My retreat schedule, group and room'**
  String get myHomeButtonSub;

  /// No description provided for @myHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'My home screen'**
  String get myHomeTitle;

  /// No description provided for @myHomeEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not registered for an upcoming retreat yet.'**
  String get myHomeEmpty;

  /// No description provided for @rtRoomAlone.
  ///
  /// In en, this message translates to:
  /// **'No one else is in this room yet'**
  String get rtRoomAlone;

  /// No description provided for @rtRoomFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor {floor}'**
  String rtRoomFloor(String floor);

  /// No description provided for @rtGroupMembers.
  ///
  /// In en, this message translates to:
  /// **'Group members'**
  String get rtGroupMembers;

  /// No description provided for @rtGroupAlone.
  ///
  /// In en, this message translates to:
  /// **'No one else is in this group yet'**
  String get rtGroupAlone;

  /// No description provided for @rtGroupLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get rtGroupLeader;

  /// No description provided for @rtGroupPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get rtGroupPlace;

  /// No description provided for @rtTapTwiceHint.
  ///
  /// In en, this message translates to:
  /// **'Double-tap a button to see roommates or group members'**
  String get rtTapTwiceHint;

  /// No description provided for @rtProgram.
  ///
  /// In en, this message translates to:
  /// **'Retreat program'**
  String get rtProgram;

  /// No description provided for @rtFullSchedule.
  ///
  /// In en, this message translates to:
  /// **'Full schedule'**
  String get rtFullSchedule;

  /// No description provided for @rtNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'The schedule hasn\'t been posted yet'**
  String get rtNoSchedule;

  /// No description provided for @rtAssignPending.
  ///
  /// In en, this message translates to:
  /// **'Your room and study group will appear here once they are published'**
  String get rtAssignPending;

  /// No description provided for @crqButton.
  ///
  /// In en, this message translates to:
  /// **'Request a change'**
  String get crqButton;

  /// No description provided for @crqTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to change?'**
  String get crqTitle;

  /// No description provided for @crqPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only the organizers see this. The person you name is not told.'**
  String get crqPrivacyNote;

  /// No description provided for @crqSectionGroup.
  ///
  /// In en, this message translates to:
  /// **'Bible study'**
  String get crqSectionGroup;

  /// No description provided for @crqSectionRoom.
  ///
  /// In en, this message translates to:
  /// **'Lodging'**
  String get crqSectionRoom;

  /// No description provided for @crqLanguage.
  ///
  /// In en, this message translates to:
  /// **'I\'d like to change my language'**
  String get crqLanguage;

  /// No description provided for @crqWith.
  ///
  /// In en, this message translates to:
  /// **'I\'d like to be with someone'**
  String get crqWith;

  /// No description provided for @crqLanguagePick.
  ///
  /// In en, this message translates to:
  /// **'Choose the language you want to study in'**
  String get crqLanguagePick;

  /// No description provided for @crqWithName.
  ///
  /// In en, this message translates to:
  /// **'Name of the person'**
  String get crqWithName;

  /// No description provided for @crqNote.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get crqNote;

  /// No description provided for @crqSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get crqSend;

  /// No description provided for @crqSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to the organizers'**
  String get crqSent;

  /// No description provided for @crqMine.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get crqMine;

  /// No description provided for @crqStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Not reviewed yet'**
  String get crqStatusOpen;

  /// No description provided for @crqStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get crqStatusDone;

  /// No description provided for @crqStatusDismissed.
  ///
  /// In en, this message translates to:
  /// **'Not applied'**
  String get crqStatusDismissed;

  /// No description provided for @crqWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get crqWithdraw;

  /// No description provided for @crqSummaryLanguage.
  ///
  /// In en, this message translates to:
  /// **'Bible study language → {languages}'**
  String crqSummaryLanguage(String languages);

  /// No description provided for @crqSummaryWithGroup.
  ///
  /// In en, this message translates to:
  /// **'Bible study group: with {name}'**
  String crqSummaryWithGroup(String name);

  /// No description provided for @crqSummaryWithRoom.
  ///
  /// In en, this message translates to:
  /// **'Lodging: with {name}'**
  String crqSummaryWithRoom(String name);

  /// No description provided for @crqNeedLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one language'**
  String get crqNeedLanguage;

  /// No description provided for @crqNeedName.
  ///
  /// In en, this message translates to:
  /// **'Please write a name'**
  String get crqNeedName;

  /// No description provided for @asnPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get asnPublish;

  /// No description provided for @asnPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get asnPublished;

  /// No description provided for @asnUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get asnUnpublish;

  /// No description provided for @asnPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Show groups and rooms to attendees?'**
  String get asnPublishTitle;

  /// No description provided for @asnPublishBody.
  ///
  /// In en, this message translates to:
  /// **'Attendees will see their group, group members, room and roommates on their home screen right away, even before the two days before the retreat.'**
  String get asnPublishBody;

  /// No description provided for @asnUnpublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpublish?'**
  String get asnUnpublishTitle;

  /// No description provided for @asnUnpublishBody.
  ///
  /// In en, this message translates to:
  /// **'Groups and rooms will be hidden from attendees\' home screen again.'**
  String get asnUnpublishBody;

  /// No description provided for @asnRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Change requests'**
  String get asnRequestsTitle;

  /// No description provided for @asnRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Requests left by attendees. The person named is not told. You only see requests for your area (groups or rooms).'**
  String get asnRequestsHint;

  /// No description provided for @asnRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get asnRequestsEmpty;

  /// No description provided for @asnMultiLangPick.
  ///
  /// In en, this message translates to:
  /// **'Several languages — please choose'**
  String get asnMultiLangPick;

  /// No description provided for @rtArrivalMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your arrival time is missing'**
  String get rtArrivalMissingTitle;

  /// No description provided for @rtArrivalMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Add what time you land on {date} so someone can wait for you at the airport.'**
  String rtArrivalMissingBody(String date);

  /// No description provided for @rtArrivalFix.
  ///
  /// In en, this message translates to:
  /// **'Add arrival time'**
  String get rtArrivalFix;

  /// No description provided for @rtSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get rtSchedule;

  /// No description provided for @rtLibrary.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get rtLibrary;

  /// No description provided for @rtGettingThere.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get rtGettingThere;

  /// No description provided for @rtToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rtToday;

  /// No description provided for @rtNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get rtNext;

  /// No description provided for @rtNow.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get rtNow;

  /// No description provided for @rtInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Starts in {minutes} min'**
  String rtInMinutes(int minutes);

  /// No description provided for @rtDoneToday.
  ///
  /// In en, this message translates to:
  /// **'That\'s all for today'**
  String get rtDoneToday;

  /// No description provided for @annSpecialToggle.
  ///
  /// In en, this message translates to:
  /// **'Show full screen and ask for “Got it”'**
  String get annSpecialToggle;

  /// No description provided for @annSpecialHint.
  ///
  /// In en, this message translates to:
  /// **'It covers the app until each person taps Got it. Use it only for what everyone must know.'**
  String get annSpecialHint;

  /// No description provided for @annSpecialBadge.
  ///
  /// In en, this message translates to:
  /// **'Special message'**
  String get annSpecialBadge;

  /// No description provided for @annAckOf.
  ///
  /// In en, this message translates to:
  /// **'{ack} of {total} confirmed'**
  String annAckOf(int ack, int total);

  /// No description provided for @annShowUnacked.
  ///
  /// In en, this message translates to:
  /// **'See the {count} who haven\'t'**
  String annShowUnacked(int count);

  /// No description provided for @annUnackedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed yet'**
  String get annUnackedTitle;

  /// No description provided for @spHeader.
  ///
  /// In en, this message translates to:
  /// **'Special message · {program}'**
  String spHeader(String program);

  /// No description provided for @spGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get spGotIt;

  /// No description provided for @spGotItNote.
  ///
  /// In en, this message translates to:
  /// **'The organizers will see that you confirmed.'**
  String get spGotItNote;

  /// No description provided for @rtArrivalDay.
  ///
  /// In en, this message translates to:
  /// **'Arrival day'**
  String get rtArrivalDay;

  /// No description provided for @rtDepartureDay.
  ///
  /// In en, this message translates to:
  /// **'Departure day'**
  String get rtDepartureDay;

  /// No description provided for @rtLands.
  ///
  /// In en, this message translates to:
  /// **'Lands {time}'**
  String rtLands(String time);

  /// No description provided for @rtTakesOff.
  ///
  /// In en, this message translates to:
  /// **'Departs {time}'**
  String rtTakesOff(String time);

  /// No description provided for @rtTimeUnknown.
  ///
  /// In en, this message translates to:
  /// **'time not set'**
  String get rtTimeUnknown;

  /// No description provided for @rtRideLeaves.
  ///
  /// In en, this message translates to:
  /// **'Your ride leaves at {time}'**
  String rtRideLeaves(String time);

  /// No description provided for @rtMeetPoint.
  ///
  /// In en, this message translates to:
  /// **'Where to meet'**
  String get rtMeetPoint;

  /// No description provided for @rtVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get rtVehicle;

  /// No description provided for @rtDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get rtDriver;

  /// No description provided for @rtRidingWith.
  ///
  /// In en, this message translates to:
  /// **'{count} others in the same car'**
  String rtRidingWith(int count);

  /// No description provided for @rtCallDriver.
  ///
  /// In en, this message translates to:
  /// **'Call the driver'**
  String get rtCallDriver;

  /// No description provided for @rtNoRideYet.
  ///
  /// In en, this message translates to:
  /// **'Your ride hasn\'t been assigned yet. The organizers will let you know.'**
  String get rtNoRideYet;

  /// No description provided for @colArrDate.
  ///
  /// In en, this message translates to:
  /// **'Arrival date'**
  String get colArrDate;

  /// No description provided for @colArrTime.
  ///
  /// In en, this message translates to:
  /// **'Arrival time'**
  String get colArrTime;

  /// No description provided for @colDepDate.
  ///
  /// In en, this message translates to:
  /// **'Departure date'**
  String get colDepDate;

  /// No description provided for @colDepTime.
  ///
  /// In en, this message translates to:
  /// **'Departure time'**
  String get colDepTime;

  /// No description provided for @colFlightNo.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get colFlightNo;

  /// No description provided for @colArrivalCare.
  ///
  /// In en, this message translates to:
  /// **'Pickup · Lodging'**
  String get colArrivalCare;

  /// No description provided for @carePickupBy.
  ///
  /// In en, this message translates to:
  /// **'Pickup by'**
  String get carePickupBy;

  /// No description provided for @careLodging.
  ///
  /// In en, this message translates to:
  /// **'Lodging'**
  String get careLodging;

  /// No description provided for @careEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup and lodging: {name}'**
  String careEditTitle(String name);

  /// No description provided for @carePickupHint.
  ///
  /// In en, this message translates to:
  /// **'Who goes to the airport'**
  String get carePickupHint;

  /// No description provided for @careLodgingHint.
  ///
  /// In en, this message translates to:
  /// **'Hotel, host home, retreat venue…'**
  String get careLodgingHint;

  /// No description provided for @careSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get careSaveFailed;

  /// No description provided for @rosterCompanionOf.
  ///
  /// In en, this message translates to:
  /// **'with {name}'**
  String rosterCompanionOf(String name);

  /// No description provided for @asnDemandCouple.
  ///
  /// In en, this message translates to:
  /// **'Couple/family room: {people} people ({units} households)'**
  String asnDemandCouple(int people, int units);

  /// No description provided for @asnDemandDorm.
  ///
  /// In en, this message translates to:
  /// **'Shared room: {people} people'**
  String asnDemandDorm(int people);

  /// No description provided for @asnCoupleRoomCount.
  ///
  /// In en, this message translates to:
  /// **'Couple rooms: {count} ({beds} beds)'**
  String asnCoupleRoomCount(int count, int beds);

  /// No description provided for @asnFamilyRoomCount.
  ///
  /// In en, this message translates to:
  /// **'Family rooms: {count} ({beds} beds)'**
  String asnFamilyRoomCount(int count, int beds);

  /// No description provided for @asnMixedShort.
  ///
  /// In en, this message translates to:
  /// **'{beds} couple/family beds short'**
  String asnMixedShort(int beds);

  /// No description provided for @colGreeter.
  ///
  /// In en, this message translates to:
  /// **'Welcomed by'**
  String get colGreeter;

  /// No description provided for @colPickupBy.
  ///
  /// In en, this message translates to:
  /// **'Pickup by'**
  String get colPickupBy;

  /// No description provided for @colAfterLodging.
  ///
  /// In en, this message translates to:
  /// **'Lodging after retreat'**
  String get colAfterLodging;

  /// No description provided for @careTapToWrite.
  ///
  /// In en, this message translates to:
  /// **'Tap to write'**
  String get careTapToWrite;

  /// No description provided for @colDepartureDriver.
  ///
  /// In en, this message translates to:
  /// **'To the airport'**
  String get colDepartureDriver;

  /// No description provided for @colDepartureNote.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get colDepartureNote;

  /// No description provided for @colBeforeLodging.
  ///
  /// In en, this message translates to:
  /// **'Lodging before retreat'**
  String get colBeforeLodging;

  /// No description provided for @asnRosterTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} attendees'**
  String asnRosterTitle(int count);

  /// No description provided for @asnRosterSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name, chapter, country, language'**
  String get asnRosterSearch;

  /// No description provided for @asnRoomSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a room by name'**
  String get asnRoomSearch;

  /// No description provided for @asnSearchNoHit.
  ///
  /// In en, this message translates to:
  /// **'No room or group has that name, so all are shown'**
  String get asnSearchNoHit;

  /// No description provided for @asnFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get asnFilterAll;

  /// No description provided for @asnFilterAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get asnFilterAssigned;

  /// No description provided for @asnRosterDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a name onto a group, or tap it to choose one'**
  String get asnRosterDragHint;

  /// No description provided for @asnRosterNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No one matches'**
  String get asnRosterNoMatch;

  /// No description provided for @asnMovedTo.
  ///
  /// In en, this message translates to:
  /// **'{name} → {group}'**
  String asnMovedTo(String name, String group);

  /// No description provided for @asnRemoveFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get asnRemoveFromGroup;

  /// No description provided for @colStudyLang.
  ///
  /// In en, this message translates to:
  /// **'Study language'**
  String get colStudyLang;

  /// No description provided for @colStudyGroup.
  ///
  /// In en, this message translates to:
  /// **'Study group'**
  String get colStudyGroup;

  /// No description provided for @colRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get colRoom;

  /// 로그인 화면의 지문·얼굴 로그인 단추
  ///
  /// In en, this message translates to:
  /// **'Sign in with fingerprint or face'**
  String get bioSignIn;

  /// 지문·얼굴 확인 창에 뜨는 이유(로그인)
  ///
  /// In en, this message translates to:
  /// **'Sign in to Mana'**
  String get bioReasonSignIn;

  /// 지문·얼굴 확인 창에 뜨는 이유(켜기)
  ///
  /// In en, this message translates to:
  /// **'Turn on fingerprint or face sign-in'**
  String get bioReasonEnable;

  /// 안드로이드 지문 창의 제목
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get bioPromptTitle;

  /// 로그인 뒤 한 번 묻는 창의 제목
  ///
  /// In en, this message translates to:
  /// **'Sign in with fingerprint or face next time?'**
  String get bioOfferTitle;

  /// 로그인 뒤 한 번 묻는 창의 설명
  ///
  /// In en, this message translates to:
  /// **'On this device you will get in with your fingerprint or face, without your Google or Apple account. Signing out turns it off.'**
  String get bioOfferBody;

  /// 묻는 창의 거절 단추
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get bioOfferLater;

  /// 묻는 창의 켜기 단추
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get bioOfferEnable;

  /// 홈 메뉴 항목(켜기)
  ///
  /// In en, this message translates to:
  /// **'Turn on fingerprint/face sign-in'**
  String get bioMenuOn;

  /// 홈 메뉴 항목(끄기)
  ///
  /// In en, this message translates to:
  /// **'Turn off fingerprint/face sign-in'**
  String get bioMenuOff;

  /// 켠 뒤 알림
  ///
  /// In en, this message translates to:
  /// **'Fingerprint/face sign-in is on'**
  String get bioEnabled;

  /// 끈 뒤 알림
  ///
  /// In en, this message translates to:
  /// **'Fingerprint/face sign-in is off'**
  String get bioDisabled;

  /// 열쇠가 끝났거나 서버가 거절했을 때
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with fingerprint or face. Please sign in with Google or Apple.'**
  String get bioFailed;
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
      <String>['en', 'es', 'ko', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
