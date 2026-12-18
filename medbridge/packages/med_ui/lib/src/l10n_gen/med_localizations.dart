import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'med_localizations_en.dart';
import 'med_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of MedL10n
/// returned by `MedL10n.of(context)`.
///
/// Applications need to include `MedL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n_gen/med_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: MedL10n.localizationsDelegates,
///   supportedLocales: MedL10n.supportedLocales,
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
/// be consistent with the languages listed in the MedL10n.supportedLocales
/// property.
abstract class MedL10n {
  MedL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static MedL10n of(BuildContext context) {
    return Localizations.of<MedL10n>(context, MedL10n)!;
  }

  static const LocalizationsDelegate<MedL10n> delegate = _MedL10nDelegate();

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
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'MedBridge'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Discharge meds, made clear.'**
  String get tagline;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get tabScan;

  /// No description provided for @tabMyMeds.
  ///
  /// In en, this message translates to:
  /// **'My meds'**
  String get tabMyMeds;

  /// No description provided for @tabQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get tabQuestions;

  /// No description provided for @statusKeep.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get statusKeep;

  /// No description provided for @statusChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get statusChanged;

  /// No description provided for @statusStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get statusStop;

  /// No description provided for @statusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statusNew;

  /// No description provided for @statusHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get statusHold;

  /// No description provided for @statusDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get statusDuplicate;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// No description provided for @sevOk.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get sevOk;

  /// No description provided for @sevInfo.
  ///
  /// In en, this message translates to:
  /// **'For your information'**
  String get sevInfo;

  /// No description provided for @sevAmber.
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get sevAmber;

  /// No description provided for @sevRed.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get sevRed;

  /// No description provided for @msgLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read this clearly. Add it to your questions.'**
  String get msgLowConfidence;

  /// No description provided for @msgPlanStop.
  ///
  /// In en, this message translates to:
  /// **'Your care team stopped this medicine. Don\'t take it. Set it aside.'**
  String get msgPlanStop;

  /// No description provided for @msgPlanHold.
  ///
  /// In en, this message translates to:
  /// **'Pause this medicine until {when}.'**
  String msgPlanHold(String when);

  /// No description provided for @msgNewDirections.
  ///
  /// In en, this message translates to:
  /// **'Same medicine, new directions: {sig}'**
  String msgNewDirections(String sig);

  /// No description provided for @msgOldStrength.
  ///
  /// In en, this message translates to:
  /// **'Your dose changed. Don\'t use this bottle until a pharmacist confirms.'**
  String get msgOldStrength;

  /// No description provided for @msgMatch.
  ///
  /// In en, this message translates to:
  /// **'Keep taking this as before: {sig}'**
  String msgMatch(String sig);

  /// No description provided for @msgMismatch.
  ///
  /// In en, this message translates to:
  /// **'This bottle doesn\'t match your plan. Ask your pharmacist before taking.'**
  String get msgMismatch;

  /// No description provided for @msgNewMed.
  ///
  /// In en, this message translates to:
  /// **'This is a new medicine: {sig}'**
  String msgNewMed(String sig);

  /// No description provided for @msgNewMedMismatch.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t match the new medicine on your plan. Ask your pharmacist.'**
  String get msgNewMedMismatch;

  /// No description provided for @msgDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This may do the same job as {planMed}. Don\'t take both. Ask your care team.'**
  String msgDuplicate(String planMed);

  /// No description provided for @msgNotOnPlan.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t on your discharge plan. Ask before taking it.'**
  String get msgNotOnPlan;

  /// No description provided for @msgComboPartial.
  ///
  /// In en, this message translates to:
  /// **'This bottle has more than one medicine. Ask your pharmacist before taking.'**
  String get msgComboPartial;

  /// No description provided for @msgSigUnsupported.
  ///
  /// In en, this message translates to:
  /// **'These directions are complex. Ask your pharmacist how to take it.'**
  String get msgSigUnsupported;

  /// No description provided for @askPharmacist.
  ///
  /// In en, this message translates to:
  /// **'Ask your pharmacist'**
  String get askPharmacist;

  /// No description provided for @fromYourPapers.
  ///
  /// In en, this message translates to:
  /// **'From your discharge papers:'**
  String get fromYourPapers;

  /// No description provided for @readAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get readAloud;

  /// No description provided for @addToQuestions.
  ///
  /// In en, this message translates to:
  /// **'Add to my questions'**
  String get addToQuestions;

  /// No description provided for @scanNext.
  ///
  /// In en, this message translates to:
  /// **'Scan next'**
  String get scanNext;

  /// No description provided for @setAside.
  ///
  /// In en, this message translates to:
  /// **'I\'ve set this bottle aside'**
  String get setAside;

  /// No description provided for @emptyToday.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your medicines. Scan your discharge papers to start.'**
  String get emptyToday;

  /// No description provided for @scanPapers.
  ///
  /// In en, this message translates to:
  /// **'Scan discharge papers'**
  String get scanPapers;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the bottle in the box. Turn it slowly.'**
  String get scanHint;

  /// No description provided for @lowConfidenceRead.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read this clearly. Try again, or type it in.'**
  String get lowConfidenceRead;

  /// No description provided for @markedTaken.
  ///
  /// In en, this message translates to:
  /// **'Marked as taken.'**
  String get markedTaken;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @missedPrompt.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t marked your {time} medicines. Take them now, or skip?'**
  String missedPrompt(String time);

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Everything still works on this phone.'**
  String get offline;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get savedOnPhone;

  /// No description provided for @stopShort.
  ///
  /// In en, this message translates to:
  /// **'Don\'t take this. Your care team stopped it.'**
  String get stopShort;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 medicine needs attention} other{{count} medicines need attention}}'**
  String needsAttention(int count);

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @nextDose.
  ///
  /// In en, this message translates to:
  /// **'Next dose'**
  String get nextDose;

  /// No description provided for @taken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get taken;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @takenOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {total} taken today'**
  String takenOfTotal(int taken, int total);

  /// No description provided for @slotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get slotMorning;

  /// No description provided for @slotNoon.
  ///
  /// In en, this message translates to:
  /// **'Noon'**
  String get slotNoon;

  /// No description provided for @slotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get slotAfternoon;

  /// No description provided for @slotEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get slotEvening;

  /// No description provided for @slotBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get slotBedtime;

  /// No description provided for @asNeededMax.
  ///
  /// In en, this message translates to:
  /// **'As needed, no more than {n} a day'**
  String asNeededMax(int n);

  /// No description provided for @asNeeded.
  ///
  /// In en, this message translates to:
  /// **'As needed'**
  String get asNeeded;

  /// No description provided for @reviewPlan.
  ///
  /// In en, this message translates to:
  /// **'Review your plan'**
  String get reviewPlan;

  /// No description provided for @looksRight.
  ///
  /// In en, this message translates to:
  /// **'Looks right'**
  String get looksRight;

  /// No description provided for @checkThis.
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get checkThis;

  /// No description provided for @linesWeCouldntRead.
  ///
  /// In en, this message translates to:
  /// **'Lines we couldn\'t read'**
  String get linesWeCouldntRead;

  /// No description provided for @chipNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get chipNew;

  /// No description provided for @chipChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get chipChanged;

  /// No description provided for @chipKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep taking'**
  String get chipKeep;

  /// No description provided for @chipPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get chipPaused;

  /// No description provided for @chipStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get chipStopped;

  /// No description provided for @isThisYourMedicine.
  ///
  /// In en, this message translates to:
  /// **'Is this your medicine?'**
  String get isThisYourMedicine;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @notThisOne.
  ///
  /// In en, this message translates to:
  /// **'Not this one'**
  String get notThisOne;

  /// No description provided for @whichOne.
  ///
  /// In en, this message translates to:
  /// **'Which medicine is this?'**
  String get whichOne;

  /// No description provided for @neither.
  ///
  /// In en, this message translates to:
  /// **'Neither'**
  String get neither;

  /// No description provided for @typeItInstead.
  ///
  /// In en, this message translates to:
  /// **'Type it instead'**
  String get typeItInstead;

  /// No description provided for @bottlesChecked.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total} bottles checked'**
  String bottlesChecked(int checked, int total);

  /// No description provided for @scanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned ✓'**
  String get scanned;

  /// No description provided for @notScannedYet.
  ///
  /// In en, this message translates to:
  /// **'Not scanned yet'**
  String get notScannedYet;

  /// No description provided for @pickUpFromPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pick up from pharmacy'**
  String get pickUpFromPharmacy;

  /// No description provided for @addedForYou.
  ///
  /// In en, this message translates to:
  /// **'Added for you'**
  String get addedForYou;

  /// No description provided for @addQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add a question'**
  String get addQuestion;

  /// No description provided for @shareWithDoctor.
  ///
  /// In en, this message translates to:
  /// **'Share with my doctor'**
  String get shareWithDoctor;

  /// No description provided for @answered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get answered;

  /// No description provided for @waitingForAnswer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get waitingForAnswer;

  /// No description provided for @careTeam.
  ///
  /// In en, this message translates to:
  /// **'Care team'**
  String get careTeam;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @inviteCodeIs.
  ///
  /// In en, this message translates to:
  /// **'Share this code: {code}'**
  String inviteCodeIs(String code);

  /// No description provided for @enterInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Enter an invite code'**
  String get enterInviteCode;

  /// No description provided for @viewingMeds.
  ///
  /// In en, this message translates to:
  /// **'Viewing {name}\'s medicines'**
  String viewingMeds(String name);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @speechRate.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud speed'**
  String get speechRate;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get themeHighContrast;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @whoAreYou.
  ///
  /// In en, this message translates to:
  /// **'Who is using MedBridge?'**
  String get whoAreYou;

  /// No description provided for @rolePatient.
  ///
  /// In en, this message translates to:
  /// **'I\'m the patient'**
  String get rolePatient;

  /// No description provided for @roleCaregiver.
  ///
  /// In en, this message translates to:
  /// **'I help someone'**
  String get roleCaregiver;

  /// No description provided for @yourFirstName.
  ///
  /// In en, this message translates to:
  /// **'Your first name'**
  String get yourFirstName;

  /// No description provided for @textSizePreview.
  ///
  /// In en, this message translates to:
  /// **'This is how text will look.'**
  String get textSizePreview;

  /// No description provided for @cameraPrimer.
  ///
  /// In en, this message translates to:
  /// **'We use the camera only to read labels. Photos are never saved.'**
  String get cameraPrimer;

  /// No description provided for @notificationPrimer.
  ///
  /// In en, this message translates to:
  /// **'We\'ll remind you when it\'s time for your medicines. Reminders never show medicine names unless you choose.'**
  String get notificationPrimer;

  /// No description provided for @allergiesOptional.
  ///
  /// In en, this message translates to:
  /// **'Any allergies? (optional)'**
  String get allergiesOptional;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @addPage.
  ///
  /// In en, this message translates to:
  /// **'Add page'**
  String get addPage;

  /// No description provided for @pages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String pages(int count);

  /// No description provided for @pasteOrType.
  ///
  /// In en, this message translates to:
  /// **'Type or paste the text from your papers'**
  String get pasteOrType;

  /// No description provided for @useSampleR.
  ///
  /// In en, this message translates to:
  /// **'Use the sample papers (R. Doe)'**
  String get useSampleR;

  /// No description provided for @pendingTranslatorReview.
  ///
  /// In en, this message translates to:
  /// **'Spanish text is a draft pending medical-translator review.'**
  String get pendingTranslatorReview;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Checked by a pharmacist'**
  String get verified;

  /// No description provided for @unverified.
  ///
  /// In en, this message translates to:
  /// **'Not yet checked by a pharmacist'**
  String get unverified;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Your plan still works on this phone.'**
  String get errorGeneric;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet. Your plan still works on this phone.'**
  String get noInternet;

  /// No description provided for @highRiskBadge.
  ///
  /// In en, this message translates to:
  /// **'High-alert medicine'**
  String get highRiskBadge;

  /// No description provided for @interactionBanner.
  ///
  /// In en, this message translates to:
  /// **'May interact with another medicine: {detail}'**
  String interactionBanner(String detail);

  /// No description provided for @allergyBlock.
  ///
  /// In en, this message translates to:
  /// **'Allergy alert. Don\'t take this until your care team says it\'s safe.'**
  String get allergyBlock;

  /// No description provided for @lasaBadge.
  ///
  /// In en, this message translates to:
  /// **'Name looks like another medicine'**
  String get lasaBadge;

  /// No description provided for @writeStopOnCap.
  ///
  /// In en, this message translates to:
  /// **'Tip: write STOP on the cap.'**
  String get writeStopOnCap;

  /// No description provided for @untilFollowUp.
  ///
  /// In en, this message translates to:
  /// **'your follow-up visit'**
  String get untilFollowUp;

  /// No description provided for @dashPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get dashPatients;

  /// No description provided for @dashFlags.
  ///
  /// In en, this message translates to:
  /// **'Flagged scans'**
  String get dashFlags;

  /// No description provided for @dashInbox.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get dashInbox;

  /// No description provided for @dashVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify plan'**
  String get dashVerify;

  /// No description provided for @dashSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get dashSummary;

  /// No description provided for @redCount.
  ///
  /// In en, this message translates to:
  /// **'{n} red'**
  String redCount(int n);

  /// No description provided for @amberCount.
  ///
  /// In en, this message translates to:
  /// **'{n} amber'**
  String amberCount(int n);

  /// No description provided for @answer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answer;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resolve.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get resolve;

  /// No description provided for @density.
  ///
  /// In en, this message translates to:
  /// **'Compact rows'**
  String get density;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Signed out after 15 minutes idle.'**
  String get sessionExpired;

  /// No description provided for @dashTitle.
  ///
  /// In en, this message translates to:
  /// **'MedBridge for care teams'**
  String get dashTitle;

  /// No description provided for @dashNotClinician.
  ///
  /// In en, this message translates to:
  /// **'This dashboard is for pharmacists, clinicians and doctors. Patients and caregivers use the MedBridge app.'**
  String get dashNotClinician;

  /// No description provided for @dashNoPatients.
  ///
  /// In en, this message translates to:
  /// **'No patients yet. A patient links you by sharing an invite code.'**
  String get dashNoPatients;

  /// No description provided for @dashSearch.
  ///
  /// In en, this message translates to:
  /// **'Search patients'**
  String get dashSearch;

  /// No description provided for @dashNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No patients match \"{query}\".'**
  String dashNoMatch(String query);

  /// No description provided for @dashClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get dashClearSearch;

  /// No description provided for @dashBorn.
  ///
  /// In en, this message translates to:
  /// **'Born {year}'**
  String dashBorn(int year);

  /// No description provided for @dashOpenQuestions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No open questions} =1{1 open question} other{{n} open questions}}'**
  String dashOpenQuestions(int n);

  /// No description provided for @dashNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No discharge plan yet.'**
  String get dashNoPlan;

  /// No description provided for @dashSourceLines.
  ///
  /// In en, this message translates to:
  /// **'From the discharge papers'**
  String get dashSourceLines;

  /// No description provided for @dashExtracted.
  ///
  /// In en, this message translates to:
  /// **'What MedBridge read'**
  String get dashExtracted;

  /// No description provided for @dashAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies: {list}'**
  String dashAllergies(String list);

  /// No description provided for @dashNoAllergies.
  ///
  /// In en, this message translates to:
  /// **'No allergies recorded'**
  String get dashNoAllergies;

  /// No description provided for @dashEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get dashEditItem;

  /// No description provided for @dashMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get dashMedicine;

  /// No description provided for @dashStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get dashStrength;

  /// No description provided for @dashDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get dashDirections;

  /// No description provided for @dashAction.
  ///
  /// In en, this message translates to:
  /// **'Plan action'**
  String get dashAction;

  /// No description provided for @dashOnlyPharmacist.
  ///
  /// In en, this message translates to:
  /// **'Only a pharmacist can verify or edit the plan.'**
  String get dashOnlyPharmacist;

  /// No description provided for @dashShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keys: J next · K previous · V verify'**
  String get dashShortcuts;

  /// No description provided for @dashNoFlags.
  ///
  /// In en, this message translates to:
  /// **'No flagged scans. Red and amber results appear here.'**
  String get dashNoFlags;

  /// No description provided for @dashNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions yet.'**
  String get dashNoQuestions;

  /// No description provided for @dashReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note'**
  String get dashReviewNote;

  /// No description provided for @dashReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed: {note}'**
  String dashReviewed(String note);

  /// No description provided for @dashYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get dashYourAnswer;

  /// No description provided for @dashScans.
  ///
  /// In en, this message translates to:
  /// **'Scanned bottles'**
  String get dashScans;

  /// No description provided for @dashPatientSaw.
  ///
  /// In en, this message translates to:
  /// **'Patient saw: {message}'**
  String dashPatientSaw(String message);

  /// No description provided for @dashAutoQuestion.
  ///
  /// In en, this message translates to:
  /// **'Added automatically'**
  String get dashAutoQuestion;

  /// No description provided for @dashSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get dashSaved;

  /// No description provided for @dashAuditNote.
  ///
  /// In en, this message translates to:
  /// **'Every patient view is logged.'**
  String get dashAuditNote;

  /// No description provided for @dashLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this. Check your connection and try again.'**
  String get dashLoadFailed;

  /// No description provided for @dashLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get dashLoading;

  /// No description provided for @dashPlanVerified.
  ///
  /// In en, this message translates to:
  /// **'Plan verified.'**
  String get dashPlanVerified;

  /// No description provided for @dashSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get dashSaveFailed;

  /// No description provided for @dashStrengthUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Write a strength like 25 mg or 0.5 mg.'**
  String get dashStrengthUnreadable;

  /// No description provided for @dashNameLocked.
  ///
  /// In en, this message translates to:
  /// **'To change the medicine itself, ask the patient to rescan their papers.'**
  String get dashNameLocked;

  /// No description provided for @dashHoldNote.
  ///
  /// In en, this message translates to:
  /// **'Hold until'**
  String get dashHoldNote;

  /// No description provided for @dashOpenPatient.
  ///
  /// In en, this message translates to:
  /// **'Open patient'**
  String get dashOpenPatient;

  /// No description provided for @dashLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Low confidence read'**
  String get dashLowConfidence;

  /// No description provided for @dashWriteSomething.
  ///
  /// In en, this message translates to:
  /// **'Write something first.'**
  String get dashWriteSomething;

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'Browser demo'**
  String get demoTitle;

  /// No description provided for @demoBody.
  ///
  /// In en, this message translates to:
  /// **'Everything runs in this browser with made-up data. No email is sent: enter an account below, then the code {code}.'**
  String demoBody(String code);

  /// No description provided for @demoPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get demoPatients;

  /// No description provided for @demoCareTeam.
  ///
  /// In en, this message translates to:
  /// **'Care team'**
  String get demoCareTeam;

  /// No description provided for @demoReset.
  ///
  /// In en, this message translates to:
  /// **'Reset demo data'**
  String get demoReset;

  /// No description provided for @demoResetDone.
  ///
  /// In en, this message translates to:
  /// **'Demo data reset.'**
  String get demoResetDone;

  /// No description provided for @scanPhoto.
  ///
  /// In en, this message translates to:
  /// **'Scan a photo of the label'**
  String get scanPhoto;

  /// No description provided for @scanPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Take a close, sharp photo of the label in good light. The text read from it appears below: check it and fix anything wrong before you continue.'**
  String get scanPhotoHint;

  /// No description provided for @scanReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the label…'**
  String get scanReading;

  /// No description provided for @scanPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the label. Try a closer photo in good light, or type it.'**
  String get scanPhotoFailed;

  /// No description provided for @declineButton.
  ///
  /// In en, this message translates to:
  /// **'I don\'t plan to take this'**
  String get declineButton;

  /// No description provided for @declineTitle.
  ///
  /// In en, this message translates to:
  /// **'Why don\'t you plan to take it?'**
  String get declineTitle;

  /// No description provided for @declineReasonSideEffects.
  ///
  /// In en, this message translates to:
  /// **'Side effects'**
  String get declineReasonSideEffects;

  /// No description provided for @declineReasonCost.
  ///
  /// In en, this message translates to:
  /// **'It costs too much'**
  String get declineReasonCost;

  /// No description provided for @declineReasonNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'I don\'t think I need it'**
  String get declineReasonNotNeeded;

  /// No description provided for @declineReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get declineReasonOther;

  /// No description provided for @declineNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else for your care team? (optional)'**
  String get declineNoteHint;

  /// No description provided for @declineCaution.
  ///
  /// In en, this message translates to:
  /// **'Some medicines are not safe to stop all at once. Your care team will be told and will contact you.'**
  String get declineCaution;

  /// No description provided for @declineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Tell my care team'**
  String get declineConfirm;

  /// No description provided for @declineSaved.
  ///
  /// In en, this message translates to:
  /// **'Your care team was told.'**
  String get declineSaved;

  /// No description provided for @declinedNotice.
  ///
  /// In en, this message translates to:
  /// **'You chose not to take this. Your care team was told.'**
  String get declinedNotice;

  /// No description provided for @declinedReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String declinedReason(String reason);

  /// No description provided for @declineUndo.
  ///
  /// In en, this message translates to:
  /// **'I\'ll take it again'**
  String get declineUndo;

  /// No description provided for @declineUndone.
  ///
  /// In en, this message translates to:
  /// **'Reminders are back on.'**
  String get declineUndone;

  /// No description provided for @dashDeclined.
  ///
  /// In en, this message translates to:
  /// **'Patient chose not to take this: {reason}'**
  String dashDeclined(String reason);

  /// No description provided for @dashDeclinedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 medicine declined} other{{count} medicines declined}}'**
  String dashDeclinedCount(int count);

  /// No description provided for @dashAskKeepTaking.
  ///
  /// In en, this message translates to:
  /// **'Ask to keep taking'**
  String get dashAskKeepTaking;

  /// No description provided for @dashAgreeStop.
  ///
  /// In en, this message translates to:
  /// **'Agree to stop'**
  String get dashAgreeStop;

  /// No description provided for @dashMarkContacted.
  ///
  /// In en, this message translates to:
  /// **'Mark as contacted'**
  String get dashMarkContacted;

  /// No description provided for @dashKeepTakingTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the patient to keep taking it'**
  String get dashKeepTakingTitle;

  /// No description provided for @dashKeepTakingField.
  ///
  /// In en, this message translates to:
  /// **'Why should they keep taking it? The patient sees this.'**
  String get dashKeepTakingField;

  /// No description provided for @dashAgreeStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop this medicine on the plan?'**
  String get dashAgreeStopTitle;

  /// No description provided for @dashAgreeStopBody.
  ///
  /// In en, this message translates to:
  /// **'The plan will say Stopped and the patient will be told.'**
  String get dashAgreeStopBody;

  /// No description provided for @dashNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note for the patient (optional)'**
  String get dashNoteOptional;

  /// No description provided for @dashSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get dashSend;

  /// No description provided for @dashResponseKeep.
  ///
  /// In en, this message translates to:
  /// **'Care team asked to keep taking: {note}'**
  String dashResponseKeep(String note);

  /// No description provided for @dashResponseContacted.
  ///
  /// In en, this message translates to:
  /// **'Care team marked this as contacted'**
  String get dashResponseContacted;

  /// No description provided for @dashResponded.
  ///
  /// In en, this message translates to:
  /// **'Response sent.'**
  String get dashResponded;

  /// No description provided for @declineCareTeamKeep.
  ///
  /// In en, this message translates to:
  /// **'Your care team asks you to keep taking this: {note}'**
  String declineCareTeamKeep(String note);

  /// No description provided for @declineAcceptKeep.
  ///
  /// In en, this message translates to:
  /// **'OK, I\'ll take it'**
  String get declineAcceptKeep;

  /// No description provided for @declineCareTeamSeen.
  ///
  /// In en, this message translates to:
  /// **'Your care team has seen this.'**
  String get declineCareTeamSeen;

  /// No description provided for @groupBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure'**
  String get groupBloodPressure;

  /// No description provided for @groupHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get groupHeart;

  /// No description provided for @groupWaterPills.
  ///
  /// In en, this message translates to:
  /// **'Water pills (extra fluid)'**
  String get groupWaterPills;

  /// No description provided for @groupCholesterol.
  ///
  /// In en, this message translates to:
  /// **'Cholesterol'**
  String get groupCholesterol;

  /// No description provided for @groupBloodSugar.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar (diabetes)'**
  String get groupBloodSugar;

  /// No description provided for @groupBloodThinner.
  ///
  /// In en, this message translates to:
  /// **'Blood thinners (prevent clots)'**
  String get groupBloodThinner;

  /// No description provided for @groupPain.
  ///
  /// In en, this message translates to:
  /// **'Pain'**
  String get groupPain;

  /// No description provided for @groupBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get groupBreathing;

  /// No description provided for @groupInfection.
  ///
  /// In en, this message translates to:
  /// **'Infections'**
  String get groupInfection;

  /// No description provided for @groupThyroid.
  ///
  /// In en, this message translates to:
  /// **'Thyroid'**
  String get groupThyroid;

  /// No description provided for @groupSteroids.
  ///
  /// In en, this message translates to:
  /// **'Steroids (calm swelling)'**
  String get groupSteroids;

  /// No description provided for @groupMood.
  ///
  /// In en, this message translates to:
  /// **'Mood, worry and sleep'**
  String get groupMood;

  /// No description provided for @groupNerves.
  ///
  /// In en, this message translates to:
  /// **'Brain and nerves'**
  String get groupNerves;

  /// No description provided for @groupAllergy.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get groupAllergy;

  /// No description provided for @groupVitamins.
  ///
  /// In en, this message translates to:
  /// **'Vitamins and minerals'**
  String get groupVitamins;

  /// No description provided for @groupBones.
  ///
  /// In en, this message translates to:
  /// **'Bones'**
  String get groupBones;

  /// No description provided for @groupGout.
  ///
  /// In en, this message translates to:
  /// **'Gout'**
  String get groupGout;

  /// No description provided for @groupBladder.
  ///
  /// In en, this message translates to:
  /// **'Bladder and prostate'**
  String get groupBladder;

  /// No description provided for @groupHormones.
  ///
  /// In en, this message translates to:
  /// **'Hormones'**
  String get groupHormones;

  /// No description provided for @groupImmune.
  ///
  /// In en, this message translates to:
  /// **'Immune system'**
  String get groupImmune;

  /// No description provided for @groupStomach.
  ///
  /// In en, this message translates to:
  /// **'Stomach and bowels'**
  String get groupStomach;

  /// No description provided for @groupEyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get groupEyes;

  /// No description provided for @groupSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get groupSkin;

  /// No description provided for @groupOther.
  ///
  /// In en, this message translates to:
  /// **'Other medicines'**
  String get groupOther;

  /// No description provided for @groupNote.
  ///
  /// In en, this message translates to:
  /// **'Grouped by what each medicine is often used for. Yours may differ.'**
  String get groupNote;
}

class _MedL10nDelegate extends LocalizationsDelegate<MedL10n> {
  const _MedL10nDelegate();

  @override
  Future<MedL10n> load(Locale locale) {
    return SynchronousFuture<MedL10n>(lookupMedL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_MedL10nDelegate old) => false;
}

MedL10n lookupMedL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return MedL10nEn();
    case 'es':
      return MedL10nEs();
  }

  throw FlutterError(
    'MedL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
