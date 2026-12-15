import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_te.dart';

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
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Shubhakaryam'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Book Pujari & Chefs'**
  String get tagline;

  /// No description provided for @cityKadapa.
  ///
  /// In en, this message translates to:
  /// **'Kadapa'**
  String get cityKadapa;

  /// No description provided for @typePoojari.
  ///
  /// In en, this message translates to:
  /// **'Poojari'**
  String get typePoojari;

  /// No description provided for @typeChef.
  ///
  /// In en, this message translates to:
  /// **'Chef'**
  String get typeChef;

  /// No description provided for @typePoojaris.
  ///
  /// In en, this message translates to:
  /// **'Poojaris'**
  String get typePoojaris;

  /// No description provided for @typeChefs.
  ///
  /// In en, this message translates to:
  /// **'Chefs'**
  String get typeChefs;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// No description provided for @roleProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get roleProvider;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get roleSuperAdmin;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get tabEmergency;

  /// No description provided for @tabBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get tabBookings;

  /// No description provided for @tabWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get tabWork;

  /// No description provided for @tabAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get tabAdmin;

  /// No description provided for @tabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tabAccount;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load. Check your internet connection and pull to refresh.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @sampleData.
  ///
  /// In en, this message translates to:
  /// **'Sample data.'**
  String get sampleData;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your connection and try again.'**
  String get genericError;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @callNumber.
  ///
  /// In en, this message translates to:
  /// **'Call · {phone}'**
  String callNumber(String phone);

  /// No description provided for @callName.
  ///
  /// In en, this message translates to:
  /// **'{name} · {phone}'**
  String callName(String name, String phone);

  /// No description provided for @couldNotDial.
  ///
  /// In en, this message translates to:
  /// **'Could not open the dialer. Call {phone}.'**
  String couldNotDial(String phone);

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @familyIn.
  ///
  /// In en, this message translates to:
  /// **'Family in {area}'**
  String familyIn(String area);

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to +91 {phone}.'**
  String enterCode(String phone);

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourArea.
  ///
  /// In en, this message translates to:
  /// **'Your area in Kadapa'**
  String get yourArea;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get invalidPhone;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get enterName;

  /// No description provided for @noProviders.
  ///
  /// In en, this message translates to:
  /// **'No providers yet.'**
  String get noProviders;

  /// No description provided for @ratingLine.
  ///
  /// In en, this message translates to:
  /// **'★ {rating} · {count} bookings'**
  String ratingLine(String rating, int count);

  /// No description provided for @newNotRated.
  ///
  /// In en, this message translates to:
  /// **'New · not yet rated'**
  String get newNotRated;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @muhurthamTime.
  ///
  /// In en, this message translates to:
  /// **'Muhurtham time'**
  String get muhurthamTime;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of {name}'**
  String viewPhoto(String name);

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency booking'**
  String get emergencyTitle;

  /// No description provided for @emergencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Need a poojari or chef within {hours} hours? Available providers see your request at once.'**
  String emergencySubtitle(int hours);

  /// No description provided for @urgentPoojari.
  ///
  /// In en, this message translates to:
  /// **'Urgent poojari'**
  String get urgentPoojari;

  /// No description provided for @urgentChef.
  ///
  /// In en, this message translates to:
  /// **'Urgent chef'**
  String get urgentChef;

  /// No description provided for @noneAvailable.
  ///
  /// In en, this message translates to:
  /// **'None available right now'**
  String get noneAvailable;

  /// No description provided for @readyNow.
  ///
  /// In en, this message translates to:
  /// **'{count} ready now · from {price}'**
  String readyNow(int count, String price);

  /// No description provided for @emergencyPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Poojari: his own emergency dakshina. Chef: their emergency rate per plate. You can set a maximum budget.'**
  String get emergencyPriceNote;

  /// No description provided for @yourRequests.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get yourRequests;

  /// No description provided for @noActiveEmergency.
  ///
  /// In en, this message translates to:
  /// **'No active emergency requests.'**
  String get noActiveEmergency;

  /// No description provided for @emOpen.
  ///
  /// In en, this message translates to:
  /// **'Looking for a provider'**
  String get emOpen;

  /// No description provided for @emAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get emAccepted;

  /// No description provided for @emCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get emCancelled;

  /// No description provided for @emExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get emExpired;

  /// No description provided for @guestsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} plates'**
  String guestsCount(int count);

  /// No description provided for @budgetOf.
  ///
  /// In en, this message translates to:
  /// **'budget {price}'**
  String budgetOf(String price);

  /// No description provided for @isComing.
  ///
  /// In en, this message translates to:
  /// **'{name} is coming · {price}'**
  String isComing(String name, String price);

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get requestCancelled;

  /// No description provided for @occasionLabel.
  ///
  /// In en, this message translates to:
  /// **'What is the occasion?'**
  String get occasionLabel;

  /// No description provided for @occasionHintChef.
  ///
  /// In en, this message translates to:
  /// **'Caterer cancelled for engagement lunch'**
  String get occasionHintChef;

  /// No description provided for @occasionHintPoojari.
  ///
  /// In en, this message translates to:
  /// **'Shanti puja, griha pravesham'**
  String get occasionHintPoojari;

  /// No description provided for @occasionRequired.
  ///
  /// In en, this message translates to:
  /// **'Tell providers what it is for.'**
  String get occasionRequired;

  /// No description provided for @neededAt.
  ///
  /// In en, this message translates to:
  /// **'Needed at {time}'**
  String neededAt(String time);

  /// No description provided for @neededAtHelp.
  ///
  /// In en, this message translates to:
  /// **'Needed at'**
  String get neededAtHelp;

  /// No description provided for @areaInKadapa.
  ///
  /// In en, this message translates to:
  /// **'Area in Kadapa'**
  String get areaInKadapa;

  /// No description provided for @guestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of plates'**
  String get guestsLabel;

  /// No description provided for @guestsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of plates.'**
  String get guestsRequired;

  /// No description provided for @maxBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum budget (optional)'**
  String get maxBudgetLabel;

  /// No description provided for @budgetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount or leave empty.'**
  String get budgetInvalid;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesLabel;

  /// No description provided for @emergencyFormNote.
  ///
  /// In en, this message translates to:
  /// **'Poojari: his own emergency dakshina. Chef: their emergency rate × plates. Only those within your budget can accept.'**
  String get emergencyFormNote;

  /// No description provided for @sendEmergency.
  ///
  /// In en, this message translates to:
  /// **'Send emergency request'**
  String get sendEmergency;

  /// No description provided for @emergencySent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to available providers.'**
  String get emergencySent;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @nothingBooked.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked yet.'**
  String get nothingBooked;

  /// No description provided for @stPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for provider'**
  String get stPending;

  /// No description provided for @stConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stConfirmed;

  /// No description provided for @stDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get stDeclined;

  /// No description provided for @stInAuction.
  ///
  /// In en, this message translates to:
  /// **'Old bidding (closed)'**
  String get stInAuction;

  /// No description provided for @stWon.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get stWon;

  /// No description provided for @stLost.
  ///
  /// In en, this message translates to:
  /// **'Not booked'**
  String get stLost;

  /// No description provided for @stCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stCancelled;

  /// No description provided for @payToHold.
  ///
  /// In en, this message translates to:
  /// **'Pay {deposit} now to hold the slot, the rest after the ceremony.'**
  String payToHold(String deposit);

  /// No description provided for @cancelBookingQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelBookingQ;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get bookingCancelled;

  /// No description provided for @myWork.
  ///
  /// In en, this message translates to:
  /// **'My work'**
  String get myWork;

  /// No description provided for @registerFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Register as a provider from Account.'**
  String get registerFromAccount;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @underReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get underReview;

  /// No description provided for @yourPrice.
  ///
  /// In en, this message translates to:
  /// **'Usual price per plate: {price}'**
  String yourPrice(String price);

  /// No description provided for @youAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked for {price}.'**
  String youAsked(String price);

  /// No description provided for @emergencyPay.
  ///
  /// In en, this message translates to:
  /// **'Emergency jobs cost the family {total}; you receive {payout}.'**
  String emergencyPay(String total, String payout);

  /// No description provided for @uploadIdNote.
  ///
  /// In en, this message translates to:
  /// **'Upload your photo and ID proof so we can verify you.'**
  String get uploadIdNote;

  /// No description provided for @idReceived.
  ///
  /// In en, this message translates to:
  /// **'Photo and ID received. Verification usually takes 48 hours.'**
  String get idReceived;

  /// No description provided for @editListing.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get editListing;

  /// No description provided for @availableEmergencies.
  ///
  /// In en, this message translates to:
  /// **'Available for emergencies'**
  String get availableEmergencies;

  /// No description provided for @availableEmergenciesOn.
  ///
  /// In en, this message translates to:
  /// **'Families with sudden needs can reach you. Turn off when you are busy.'**
  String get availableEmergenciesOn;

  /// No description provided for @availableAfterVerify.
  ///
  /// In en, this message translates to:
  /// **'Available once you are verified.'**
  String get availableAfterVerify;

  /// No description provided for @emergencyRequests.
  ///
  /// In en, this message translates to:
  /// **'Emergency requests'**
  String get emergencyRequests;

  /// No description provided for @openCount.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String openCount(int count);

  /// No description provided for @noOpenEmergency.
  ///
  /// In en, this message translates to:
  /// **'No open emergency requests right now.'**
  String get noOpenEmergency;

  /// No description provided for @emergencyJobs.
  ///
  /// In en, this message translates to:
  /// **'Emergency jobs you accepted'**
  String get emergencyJobs;

  /// No description provided for @youReceive.
  ///
  /// In en, this message translates to:
  /// **'you receive {price}'**
  String youReceive(String price);

  /// No description provided for @requestsToAnswer.
  ///
  /// In en, this message translates to:
  /// **'Requests to answer'**
  String get requestsToAnswer;

  /// No description provided for @newCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String newCount(int count);

  /// No description provided for @noNewRequests.
  ///
  /// In en, this message translates to:
  /// **'No new requests.'**
  String get noNewRequests;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @declinedMsg.
  ///
  /// In en, this message translates to:
  /// **'Declined.'**
  String get declinedMsg;

  /// No description provided for @confirmedCanCall.
  ///
  /// In en, this message translates to:
  /// **'Confirmed. You can now call the family.'**
  String get confirmedCanCall;

  /// No description provided for @confirmedBookings.
  ///
  /// In en, this message translates to:
  /// **'Confirmed bookings'**
  String get confirmedBookings;

  /// No description provided for @noConfirmed.
  ///
  /// In en, this message translates to:
  /// **'No confirmed bookings yet.'**
  String get noConfirmed;

  /// No description provided for @wonInBidding.
  ///
  /// In en, this message translates to:
  /// **'Booked (old bidding)'**
  String get wonInBidding;

  /// No description provided for @booked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get booked;

  /// No description provided for @overBudgetNote.
  ///
  /// In en, this message translates to:
  /// **'Your emergency price {price} is above their budget of {budget}.'**
  String overBudgetNote(String price, String budget);

  /// No description provided for @yourEmergencyPrice.
  ///
  /// In en, this message translates to:
  /// **'Your emergency price: {price}'**
  String yourEmergencyPrice(String price);

  /// No description provided for @acceptJob.
  ///
  /// In en, this message translates to:
  /// **'Accept this job'**
  String get acceptJob;

  /// No description provided for @acceptedCall.
  ///
  /// In en, this message translates to:
  /// **'Accepted. The family has been told.'**
  String get acceptedCall;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminTitle;

  /// No description provided for @superAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get superAdminTitle;

  /// No description provided for @providersTab.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get providersTab;

  /// No description provided for @providersNew.
  ///
  /// In en, this message translates to:
  /// **'Providers ({count} new)'**
  String providersNew(int count);

  /// No description provided for @ratesTab.
  ///
  /// In en, this message translates to:
  /// **'Rates & rules'**
  String get ratesTab;

  /// No description provided for @usersTab.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersTab;

  /// No description provided for @earningsTab.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTab;

  /// No description provided for @waitingReview.
  ///
  /// In en, this message translates to:
  /// **'Waiting for review'**
  String get waitingReview;

  /// No description provided for @allProviders.
  ///
  /// In en, this message translates to:
  /// **'All providers'**
  String get allProviders;

  /// No description provided for @nobodyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nobody is waiting for review.'**
  String get nobodyWaiting;

  /// No description provided for @daysLine.
  ///
  /// In en, this message translates to:
  /// **'Days: {days}'**
  String daysLine(String days);

  /// No description provided for @notGiven.
  ///
  /// In en, this message translates to:
  /// **'not given'**
  String get notGiven;

  /// No description provided for @priceLine.
  ///
  /// In en, this message translates to:
  /// **'Basic amount {price}'**
  String priceLine(String price);

  /// No description provided for @askedLine.
  ///
  /// In en, this message translates to:
  /// **'asked {price}'**
  String askedLine(String price);

  /// No description provided for @viewId.
  ///
  /// In en, this message translates to:
  /// **'View ID proof'**
  String get viewId;

  /// No description provided for @noId.
  ///
  /// In en, this message translates to:
  /// **'No ID proof'**
  String get noId;

  /// No description provided for @noPhoto.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get noPhoto;

  /// No description provided for @setPrice.
  ///
  /// In en, this message translates to:
  /// **'Set basic amount'**
  String get setPrice;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @suspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspend;

  /// No description provided for @nowLive.
  ///
  /// In en, this message translates to:
  /// **'{name} is now live.'**
  String nowLive(String name);

  /// No description provided for @nowHidden.
  ///
  /// In en, this message translates to:
  /// **'{name} is hidden.'**
  String nowHidden(String name);

  /// No description provided for @checkPriceFirst.
  ///
  /// In en, this message translates to:
  /// **'Check the basic amount with the super admin before approving.'**
  String get checkPriceFirst;

  /// No description provided for @checkPhotoId.
  ///
  /// In en, this message translates to:
  /// **'Check that the photo matches the ID proof.'**
  String get checkPhotoId;

  /// No description provided for @priceFor.
  ///
  /// In en, this message translates to:
  /// **'Basic amount for {name}'**
  String priceFor(String name);

  /// No description provided for @theyAsked.
  ///
  /// In en, this message translates to:
  /// **'They asked for {price}.'**
  String theyAsked(String price);

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get priceLabel;

  /// No description provided for @priceSet.
  ///
  /// In en, this message translates to:
  /// **'Set to {price}.'**
  String priceSet(String price);

  /// No description provided for @onlySuperRates.
  ///
  /// In en, this message translates to:
  /// **'Only the super admin can change these.'**
  String get onlySuperRates;

  /// No description provided for @rStandard.
  ///
  /// In en, this message translates to:
  /// **'Commission on chef bookings'**
  String get rStandard;

  /// No description provided for @rStandardHelp.
  ///
  /// In en, this message translates to:
  /// **'Plates in every 100. 5 = the price of 5 plates for every 100 plates.'**
  String get rStandardHelp;

  /// No description provided for @rSurcharge.
  ///
  /// In en, this message translates to:
  /// **'Emergency extra on basic dakshina'**
  String get rSurcharge;

  /// No description provided for @rSurchargeHelp.
  ///
  /// In en, this message translates to:
  /// **'Poojaris only. Chefs set their own emergency rate per plate.'**
  String get rSurchargeHelp;

  /// No description provided for @rWindow.
  ///
  /// In en, this message translates to:
  /// **'Emergency window'**
  String get rWindow;

  /// No description provided for @rWindowHelp.
  ///
  /// In en, this message translates to:
  /// **'How soon a booking counts as an emergency.'**
  String get rWindowHelp;

  /// No description provided for @rDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit to hold a slot'**
  String get rDeposit;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get unitHours;

  /// No description provided for @undoChanges.
  ///
  /// In en, this message translates to:
  /// **'Undo changes'**
  String get undoChanges;

  /// No description provided for @saveRates.
  ///
  /// In en, this message translates to:
  /// **'Save rates'**
  String get saveRates;

  /// No description provided for @ratesSaved.
  ///
  /// In en, this message translates to:
  /// **'Rates saved. They apply from now on.'**
  String get ratesSaved;

  /// No description provided for @whatTheseMean.
  ///
  /// In en, this message translates to:
  /// **'What these mean today'**
  String get whatTheseMean;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search name or phone'**
  String get searchUsers;

  /// No description provided for @onlySuperRoles.
  ///
  /// In en, this message translates to:
  /// **'Only the super admin can change roles.'**
  String get onlySuperRoles;

  /// No description provided for @noNameYet.
  ///
  /// In en, this message translates to:
  /// **'(no name yet)'**
  String get noNameYet;

  /// No description provided for @nowRole.
  ///
  /// In en, this message translates to:
  /// **'{name} is now {role}.'**
  String nowRole(String name, String role);

  /// No description provided for @totalCommission.
  ///
  /// In en, this message translates to:
  /// **'Total commission'**
  String get totalCommission;

  /// No description provided for @fromBidding.
  ///
  /// In en, this message translates to:
  /// **'Old bidding (archived)'**
  String get fromBidding;

  /// No description provided for @fromEmergencies.
  ///
  /// In en, this message translates to:
  /// **'From emergencies'**
  String get fromEmergencies;

  /// No description provided for @fromNormal.
  ///
  /// In en, this message translates to:
  /// **'From poojari bookings'**
  String get fromNormal;

  /// No description provided for @bookingsHeading.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookingsHeading;

  /// No description provided for @noEarnings.
  ///
  /// In en, this message translates to:
  /// **'No earnings yet.'**
  String get noEarnings;

  /// No description provided for @srcBidding.
  ///
  /// In en, this message translates to:
  /// **'Old bidding'**
  String get srcBidding;

  /// No description provided for @srcEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get srcEmergency;

  /// No description provided for @srcNormal.
  ///
  /// In en, this message translates to:
  /// **'Poojari'**
  String get srcNormal;

  /// No description provided for @earningLine.
  ///
  /// In en, this message translates to:
  /// **'{source} · amount {base} · paid {paid} · provider {provider}'**
  String earningLine(String source, String base, String paid, String provider);

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file.'**
  String get couldNotOpenFile;

  /// No description provided for @demoFile.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: {path}'**
  String demoFile(String path);

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedIn;

  /// No description provided for @workWithUs.
  ///
  /// In en, this message translates to:
  /// **'Work with us'**
  String get workWithUs;

  /// No description provided for @registerAsProvider.
  ///
  /// In en, this message translates to:
  /// **'Register as a poojari or chef'**
  String get registerAsProvider;

  /// No description provided for @editMyListing.
  ///
  /// In en, this message translates to:
  /// **'Edit my listing'**
  String get editMyListing;

  /// No description provided for @registerPitch.
  ///
  /// In en, this message translates to:
  /// **'Get bookings in Kadapa. Poojaris set their dakshina; chefs quote for each function.'**
  String get registerPitch;

  /// No description provided for @liveAs.
  ///
  /// In en, this message translates to:
  /// **'Live · {type}'**
  String liveAs(String type);

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportText.
  ///
  /// In en, this message translates to:
  /// **'For cancellations after a provider has accepted, disputes or payments, call {phone}.'**
  String supportText(String phone);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageFixed.
  ///
  /// In en, this message translates to:
  /// **'Chosen when you first opened the app.'**
  String get languageFixed;

  /// No description provided for @demoViewAs.
  ///
  /// In en, this message translates to:
  /// **'Demo: view the app as'**
  String get demoViewAs;

  /// No description provided for @demoNote.
  ///
  /// In en, this message translates to:
  /// **'Sample data only. Switch to try each kind of user.'**
  String get demoNote;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @joinProvider.
  ///
  /// In en, this message translates to:
  /// **'Join as a provider'**
  String get joinProvider;

  /// No description provided for @myListing.
  ///
  /// In en, this message translates to:
  /// **'My listing'**
  String get myListing;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @cityArea.
  ///
  /// In en, this message translates to:
  /// **'City and service area'**
  String get cityArea;

  /// No description provided for @specialities.
  ///
  /// In en, this message translates to:
  /// **'Specialities'**
  String get specialities;

  /// No description provided for @specHintPoojari.
  ///
  /// In en, this message translates to:
  /// **'Griha pravesham, Rudrabhishekam'**
  String get specHintPoojari;

  /// No description provided for @specHintChef.
  ///
  /// In en, this message translates to:
  /// **'Rayalaseema meals, wedding feasts'**
  String get specHintChef;

  /// No description provided for @languagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languagesLabel;

  /// No description provided for @languagesHint.
  ///
  /// In en, this message translates to:
  /// **'Telugu, Sanskrit'**
  String get languagesHint;

  /// No description provided for @expectedFee.
  ///
  /// In en, this message translates to:
  /// **'Basic dakshina (for urgent requests)'**
  String get expectedFee;

  /// No description provided for @feeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount.'**
  String get feeRequired;

  /// No description provided for @currentPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Now {price}, checked by Shubhakaryam. Changing it asks for a review.'**
  String currentPriceNote(String price);

  /// No description provided for @availableOn.
  ///
  /// In en, this message translates to:
  /// **'Available on'**
  String get availableOn;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @yourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get yourPhoto;

  /// No description provided for @photoNote.
  ///
  /// In en, this message translates to:
  /// **'A clear photo of your face. Families who know you will recognise you. Changing it later needs a new review.'**
  String get photoNote;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @photoUploaded.
  ///
  /// In en, this message translates to:
  /// **'Photo uploaded.'**
  String get photoUploaded;

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Add your photo.'**
  String get photoRequired;

  /// No description provided for @uploadId.
  ///
  /// In en, this message translates to:
  /// **'Upload ID proof (Aadhaar or PAN)'**
  String get uploadId;

  /// No description provided for @idUploadedFile.
  ///
  /// In en, this message translates to:
  /// **'ID proof: {file} · replace'**
  String idUploadedFile(String file);

  /// No description provided for @idUploadedShort.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get idUploadedShort;

  /// No description provided for @idNote.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or PDF, up to 5 MB. Only Shubhakaryam staff can see it.'**
  String get idNote;

  /// No description provided for @idRequired.
  ///
  /// In en, this message translates to:
  /// **'Upload your ID proof.'**
  String get idRequired;

  /// No description provided for @idUploadedMsg.
  ///
  /// In en, this message translates to:
  /// **'ID proof uploaded.'**
  String get idUploadedMsg;

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'Choose a file under 5 MB.'**
  String get fileTooBig;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @submitVerify.
  ///
  /// In en, this message translates to:
  /// **'Submit for verification'**
  String get submitVerify;

  /// No description provided for @savedUpdated.
  ///
  /// In en, this message translates to:
  /// **'Saved. Your listing is updated.'**
  String get savedUpdated;

  /// No description provided for @savedReview.
  ///
  /// In en, this message translates to:
  /// **'Saved. Your new photo or ID will be checked before your listing shows again.'**
  String get savedReview;

  /// No description provided for @submittedNote.
  ///
  /// In en, this message translates to:
  /// **'{name} is submitted for verification. We check your photo and ID and set your price with you, usually within 48 hours. Your listing goes live after that.'**
  String submittedNote(String name);

  /// No description provided for @msgSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in first.'**
  String get msgSignIn;

  /// No description provided for @msgProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This provider is not available.'**
  String get msgProviderUnavailable;

  /// No description provided for @msgPickFuture.
  ///
  /// In en, this message translates to:
  /// **'Pick a time in the future.'**
  String get msgPickFuture;

  /// No description provided for @msgEmergencyWindow.
  ///
  /// In en, this message translates to:
  /// **'Emergency requests are for the next {hours} hours. For later dates, book normally.'**
  String msgEmergencyWindow(String hours);

  /// No description provided for @msgTooMany.
  ///
  /// In en, this message translates to:
  /// **'You already have 3 open emergency requests.'**
  String get msgTooMany;

  /// No description provided for @msgOnlyVerified.
  ///
  /// In en, this message translates to:
  /// **'Only verified providers can accept.'**
  String get msgOnlyVerified;

  /// No description provided for @msgTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on emergency availability first.'**
  String get msgTurnOn;

  /// No description provided for @msgTaken.
  ///
  /// In en, this message translates to:
  /// **'This request has already been taken or has expired.'**
  String get msgTaken;

  /// No description provided for @msgOverBudget.
  ///
  /// In en, this message translates to:
  /// **'Your emergency amount {price} is above this family\'s budget of {budget}.'**
  String msgOverBudget(String price, String budget);

  /// No description provided for @msgOnlyOpenCancel.
  ///
  /// In en, this message translates to:
  /// **'Only open requests can be cancelled here. Call support for accepted ones.'**
  String get msgOnlyOpenCancel;

  /// No description provided for @msgAnswered.
  ///
  /// In en, this message translates to:
  /// **'Request not found or already answered.'**
  String get msgAnswered;

  /// No description provided for @msgCannotCancel.
  ///
  /// In en, this message translates to:
  /// **'This booking cannot be cancelled here.'**
  String get msgCannotCancel;

  /// No description provided for @msgOnlySuper.
  ///
  /// In en, this message translates to:
  /// **'Only the super admin can do this.'**
  String get msgOnlySuper;

  /// No description provided for @msgAdminsOnly.
  ///
  /// In en, this message translates to:
  /// **'Admins only.'**
  String get msgAdminsOnly;

  /// No description provided for @msgOwnRole.
  ///
  /// In en, this message translates to:
  /// **'You cannot change your own role.'**
  String get msgOwnRole;

  /// No description provided for @msgBadRates.
  ///
  /// In en, this message translates to:
  /// **'Check the values: {detail}'**
  String msgBadRates(String detail);

  /// No description provided for @referEarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Earn {amount}: register a poojari or chef'**
  String referEarnTitle(String amount);

  /// No description provided for @referTitleNoReward.
  ///
  /// In en, this message translates to:
  /// **'Register a poojari or chef you know'**
  String get referTitleNoReward;

  /// No description provided for @referPitch.
  ///
  /// In en, this message translates to:
  /// **'Know a poojari or chef? Register them with their photo, ID and location. You get {amount} after their first function is done.'**
  String referPitch(String amount);

  /// No description provided for @referPitchNoReward.
  ///
  /// In en, this message translates to:
  /// **'Register them with their photo, ID and location.'**
  String get referPitchNoReward;

  /// No description provided for @referScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Register a poojari or chef'**
  String get referScreenTitle;

  /// No description provided for @referBanner.
  ///
  /// In en, this message translates to:
  /// **'You get {amount} after their first function is done. We call them before listing them.'**
  String referBanner(String amount);

  /// No description provided for @referBannerNoReward.
  ///
  /// In en, this message translates to:
  /// **'We call them before listing them.'**
  String get referBannerNoReward;

  /// No description provided for @theirName.
  ///
  /// In en, this message translates to:
  /// **'Their full name'**
  String get theirName;

  /// No description provided for @theirPhone.
  ///
  /// In en, this message translates to:
  /// **'Their mobile number'**
  String get theirPhone;

  /// No description provided for @theirPhoneHelp.
  ///
  /// In en, this message translates to:
  /// **'They sign in with this number to manage their bookings.'**
  String get theirPhoneHelp;

  /// No description provided for @theirPhoto.
  ///
  /// In en, this message translates to:
  /// **'Their photo'**
  String get theirPhoto;

  /// No description provided for @theirPhotoNote.
  ///
  /// In en, this message translates to:
  /// **'A clear photo of their face, taken now.'**
  String get theirPhotoNote;

  /// No description provided for @consentLabel.
  ///
  /// In en, this message translates to:
  /// **'They agreed to be listed and to share their photo, ID and location.'**
  String get consentLabel;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Ask them first, then tick the box.'**
  String get consentRequired;

  /// No description provided for @submitReferral.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitReferral;

  /// No description provided for @referDone.
  ///
  /// In en, this message translates to:
  /// **'Thank you! We will call {name} to confirm. You get {amount} after their first function is done.'**
  String referDone(String name, String amount);

  /// No description provided for @referDoneNoReward.
  ///
  /// In en, this message translates to:
  /// **'Thank you! We will call {name} to confirm.'**
  String referDoneNoReward(String name);

  /// No description provided for @registerAnother.
  ///
  /// In en, this message translates to:
  /// **'Register another'**
  String get registerAnother;

  /// No description provided for @myReferrals.
  ///
  /// In en, this message translates to:
  /// **'People you registered'**
  String get myReferrals;

  /// No description provided for @refSummary.
  ///
  /// In en, this message translates to:
  /// **'Earned {earned} · Paid {paid}'**
  String refSummary(String earned, String paid);

  /// No description provided for @refWaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get refWaitingApproval;

  /// No description provided for @refWaitingBooking.
  ///
  /// In en, this message translates to:
  /// **'Approved · reward after first booking'**
  String get refWaitingBooking;

  /// No description provided for @refEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned {amount} · to be paid'**
  String refEarned(String amount);

  /// No description provided for @refPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String refPaid(String amount);

  /// No description provided for @refCancelled.
  ///
  /// In en, this message translates to:
  /// **'No reward'**
  String get refCancelled;

  /// No description provided for @refApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get refApproved;

  /// No description provided for @upiTitle.
  ///
  /// In en, this message translates to:
  /// **'UPI ID for rewards'**
  String get upiTitle;

  /// No description provided for @upiNotSet.
  ///
  /// In en, this message translates to:
  /// **'Add your UPI ID so we can send your rewards.'**
  String get upiNotSet;

  /// No description provided for @upiSaved.
  ///
  /// In en, this message translates to:
  /// **'UPI ID saved.'**
  String get upiSaved;

  /// No description provided for @upiInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a UPI ID like name@okaxis.'**
  String get upiInvalid;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @locationNoteSelf.
  ///
  /// In en, this message translates to:
  /// **'Taken from your phone\'s GPS at your home. Only Shubhakaryam staff can see it.'**
  String get locationNoteSelf;

  /// No description provided for @locationNoteRefer.
  ///
  /// In en, this message translates to:
  /// **'Stand at their home and take the location. Only Shubhakaryam staff can see it.'**
  String get locationNoteRefer;

  /// No description provided for @takeLocation.
  ///
  /// In en, this message translates to:
  /// **'Take location here'**
  String get takeLocation;

  /// No description provided for @retakeLocation.
  ///
  /// In en, this message translates to:
  /// **'Take again'**
  String get retakeLocation;

  /// No description provided for @gettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting location…'**
  String get gettingLocation;

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Location taken · ±{metres} m'**
  String locationSaved(int metres);

  /// No description provided for @locationRough.
  ///
  /// In en, this message translates to:
  /// **'The location is rough (±{metres} m). Try again outdoors.'**
  String locationRough(int metres);

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Take the location.'**
  String get locationRequired;

  /// No description provided for @locServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location (GPS) and try again.'**
  String get locServiceOff;

  /// No description provided for @locDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow location to continue.'**
  String get locDenied;

  /// No description provided for @locDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for this app. Allow it in your phone settings.'**
  String get locDeniedForever;

  /// No description provided for @locFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get the location. Go outside or near a window and try again.'**
  String get locFailed;

  /// No description provided for @locMocked.
  ///
  /// In en, this message translates to:
  /// **'Your phone is using a fake location app. Turn it off and try again.'**
  String get locMocked;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get openMap;

  /// No description provided for @addLocationNote.
  ///
  /// In en, this message translates to:
  /// **'Add your location. It is needed for approval.'**
  String get addLocationNote;

  /// No description provided for @noAppChip.
  ///
  /// In en, this message translates to:
  /// **'No app yet'**
  String get noAppChip;

  /// No description provided for @addedByLine.
  ///
  /// In en, this message translates to:
  /// **'Registered by {name} · reward {amount}'**
  String addedByLine(String name, String amount);

  /// No description provided for @addedByNoReward.
  ///
  /// In en, this message translates to:
  /// **'Registered by {name}'**
  String addedByNoReward(String name);

  /// No description provided for @callProvider.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callProvider;

  /// No description provided for @distanceLine.
  ///
  /// In en, this message translates to:
  /// **'{km} km from Kadapa centre · ±{metres} m'**
  String distanceLine(String km, int metres);

  /// No description provided for @flagNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location yet'**
  String get flagNoLocation;

  /// No description provided for @flagMocked.
  ///
  /// In en, this message translates to:
  /// **'Phone reported a fake GPS app'**
  String get flagMocked;

  /// No description provided for @flagFar.
  ///
  /// In en, this message translates to:
  /// **'Far from Kadapa ({km} km)'**
  String flagFar(String km);

  /// No description provided for @flagNear.
  ///
  /// In en, this message translates to:
  /// **'{name} is registered {metres} m away'**
  String flagNear(String name, int metres);

  /// No description provided for @flagNoCall.
  ///
  /// In en, this message translates to:
  /// **'Not called yet'**
  String get flagNoCall;

  /// No description provided for @callFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Call {name} first'**
  String callFirstTitle(String name);

  /// No description provided for @callFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Someone else registered this person. Call them and check that they agreed to be listed and that the details are right.'**
  String get callFirstBody;

  /// No description provided for @calledAgreed.
  ///
  /// In en, this message translates to:
  /// **'I called, they agreed'**
  String get calledAgreed;

  /// No description provided for @answerForNoApp.
  ///
  /// In en, this message translates to:
  /// **'Answer for providers without the app'**
  String get answerForNoApp;

  /// No description provided for @answerForNoAppNote.
  ///
  /// In en, this message translates to:
  /// **'Call the provider, then accept or decline for them.'**
  String get answerForNoAppNote;

  /// No description provided for @referralsTab.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get referralsTab;

  /// No description provided for @toPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get toPay;

  /// No description provided for @paidTotal.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidTotal;

  /// No description provided for @waitingCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting for function done'**
  String get waitingCount;

  /// No description provided for @rwPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get rwPending;

  /// No description provided for @rwEarned.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get rwEarned;

  /// No description provided for @rwPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get rwPaid;

  /// No description provided for @rwCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get rwCancelled;

  /// No description provided for @rewardFor.
  ///
  /// In en, this message translates to:
  /// **'Registered by {name}'**
  String rewardFor(String name);

  /// No description provided for @noUpi.
  ///
  /// In en, this message translates to:
  /// **'no UPI ID yet'**
  String get noUpi;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get markPaid;

  /// No description provided for @paidNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'UPI reference (optional)'**
  String get paidNoteLabel;

  /// No description provided for @cancelReward.
  ///
  /// In en, this message translates to:
  /// **'Cancel reward'**
  String get cancelReward;

  /// No description provided for @cancelReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get cancelReasonLabel;

  /// No description provided for @markedPaid.
  ///
  /// In en, this message translates to:
  /// **'Marked paid.'**
  String get markedPaid;

  /// No description provided for @rewardCancelled.
  ///
  /// In en, this message translates to:
  /// **'Reward cancelled.'**
  String get rewardCancelled;

  /// No description provided for @noReferrals.
  ///
  /// In en, this message translates to:
  /// **'No referrals yet.'**
  String get noReferrals;

  /// No description provided for @rRewardPoojari.
  ///
  /// In en, this message translates to:
  /// **'Reward for registering a poojari'**
  String get rRewardPoojari;

  /// No description provided for @rRewardChef.
  ///
  /// In en, this message translates to:
  /// **'Reward for registering a chef'**
  String get rRewardChef;

  /// No description provided for @rRewardHelp.
  ///
  /// In en, this message translates to:
  /// **'Paid after their first function is done. 0 = off.'**
  String get rRewardHelp;

  /// No description provided for @msgOwnNumber.
  ///
  /// In en, this message translates to:
  /// **'This is your own number. To list yourself, use \"Register as a poojari or chef\".'**
  String get msgOwnNumber;

  /// No description provided for @msgNumberTaken.
  ///
  /// In en, this message translates to:
  /// **'This number is already registered.'**
  String get msgNumberTaken;

  /// No description provided for @msgTenPerDay.
  ///
  /// In en, this message translates to:
  /// **'You can register up to 10 people a day.'**
  String get msgTenPerDay;

  /// No description provided for @msgLocationIndia.
  ///
  /// In en, this message translates to:
  /// **'Location must be in India. Turn on location and try again.'**
  String get msgLocationIndia;

  /// No description provided for @msgNeedPhoto.
  ///
  /// In en, this message translates to:
  /// **'Approval needs a photo.'**
  String get msgNeedPhoto;

  /// No description provided for @msgNeedId.
  ///
  /// In en, this message translates to:
  /// **'Approval needs an ID proof.'**
  String get msgNeedId;

  /// No description provided for @msgNeedLocation.
  ///
  /// In en, this message translates to:
  /// **'Approval needs the location.'**
  String get msgNeedLocation;

  /// No description provided for @msgCallFirst.
  ///
  /// In en, this message translates to:
  /// **'Call the provider to confirm before approving.'**
  String get msgCallFirst;

  /// No description provided for @msgOnlyEarnedPaid.
  ///
  /// In en, this message translates to:
  /// **'Only earned rewards can be marked paid.'**
  String get msgOnlyEarnedPaid;

  /// No description provided for @msgCannotCancelReward.
  ///
  /// In en, this message translates to:
  /// **'This reward cannot be cancelled.'**
  String get msgCannotCancelReward;

  /// No description provided for @msgNeedsApp.
  ///
  /// In en, this message translates to:
  /// **'Emergency availability needs the provider to use the app.'**
  String get msgNeedsApp;

  /// No description provided for @msgEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter the name.'**
  String get msgEnterName;

  /// No description provided for @msgEnterFee.
  ///
  /// In en, this message translates to:
  /// **'Enter the expected fee.'**
  String get msgEnterFee;

  /// No description provided for @msgAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo.'**
  String get msgAddPhoto;

  /// No description provided for @msgUploadId.
  ///
  /// In en, this message translates to:
  /// **'Upload the ID proof.'**
  String get msgUploadId;

  /// No description provided for @bookChefTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a Chef'**
  String get bookChefTitle;

  /// No description provided for @bookChefSub.
  ///
  /// In en, this message translates to:
  /// **'Choose your menu, get sealed quotes, pick one chef.'**
  String get bookChefSub;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @dakshinaFromLabel.
  ///
  /// In en, this message translates to:
  /// **'dakshina from'**
  String get dakshinaFromLabel;

  /// No description provided for @getQuotes.
  ///
  /// In en, this message translates to:
  /// **'Get quotes'**
  String get getQuotes;

  /// No description provided for @upToPlates.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} plates'**
  String upToPlates(int count);

  /// No description provided for @seniorPoojari.
  ///
  /// In en, this message translates to:
  /// **'Senior Poojari'**
  String get seniorPoojari;

  /// No description provided for @yearsExperience.
  ///
  /// In en, this message translates to:
  /// **'{count} years experience'**
  String yearsExperience(int count);

  /// No description provided for @ratingReviews.
  ///
  /// In en, this message translates to:
  /// **'★ {rating} ({reviews} reviews) · {done} functions done'**
  String ratingReviews(String rating, int reviews, int done);

  /// No description provided for @functionsDone.
  ///
  /// In en, this message translates to:
  /// **'{count} functions done'**
  String functionsDone(int count);

  /// No description provided for @foodSatvik.
  ///
  /// In en, this message translates to:
  /// **'Pure Satvik'**
  String get foodSatvik;

  /// No description provided for @foodVeg.
  ///
  /// In en, this message translates to:
  /// **'Veg'**
  String get foodVeg;

  /// No description provided for @foodNonveg.
  ///
  /// In en, this message translates to:
  /// **'Non-Veg'**
  String get foodNonveg;

  /// No description provided for @foodSatvikHelp.
  ///
  /// In en, this message translates to:
  /// **'No onion, no garlic. Only Satvik items, only Pure Satvik chefs.'**
  String get foodSatvikHelp;

  /// No description provided for @foodVegHelp.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian items, Satvik included.'**
  String get foodVegHelp;

  /// No description provided for @foodNonvegHelp.
  ///
  /// In en, this message translates to:
  /// **'Veg and non-veg items.'**
  String get foodNonvegHelp;

  /// No description provided for @poojasAndDakshina.
  ///
  /// In en, this message translates to:
  /// **'Poojas and dakshina'**
  String get poojasAndDakshina;

  /// No description provided for @muhurthamDakshinaLine.
  ///
  /// In en, this message translates to:
  /// **'Muhurtham day: {price}'**
  String muhurthamDakshinaLine(String price);

  /// No description provided for @noPoojasYet.
  ///
  /// In en, this message translates to:
  /// **'Dakshina not set yet.'**
  String get noPoojasYet;

  /// No description provided for @choosePooja.
  ///
  /// In en, this message translates to:
  /// **'Choose the pooja'**
  String get choosePooja;

  /// No description provided for @chooseDateTime.
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get chooseDateTime;

  /// No description provided for @dakshinaForDay.
  ///
  /// In en, this message translates to:
  /// **'Dakshina for {pooja}'**
  String dakshinaForDay(String pooja);

  /// No description provided for @muhurthamDayNote.
  ///
  /// In en, this message translates to:
  /// **'Muhurtham day dakshina applies on this date.'**
  String get muhurthamDayNote;

  /// No description provided for @bookPoojari.
  ///
  /// In en, this message translates to:
  /// **'Book Poojari'**
  String get bookPoojari;

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get booking;

  /// No description provided for @poojariBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked. This time is held for you; {name} will confirm and you will be notified.'**
  String poojariBooked(String name);

  /// No description provided for @timeTakenWarn.
  ///
  /// In en, this message translates to:
  /// **'This poojari is already booked near this time. Please choose another time.'**
  String get timeTakenWarn;

  /// No description provided for @unavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Greyed-out dates: the poojari is not available.'**
  String get unavailableHint;

  /// No description provided for @firstComeNote.
  ///
  /// In en, this message translates to:
  /// **'First come, first booked. The dakshina is the same for every family.'**
  String get firstComeNote;

  /// No description provided for @needCookTitle.
  ///
  /// In en, this message translates to:
  /// **'Need a cook for this function?'**
  String get needCookTitle;

  /// No description provided for @needCookSub.
  ///
  /// In en, this message translates to:
  /// **'We fill in the date, time and place. Pure Satvik food to start with.'**
  String get needCookSub;

  /// No description provided for @needCookBtn.
  ///
  /// In en, this message translates to:
  /// **'Find a cook'**
  String get needCookBtn;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get noReviews;

  /// No description provided for @cooksLabel.
  ///
  /// In en, this message translates to:
  /// **'Cooks'**
  String get cooksLabel;

  /// No description provided for @menuTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTitle;

  /// No description provided for @menuCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String menuCount(int count);

  /// No description provided for @workPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos of work'**
  String get workPhotosTitle;

  /// No description provided for @askQuotes.
  ///
  /// In en, this message translates to:
  /// **'Ask for quotes'**
  String get askQuotes;

  /// No description provided for @emergencyRateLine.
  ///
  /// In en, this message translates to:
  /// **'Emergency rate: {price} per plate'**
  String emergencyRateLine(String price);

  /// No description provided for @stepFood.
  ///
  /// In en, this message translates to:
  /// **'Food type'**
  String get stepFood;

  /// No description provided for @stepMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get stepMenu;

  /// No description provided for @stepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stepDetails;

  /// No description provided for @stepChefs.
  ///
  /// In en, this message translates to:
  /// **'Chefs'**
  String get stepChefs;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 4 · {name}'**
  String stepOf(int step, String name);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @searchItems.
  ///
  /// In en, this message translates to:
  /// **'Search items'**
  String get searchItems;

  /// No description provided for @selectedItems.
  ///
  /// In en, this message translates to:
  /// **'Selected items ({count})'**
  String selectedItems(int count);

  /// No description provided for @noneSelected.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected yet. Tick the items you want.'**
  String get noneSelected;

  /// No description provided for @addCustomItem.
  ///
  /// In en, this message translates to:
  /// **'Item not in the list? Add it'**
  String get addCustomItem;

  /// No description provided for @customItemHint.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get customItemHint;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @customTag.
  ///
  /// In en, this message translates to:
  /// **'your item'**
  String get customTag;

  /// No description provided for @customItemsNote.
  ///
  /// In en, this message translates to:
  /// **'Your own items go to the chefs too, and they quote for them.'**
  String get customItemsNote;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found.'**
  String get noItemsFound;

  /// No description provided for @platesLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of plates'**
  String get platesLabel;

  /// No description provided for @functionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Function'**
  String get functionTypeLabel;

  /// No description provided for @functionHint.
  ///
  /// In en, this message translates to:
  /// **'Gruhapravesam, wedding, birthday…'**
  String get functionHint;

  /// No description provided for @eventAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Date and time: {when}'**
  String eventAtLabel(String when);

  /// No description provided for @satvikExtras.
  ///
  /// In en, this message translates to:
  /// **'Satvik extras'**
  String get satvikExtras;

  /// No description provided for @madiLabel.
  ///
  /// In en, this message translates to:
  /// **'Madi cooking (after bath, in madi clothes)'**
  String get madiLabel;

  /// No description provided for @naivedyamLabel.
  ///
  /// In en, this message translates to:
  /// **'Naivedyam to God before serving'**
  String get naivedyamLabel;

  /// No description provided for @deadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Chefs can send quotes for'**
  String get deadlineLabel;

  /// No description provided for @hoursCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hours'**
  String hoursCount(int count);

  /// No description provided for @findingChefs.
  ///
  /// In en, this message translates to:
  /// **'Finding chefs…'**
  String get findingChefs;

  /// No description provided for @matchingChefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chefs who cook all {count} items'**
  String matchingChefsTitle(int count);

  /// No description provided for @matchingNote.
  ///
  /// In en, this message translates to:
  /// **'Free on your date, take {plates} plates, and cook your food type.'**
  String matchingNote(int plates);

  /// No description provided for @noFullMatch.
  ///
  /// In en, this message translates to:
  /// **'No chef cooks all your items. These come closest:'**
  String get noFullMatch;

  /// No description provided for @noChefsAtAll.
  ///
  /// In en, this message translates to:
  /// **'No chef is free for this date and number of plates. Try another date or fewer plates.'**
  String get noChefsAtAll;

  /// No description provided for @canMakeXofY.
  ///
  /// In en, this message translates to:
  /// **'Can make {x} of {y} items'**
  String canMakeXofY(int x, int y);

  /// No description provided for @missingItems.
  ///
  /// In en, this message translates to:
  /// **'Missing: {items}'**
  String missingItems(String items);

  /// No description provided for @sendToAll.
  ///
  /// In en, this message translates to:
  /// **'Send to all matching chefs'**
  String get sendToAll;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request ({count})'**
  String sendRequest(int count);

  /// No description provided for @requestSentChefs.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {count} chefs. Quotes come in within {hours} hours.'**
  String requestSentChefs(int count, int hours);

  /// No description provided for @quotesSealedNote.
  ///
  /// In en, this message translates to:
  /// **'Each chef sees only their own quote. You see all of them.'**
  String get quotesSealedNote;

  /// No description provided for @crDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Cooking request'**
  String get crDetailTitle;

  /// No description provided for @platesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} plates'**
  String platesCount(int count);

  /// No description provided for @quotesClose.
  ///
  /// In en, this message translates to:
  /// **'Quotes close {when}'**
  String quotesClose(String when);

  /// No description provided for @quotesClosed.
  ///
  /// In en, this message translates to:
  /// **'Quote time is over'**
  String get quotesClosed;

  /// No description provided for @quotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotes ({count})'**
  String quotesTitle(int count);

  /// No description provided for @sortPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get sortPrice;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortRating;

  /// No description provided for @sortDone.
  ///
  /// In en, this message translates to:
  /// **'Functions'**
  String get sortDone;

  /// No description provided for @perPlate.
  ///
  /// In en, this message translates to:
  /// **'{price} per plate'**
  String perPlate(String price);

  /// No description provided for @totalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total {price}'**
  String totalPrice(String price);

  /// No description provided for @incGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get incGroceries;

  /// No description provided for @incVessels.
  ///
  /// In en, this message translates to:
  /// **'Vessels'**
  String get incVessels;

  /// No description provided for @incStaff.
  ///
  /// In en, this message translates to:
  /// **'Serving staff'**
  String get incStaff;

  /// No description provided for @incCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get incCleaning;

  /// No description provided for @incLeaves.
  ///
  /// In en, this message translates to:
  /// **'Banana leaves / plates'**
  String get incLeaves;

  /// No description provided for @cookingOnly.
  ///
  /// In en, this message translates to:
  /// **'Cooking only'**
  String get cookingOnly;

  /// No description provided for @noQuotesYet.
  ///
  /// In en, this message translates to:
  /// **'No quotes yet. The chefs have been told.'**
  String get noQuotesYet;

  /// No description provided for @waitingChefs.
  ///
  /// In en, this message translates to:
  /// **'{count} not quoted yet'**
  String waitingChefs(int count);

  /// No description provided for @declinedChefs.
  ///
  /// In en, this message translates to:
  /// **'{count} declined'**
  String declinedChefs(int count);

  /// No description provided for @selectChef.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectChef;

  /// No description provided for @confirmChefQ.
  ///
  /// In en, this message translates to:
  /// **'Book {name} for {total}?'**
  String confirmChefQ(String name, String total);

  /// No description provided for @confirmChefBody.
  ///
  /// In en, this message translates to:
  /// **'The other chefs will be told they were not selected this time.'**
  String get confirmChefBody;

  /// No description provided for @confirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmBtn;

  /// No description provided for @chefBookedMsg.
  ///
  /// In en, this message translates to:
  /// **'Booked. {name} has been told.'**
  String chefBookedMsg(String name);

  /// No description provided for @extendDeadline.
  ///
  /// In en, this message translates to:
  /// **'Extend deadline (once)'**
  String get extendDeadline;

  /// No description provided for @deadlineExtendedMsg.
  ///
  /// In en, this message translates to:
  /// **'Deadline extended. The chefs have been told.'**
  String get deadlineExtendedMsg;

  /// No description provided for @cancelChefRequestQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this cooking request?'**
  String get cancelChefRequestQ;

  /// No description provided for @bookedChef.
  ///
  /// In en, this message translates to:
  /// **'Booked: {name}'**
  String bookedChef(String name);

  /// No description provided for @crOpen.
  ///
  /// In en, this message translates to:
  /// **'Waiting for quotes'**
  String get crOpen;

  /// No description provided for @crBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get crBooked;

  /// No description provided for @crCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get crCancelled;

  /// No description provided for @crExpired.
  ///
  /// In en, this message translates to:
  /// **'No chef chosen'**
  String get crExpired;

  /// No description provided for @quotesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} quotes'**
  String quotesCount(int count);

  /// No description provided for @cookingRequests.
  ///
  /// In en, this message translates to:
  /// **'Cooking requests'**
  String get cookingRequests;

  /// No description provided for @noCookingRequests.
  ///
  /// In en, this message translates to:
  /// **'No cooking requests.'**
  String get noCookingRequests;

  /// No description provided for @itemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String itemsTitle(int count);

  /// No description provided for @satvikExtrasLine.
  ///
  /// In en, this message translates to:
  /// **'Madi: {madi} · Naivedyam first: {naivedyam}'**
  String satvikExtrasLine(String madi, String naivedyam);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @chefInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Cooking requests for you'**
  String get chefInboxTitle;

  /// No description provided for @noChefInbox.
  ///
  /// In en, this message translates to:
  /// **'No cooking requests yet.'**
  String get noChefInbox;

  /// No description provided for @invInvited.
  ///
  /// In en, this message translates to:
  /// **'Quote now'**
  String get invInvited;

  /// No description provided for @invQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quoted'**
  String get invQuoted;

  /// No description provided for @invDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get invDeclined;

  /// No description provided for @invSelected.
  ///
  /// In en, this message translates to:
  /// **'You\'re booked'**
  String get invSelected;

  /// No description provided for @invNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected this time'**
  String get invNotSelected;

  /// No description provided for @quoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your quote'**
  String get quoteTitle;

  /// No description provided for @pricePerPlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Your price per plate'**
  String get pricePerPlateLabel;

  /// No description provided for @minPerPlateHelp.
  ///
  /// In en, this message translates to:
  /// **'At least {price} per plate for {food}'**
  String minPerPlateHelp(String price, String food);

  /// No description provided for @totalAuto.
  ///
  /// In en, this message translates to:
  /// **'{plates} plates × {per} = {total}'**
  String totalAuto(int plates, String per, String total);

  /// No description provided for @quoteIncludesQ.
  ///
  /// In en, this message translates to:
  /// **'Your price includes'**
  String get quoteIncludesQ;

  /// No description provided for @quoteNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the family (optional)'**
  String get quoteNote;

  /// No description provided for @sendQuote.
  ///
  /// In en, this message translates to:
  /// **'Send quote'**
  String get sendQuote;

  /// No description provided for @updateQuote.
  ///
  /// In en, this message translates to:
  /// **'Update quote'**
  String get updateQuote;

  /// No description provided for @quoteSent.
  ///
  /// In en, this message translates to:
  /// **'Quote sent. Only the family sees it.'**
  String get quoteSent;

  /// No description provided for @declineRequestQ.
  ///
  /// In en, this message translates to:
  /// **'Decline this request?'**
  String get declineRequestQ;

  /// No description provided for @declinedRequestMsg.
  ///
  /// In en, this message translates to:
  /// **'Declined. The family will not see you on this request.'**
  String get declinedRequestMsg;

  /// No description provided for @quoteSealedChef.
  ///
  /// In en, this message translates to:
  /// **'Sealed quote: other chefs cannot see your price, and you cannot see theirs.'**
  String get quoteSealedChef;

  /// No description provided for @familyNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes from the family'**
  String get familyNotes;

  /// No description provided for @quoteForNoApp.
  ///
  /// In en, this message translates to:
  /// **'Quote for chefs without the app'**
  String get quoteForNoApp;

  /// No description provided for @quoteForNoAppNote.
  ///
  /// In en, this message translates to:
  /// **'Call the chef, read out the menu, and enter their price per plate.'**
  String get quoteForNoAppNote;

  /// No description provided for @quoteForName.
  ///
  /// In en, this message translates to:
  /// **'Quote for {name}'**
  String quoteForName(String name);

  /// No description provided for @dakshinaCount.
  ///
  /// In en, this message translates to:
  /// **'Dakshina set for {count} poojas'**
  String dakshinaCount(int count);

  /// No description provided for @dakshinaLabel.
  ///
  /// In en, this message translates to:
  /// **'Dakshina'**
  String get dakshinaLabel;

  /// No description provided for @muhurthamDakshinaLabel.
  ///
  /// In en, this message translates to:
  /// **'Muhurtham day dakshina (optional)'**
  String get muhurthamDakshinaLabel;

  /// No description provided for @muhurthamDakshinaHelp.
  ///
  /// In en, this message translates to:
  /// **'For busy auspicious days. At least the normal dakshina.'**
  String get muhurthamDakshinaHelp;

  /// No description provided for @dakshinaFamilyNote.
  ///
  /// In en, this message translates to:
  /// **'Families see one dakshina for each pooja. Your muhurtham day dakshina applies on the days you mark. Only you can change these.'**
  String get dakshinaFamilyNote;

  /// No description provided for @iPerformThis.
  ///
  /// In en, this message translates to:
  /// **'I perform this pooja'**
  String get iPerformThis;

  /// No description provided for @savedShort.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get savedShort;

  /// No description provided for @unavailableDates.
  ///
  /// In en, this message translates to:
  /// **'Unavailable dates'**
  String get unavailableDates;

  /// No description provided for @addDate.
  ///
  /// In en, this message translates to:
  /// **'Add a date'**
  String get addDate;

  /// No description provided for @unavailableNote.
  ///
  /// In en, this message translates to:
  /// **'Families cannot book you on these dates.'**
  String get unavailableNote;

  /// No description provided for @noneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet.'**
  String get noneYet;

  /// No description provided for @myMenu.
  ///
  /// In en, this message translates to:
  /// **'My menu and plates'**
  String get myMenu;

  /// No description provided for @menuSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} items on your menu · up to {plates} plates'**
  String menuSummary(int count, int plates);

  /// No description provided for @menuSummaryNoPlates.
  ///
  /// In en, this message translates to:
  /// **'{count} items on your menu · set your maximum plates to get requests'**
  String menuSummaryNoPlates(int count);

  /// No description provided for @maxPlatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum plates you can cook'**
  String get maxPlatesLabel;

  /// No description provided for @foodTypesLabel.
  ///
  /// In en, this message translates to:
  /// **'Food you cook'**
  String get foodTypesLabel;

  /// No description provided for @satvikReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Turning on Pure Satvik sends your listing for a quick check again.'**
  String get satvikReviewNote;

  /// No description provided for @emergencyRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency rate per plate (optional)'**
  String get emergencyRateLabel;

  /// No description provided for @tickItems.
  ///
  /// In en, this message translates to:
  /// **'Tick the items you cook'**
  String get tickItems;

  /// No description provided for @workPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos of my work'**
  String get workPhotos;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 12 photos'**
  String photosCount(int count);

  /// No description provided for @removePhotoQ.
  ///
  /// In en, this message translates to:
  /// **'Remove this photo?'**
  String get removePhotoQ;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @experienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get experienceLabel;

  /// No description provided for @usualPerPlate.
  ///
  /// In en, this message translates to:
  /// **'Usual price per plate'**
  String get usualPerPlate;

  /// No description provided for @poojaLine.
  ///
  /// In en, this message translates to:
  /// **'{pooja} · dakshina {price}'**
  String poojaLine(String pooja, String price);

  /// No description provided for @extraDakshinaGot.
  ///
  /// In en, this message translates to:
  /// **'Extra dakshina {price}'**
  String extraDakshinaGot(String price);

  /// No description provided for @editListingFor.
  ///
  /// In en, this message translates to:
  /// **'Dakshina, dates, menu'**
  String get editListingFor;

  /// No description provided for @giveExtraDakshina.
  ///
  /// In en, this message translates to:
  /// **'Give extra dakshina'**
  String get giveExtraDakshina;

  /// No description provided for @extraDakshinaHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Only you and the poojari see this. It is never shown to others or used for ranking.'**
  String get extraDakshinaHelp;

  /// No description provided for @extraDakshinaThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The poojari has been told.'**
  String get extraDakshinaThanks;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String rateTitle(String name);

  /// No description provided for @reviewComment.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get reviewComment;

  /// No description provided for @reviewThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your review.'**
  String get reviewThanks;

  /// No description provided for @rated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get rated;

  /// No description provided for @dakshinaAmount.
  ///
  /// In en, this message translates to:
  /// **'Dakshina {price}'**
  String dakshinaAmount(String price);

  /// No description provided for @viewRequest.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewRequest;

  /// No description provided for @readyNowPlate.
  ///
  /// In en, this message translates to:
  /// **'{count} ready now · from {price} per plate'**
  String readyNowPlate(int count, String price);

  /// No description provided for @setEmergencyRateFirst.
  ///
  /// In en, this message translates to:
  /// **'Set your emergency rate per plate in \"My menu and plates\" to accept urgent requests.'**
  String get setEmergencyRateFirst;

  /// No description provided for @menuTab.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTab;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItem;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @nameEnLabel.
  ///
  /// In en, this message translates to:
  /// **'Name in English letters'**
  String get nameEnLabel;

  /// No description provided for @nameEnHelp.
  ///
  /// In en, this message translates to:
  /// **'The Telugu name written in English, like \"Vadalu\".'**
  String get nameEnHelp;

  /// No description provided for @nameTeLabel.
  ///
  /// In en, this message translates to:
  /// **'Name in Telugu'**
  String get nameTeLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shown to families and chefs'**
  String get activeLabel;

  /// No description provided for @hiddenChip.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenChip;

  /// No description provided for @muhurthamDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Muhurtham days'**
  String get muhurthamDaysTitle;

  /// No description provided for @muhurthamDaysNote.
  ///
  /// In en, this message translates to:
  /// **'On these days, poojaris\' muhurtham day dakshina applies.'**
  String get muhurthamDaysNote;

  /// No description provided for @rPoojariCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission on dakshina'**
  String get rPoojariCommission;

  /// No description provided for @rPoojariCommissionHelp.
  ///
  /// In en, this message translates to:
  /// **'0 = poojari bookings are free. Never taken on extra dakshina.'**
  String get rPoojariCommissionHelp;

  /// No description provided for @rMinVeg.
  ///
  /// In en, this message translates to:
  /// **'Minimum per plate · Veg'**
  String get rMinVeg;

  /// No description provided for @rMinNonveg.
  ///
  /// In en, this message translates to:
  /// **'Minimum per plate · Non-Veg'**
  String get rMinNonveg;

  /// No description provided for @rMinSatvik.
  ///
  /// In en, this message translates to:
  /// **'Minimum per plate · Pure Satvik'**
  String get rMinSatvik;

  /// No description provided for @rMinHelp.
  ///
  /// In en, this message translates to:
  /// **'Chef quotes below this are refused.'**
  String get rMinHelp;

  /// No description provided for @samplePoojari.
  ///
  /// In en, this message translates to:
  /// **'Dakshina of {total} → you {mine}, poojari {theirs}.'**
  String samplePoojari(String total, String mine, String theirs);

  /// No description provided for @sampleChef.
  ///
  /// In en, this message translates to:
  /// **'Chef booking of {total} → you {mine}, chef {theirs}.'**
  String sampleChef(String total, String mine, String theirs);

  /// No description provided for @fromChefs.
  ///
  /// In en, this message translates to:
  /// **'From chef bookings'**
  String get fromChefs;

  /// No description provided for @srcChef.
  ///
  /// In en, this message translates to:
  /// **'Chef'**
  String get srcChef;

  /// No description provided for @nBookingNew.
  ///
  /// In en, this message translates to:
  /// **'New booking: {pooja} on {when}'**
  String nBookingNew(String pooja, String when);

  /// No description provided for @nBookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{name} confirmed your booking for {when}'**
  String nBookingConfirmed(String name, String when);

  /// No description provided for @nBookingDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot come on {when}. Please book another.'**
  String nBookingDeclined(String name, String when);

  /// No description provided for @nExtraDakshina.
  ///
  /// In en, this message translates to:
  /// **'A family gave you extra dakshina of {price}'**
  String nExtraDakshina(String price);

  /// No description provided for @nChefRequestNew.
  ///
  /// In en, this message translates to:
  /// **'New cooking request: {function}, {plates} plates, {when}'**
  String nChefRequestNew(String function, int plates, String when);

  /// No description provided for @nQuoteReceived.
  ///
  /// In en, this message translates to:
  /// **'{name} sent a quote for {function}'**
  String nQuoteReceived(String name, String function);

  /// No description provided for @nDeadlineExtended.
  ///
  /// In en, this message translates to:
  /// **'Quotes for {function} now close {when}'**
  String nDeadlineExtended(String function, String when);

  /// No description provided for @nChefSelected.
  ///
  /// In en, this message translates to:
  /// **'You\'re booked: {function} on {when}, total {price}'**
  String nChefSelected(String function, String when, String price);

  /// No description provided for @nChefNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected this time: {function}'**
  String nChefNotSelected(String function);

  /// No description provided for @nChefRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'The family cancelled: {function}'**
  String nChefRequestCancelled(String function);

  /// No description provided for @nEmergencyAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your urgent request · {price}'**
  String nEmergencyAccepted(String name, String price);

  /// No description provided for @msgChefsViaRequest.
  ///
  /// In en, this message translates to:
  /// **'Chefs are booked through a cooking request.'**
  String get msgChefsViaRequest;

  /// No description provided for @msgNoSuchPooja.
  ///
  /// In en, this message translates to:
  /// **'This poojari does not perform this pooja.'**
  String get msgNoSuchPooja;

  /// No description provided for @msgPoojariUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The poojari is not available on this date.'**
  String get msgPoojariUnavailable;

  /// No description provided for @msgMinPlate.
  ///
  /// In en, this message translates to:
  /// **'The minimum is {price} per plate for this food type. Please quote at least that.'**
  String msgMinPlate(String price);

  /// No description provided for @msgDeadlinePassed.
  ///
  /// In en, this message translates to:
  /// **'The quote deadline has passed.'**
  String get msgDeadlinePassed;

  /// No description provided for @msgNotInvited.
  ///
  /// In en, this message translates to:
  /// **'You were not asked to quote on this request.'**
  String get msgNotInvited;

  /// No description provided for @msgRequestClosed.
  ///
  /// In en, this message translates to:
  /// **'This request is closed.'**
  String get msgRequestClosed;

  /// No description provided for @msgOnlySatvik.
  ///
  /// In en, this message translates to:
  /// **'Only Pure Satvik chefs can quote on this request.'**
  String get msgOnlySatvik;

  /// No description provided for @msgExtendOnce.
  ///
  /// In en, this message translates to:
  /// **'The deadline can be extended only once.'**
  String get msgExtendOnce;

  /// No description provided for @msgPastFunction.
  ///
  /// In en, this message translates to:
  /// **'The deadline cannot go past the function.'**
  String get msgPastFunction;

  /// No description provided for @msgPlates.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of plates (10 to 10,000).'**
  String get msgPlates;

  /// No description provided for @msgFunctionType.
  ///
  /// In en, this message translates to:
  /// **'Enter the function type.'**
  String get msgFunctionType;

  /// No description provided for @msgDeadlineBeforeFunction.
  ///
  /// In en, this message translates to:
  /// **'The quote deadline must end before the function. Choose a shorter deadline or a later date.'**
  String get msgDeadlineBeforeFunction;

  /// No description provided for @msgSelectItem.
  ///
  /// In en, this message translates to:
  /// **'Select at least one item.'**
  String get msgSelectItem;

  /// No description provided for @msgItemsFood.
  ///
  /// In en, this message translates to:
  /// **'Some items do not suit the food type.'**
  String get msgItemsFood;

  /// No description provided for @msgSelectChef.
  ///
  /// In en, this message translates to:
  /// **'Select at least one chef.'**
  String get msgSelectChef;

  /// No description provided for @msgUpTo20.
  ///
  /// In en, this message translates to:
  /// **'Select up to 20 chefs.'**
  String get msgUpTo20;

  /// No description provided for @msgChefsNotFree.
  ///
  /// In en, this message translates to:
  /// **'Some selected chefs are not available for this request.'**
  String get msgChefsNotFree;

  /// No description provided for @msgChefNoLongerFree.
  ///
  /// In en, this message translates to:
  /// **'This chef is no longer free on that date. Please choose another quote.'**
  String get msgChefNoLongerFree;

  /// No description provided for @msgFiveRequests.
  ///
  /// In en, this message translates to:
  /// **'You already have 5 open cooking requests.'**
  String get msgFiveRequests;

  /// No description provided for @msgRateAfter.
  ///
  /// In en, this message translates to:
  /// **'You can rate after the function.'**
  String get msgRateAfter;

  /// No description provided for @msgTwelvePhotos.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 12 photos.'**
  String get msgTwelvePhotos;

  /// No description provided for @msgAmountMax.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount up to ₹1,00,000.'**
  String get msgAmountMax;

  /// No description provided for @msgMuhurthamLow.
  ///
  /// In en, this message translates to:
  /// **'Muhurtham day dakshina must be at least the normal dakshina.'**
  String get msgMuhurthamLow;

  /// No description provided for @msgMorePlates.
  ///
  /// In en, this message translates to:
  /// **'This is more plates than your maximum.'**
  String get msgMorePlates;

  /// No description provided for @msgSetRate.
  ///
  /// In en, this message translates to:
  /// **'Set your emergency rate per plate first.'**
  String get msgSetRate;

  /// No description provided for @msgYouDeclined.
  ///
  /// In en, this message translates to:
  /// **'You have declined this request.'**
  String get msgYouDeclined;

  /// No description provided for @msgBiddingEnded.
  ///
  /// In en, this message translates to:
  /// **'Bidding has ended. Book at the fixed dakshina, or ask chefs for quotes.'**
  String get msgBiddingEnded;

  /// No description provided for @callShubhakaryam.
  ///
  /// In en, this message translates to:
  /// **'Call Shubhakaryam'**
  String get callShubhakaryam;

  /// No description provided for @poojariCallNote.
  ///
  /// In en, this message translates to:
  /// **'We connect you with the poojari. If he does not answer, call us and we will give you his number.'**
  String get poojariCallNote;

  /// No description provided for @chefCallNote.
  ///
  /// In en, this message translates to:
  /// **'For anything about the cooking, call us. We speak to the chef for you.'**
  String get chefCallNote;

  /// No description provided for @markFunctionDone.
  ///
  /// In en, this message translates to:
  /// **'Function done'**
  String get markFunctionDone;

  /// No description provided for @functionDoneThanks.
  ///
  /// In en, this message translates to:
  /// **'Marked as done. Thank you!'**
  String get functionDoneThanks;

  /// No description provided for @chefSideCallNote.
  ///
  /// In en, this message translates to:
  /// **'Shubhakaryam gives you the address and the family\'s needs. Call us for anything.'**
  String get chefSideCallNote;

  /// No description provided for @commissionLine.
  ///
  /// In en, this message translates to:
  /// **'Our commission: {percent} plates in every 100 ({amount}). You receive {payout}.'**
  String commissionLine(int percent, String amount, String payout);

  /// No description provided for @noContactHelp.
  ///
  /// In en, this message translates to:
  /// **'No phone numbers, emails or links. Shubhakaryam connects you.'**
  String get noContactHelp;

  /// No description provided for @confirmedChef.
  ///
  /// In en, this message translates to:
  /// **'Confirmed. Shubhakaryam will give you the details.'**
  String get confirmedChef;

  /// No description provided for @noEmergencyDakshina.
  ///
  /// In en, this message translates to:
  /// **'Emergency dakshina not set yet.'**
  String get noEmergencyDakshina;

  /// No description provided for @emergencyDakshinaLine.
  ///
  /// In en, this message translates to:
  /// **'Your emergency dakshina: {price}'**
  String emergencyDakshinaLine(String price);

  /// No description provided for @setEmergencyDakshinaFirst.
  ///
  /// In en, this message translates to:
  /// **'Set your emergency dakshina in \"My dakshina\" to accept urgent requests.'**
  String get setEmergencyDakshinaFirst;

  /// No description provided for @askInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Families asking for a poojari'**
  String get askInboxTitle;

  /// No description provided for @noAskInbox.
  ///
  /// In en, this message translates to:
  /// **'No requests from families right now.'**
  String get noAskInbox;

  /// No description provided for @repliesClose.
  ///
  /// In en, this message translates to:
  /// **'reply by {time}'**
  String repliesClose(String time);

  /// No description provided for @prInvited.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get prInvited;

  /// No description provided for @prReplied.
  ///
  /// In en, this message translates to:
  /// **'Replied'**
  String get prReplied;

  /// No description provided for @prDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get prDeclined;

  /// No description provided for @prSelected.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get prSelected;

  /// No description provided for @prNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get prNotSelected;

  /// No description provided for @noContactMsg.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers, emails and links are not allowed here. Shubhakaryam connects you.'**
  String get noContactMsg;

  /// No description provided for @msgOwnDakshina.
  ///
  /// In en, this message translates to:
  /// **'Only the poojari sets his own dakshina.'**
  String get msgOwnDakshina;

  /// No description provided for @msgNeedPooja.
  ///
  /// In en, this message translates to:
  /// **'Approval needs at least one pooja with its dakshina.'**
  String get msgNeedPooja;

  /// No description provided for @msgSetEmergencyDakshina.
  ///
  /// In en, this message translates to:
  /// **'Set your emergency dakshina first.'**
  String get msgSetEmergencyDakshina;

  /// No description provided for @msgDoneAfter.
  ///
  /// In en, this message translates to:
  /// **'This can be marked done after the function, on a confirmed booking.'**
  String get msgDoneAfter;

  /// No description provided for @msgUseEmergency.
  ///
  /// In en, this message translates to:
  /// **'For a function within 12 hours, use Emergency.'**
  String get msgUseEmergency;

  /// No description provided for @msgWithinYear.
  ///
  /// In en, this message translates to:
  /// **'Pick a date within a year.'**
  String get msgWithinYear;

  /// No description provided for @msgNotes500.
  ///
  /// In en, this message translates to:
  /// **'Notes can be up to 500 letters.'**
  String get msgNotes500;

  /// No description provided for @msgThreeAsks.
  ///
  /// In en, this message translates to:
  /// **'You already have 3 open requests to poojaris.'**
  String get msgThreeAsks;

  /// No description provided for @msgNoPoojariFree.
  ///
  /// In en, this message translates to:
  /// **'No poojari is free for this pooja at that time. Try another date.'**
  String get msgNoPoojariFree;

  /// No description provided for @msgNotSentToYou.
  ///
  /// In en, this message translates to:
  /// **'This request was not sent to you.'**
  String get msgNotSentToYou;

  /// No description provided for @msgReplyEnded.
  ///
  /// In en, this message translates to:
  /// **'The reply time has ended.'**
  String get msgReplyEnded;

  /// No description provided for @msgDakshinaOnePooja.
  ///
  /// In en, this message translates to:
  /// **'Enter the dakshina for at least one pooja.'**
  String get msgDakshinaOnePooja;

  /// No description provided for @msgEnterDakshina.
  ///
  /// In en, this message translates to:
  /// **'Enter the dakshina.'**
  String get msgEnterDakshina;

  /// No description provided for @msgPoojariNoLongerFree.
  ///
  /// In en, this message translates to:
  /// **'This poojari is no longer free at that time. Please choose another.'**
  String get msgPoojariNoLongerFree;

  /// No description provided for @nAskNew.
  ///
  /// In en, this message translates to:
  /// **'A family asks for a poojari: {pooja}, {time}. Reply with your dakshina.'**
  String nAskNew(String pooja, String time);

  /// No description provided for @nAskReply.
  ///
  /// In en, this message translates to:
  /// **'{poojari} replied for {pooja}.'**
  String nAskReply(String poojari, String pooja);

  /// No description provided for @nAskSelected.
  ///
  /// In en, this message translates to:
  /// **'You are booked: {pooja}, {time}, dakshina {dakshina}.'**
  String nAskSelected(String pooja, String time, String dakshina);

  /// No description provided for @nAskNotSelected.
  ///
  /// In en, this message translates to:
  /// **'The family chose another poojari for {pooja} this time.'**
  String nAskNotSelected(String pooja);

  /// No description provided for @nAskCancelled.
  ///
  /// In en, this message translates to:
  /// **'The family cancelled their request for {pooja}.'**
  String nAskCancelled(String pooja);

  /// No description provided for @tabAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get tabAsk;

  /// No description provided for @askTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask all poojaris'**
  String get askTitle;

  /// No description provided for @askIntro.
  ///
  /// In en, this message translates to:
  /// **'Not sure whom to choose? Tell us the pooja and the date. Every free poojari for that pooja replies with his dakshina within {hours} hours. Only you see the replies. You choose.'**
  String askIntro(int hours);

  /// No description provided for @askNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get askNewRequest;

  /// No description provided for @askMyRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get askMyRequests;

  /// No description provided for @askNoRequests.
  ///
  /// In en, this message translates to:
  /// **'You have not asked yet.'**
  String get askNoRequests;

  /// No description provided for @askReplyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no replies yet} =1{1 reply} other{{count} replies}}'**
  String askReplyCount(int count);

  /// No description provided for @askNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No poojari is free for this pooja at that time. Try another date.'**
  String get askNoMatch;

  /// No description provided for @askWillReach.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 poojari will get your request.} other{{count} poojaris will get your request.}}'**
  String askWillReach(int count);

  /// No description provided for @askSend.
  ///
  /// In en, this message translates to:
  /// **'Send to poojaris'**
  String get askSend;

  /// No description provided for @askSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {count} poojaris. Replies come in within {hours} hours.'**
  String askSent(int count, int hours);

  /// No description provided for @askNotFound.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get askNotFound;

  /// No description provided for @askRepliesTitle.
  ///
  /// In en, this message translates to:
  /// **'Replies ({count})'**
  String askRepliesTitle(int count);

  /// No description provided for @askSortDakshina.
  ///
  /// In en, this message translates to:
  /// **'Dakshina'**
  String get askSortDakshina;

  /// No description provided for @askSortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get askSortRating;

  /// No description provided for @askOnlyYouSee.
  ///
  /// In en, this message translates to:
  /// **'Only you see these replies. No poojari sees another\'s.'**
  String get askOnlyYouSee;

  /// No description provided for @askWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for replies. We will tell you as they come.'**
  String get askWaiting;

  /// No description provided for @askNoReplies.
  ///
  /// In en, this message translates to:
  /// **'No poojari replied this time.'**
  String get askNoReplies;

  /// No description provided for @askCancelQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request to poojaris?'**
  String get askCancelQ;

  /// No description provided for @askChooseQ.
  ///
  /// In en, this message translates to:
  /// **'Book {name} for {dakshina}?'**
  String askChooseQ(String name, String dakshina);

  /// No description provided for @askChooseBody.
  ///
  /// In en, this message translates to:
  /// **'The other poojaris will be told they were not selected this time.'**
  String get askChooseBody;

  /// No description provided for @askBookedMsg.
  ///
  /// In en, this message translates to:
  /// **'Booked. {name} has been told.'**
  String askBookedMsg(String name);

  /// No description provided for @askChooseBtn.
  ///
  /// In en, this message translates to:
  /// **'Book Poojari'**
  String get askChooseBtn;

  /// No description provided for @askSentTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sent to 1 poojari} other{Sent to {count} poojaris}}'**
  String askSentTo(int count);

  /// No description provided for @askRepliesBy.
  ///
  /// In en, this message translates to:
  /// **'Replies by {time}'**
  String askRepliesBy(String time);

  /// No description provided for @askReplyTimeOver.
  ///
  /// In en, this message translates to:
  /// **'The reply time is over.'**
  String get askReplyTimeOver;

  /// No description provided for @askYouAreBooked.
  ///
  /// In en, this message translates to:
  /// **'The family booked you. Dakshina {dakshina}.'**
  String askYouAreBooked(String dakshina);

  /// No description provided for @askNotSelectedBox.
  ///
  /// In en, this message translates to:
  /// **'The family chose another poojari this time.'**
  String get askNotSelectedBox;

  /// No description provided for @askYouDeclined.
  ///
  /// In en, this message translates to:
  /// **'You declined this request.'**
  String get askYouDeclined;

  /// No description provided for @askFamilyCancelled.
  ///
  /// In en, this message translates to:
  /// **'The family cancelled this request.'**
  String get askFamilyCancelled;

  /// No description provided for @askPrivateReply.
  ///
  /// In en, this message translates to:
  /// **'Reply with your dakshina. Only the family sees it; other poojaris do not.'**
  String get askPrivateReply;

  /// No description provided for @askReplySent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent to the family.'**
  String get askReplySent;

  /// No description provided for @askSendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get askSendReply;

  /// No description provided for @askUpdateReply.
  ///
  /// In en, this message translates to:
  /// **'Update reply'**
  String get askUpdateReply;

  /// No description provided for @myMuhurthamDays.
  ///
  /// In en, this message translates to:
  /// **'My muhurtham days'**
  String get myMuhurthamDays;

  /// No description provided for @myMuhurthamDaysNote.
  ///
  /// In en, this message translates to:
  /// **'On the days you mark here, your muhurtham day dakshina applies.'**
  String get myMuhurthamDaysNote;

  /// No description provided for @poojariOwnDakshinaNote.
  ///
  /// In en, this message translates to:
  /// **'The poojari sets his own dakshina and muhurtham days.'**
  String get poojariOwnDakshinaNote;

  /// No description provided for @emergencyDakshinaTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency dakshina'**
  String get emergencyDakshinaTitle;

  /// No description provided for @emergencyDakshinaHelp.
  ///
  /// In en, this message translates to:
  /// **'For urgent requests within 12 hours. Leave empty if you do not take them.'**
  String get emergencyDakshinaHelp;

  /// No description provided for @yourDakshinaTitle.
  ///
  /// In en, this message translates to:
  /// **'Your dakshina for each pooja'**
  String get yourDakshinaTitle;

  /// No description provided for @theirDakshinaTitle.
  ///
  /// In en, this message translates to:
  /// **'Their dakshina for each pooja'**
  String get theirDakshinaTitle;

  /// No description provided for @dakshinaRegisterHelp.
  ///
  /// In en, this message translates to:
  /// **'Fill only the poojas done. Families see exactly this. Shubhakaryam never changes it and takes no commission.'**
  String get dakshinaRegisterHelp;

  /// No description provided for @changeDakshinaLater.
  ///
  /// In en, this message translates to:
  /// **'Change your dakshina, emergency dakshina and muhurtham days from the Work tab.'**
  String get changeDakshinaLater;

  /// No description provided for @rEmergencyChef.
  ///
  /// In en, this message translates to:
  /// **'Commission on chef emergency bookings'**
  String get rEmergencyChef;

  /// No description provided for @rEmergencyChefHelp.
  ///
  /// In en, this message translates to:
  /// **'Plates in every 100, for urgent chef bookings.'**
  String get rEmergencyChefHelp;

  /// No description provided for @unitPlatesPer100.
  ///
  /// In en, this message translates to:
  /// **'plates / 100'**
  String get unitPlatesPer100;

  /// No description provided for @poojariNoCommission.
  ///
  /// In en, this message translates to:
  /// **'Poojaris: no commission. The family pays the poojari\'s own dakshina.'**
  String get poojariNoCommission;

  /// No description provided for @sampleChefEmergency.
  ///
  /// In en, this message translates to:
  /// **'Chef emergency booking of {total} → you {mine}, chef {theirs}.'**
  String sampleChefEmergency(String total, String mine, String theirs);

  /// No description provided for @confirmDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Function done? (for referral rewards)'**
  String get confirmDoneTitle;

  /// No description provided for @confirmDoneHelp.
  ///
  /// In en, this message translates to:
  /// **'A referral reward is earned only after the function is done. Call the family and confirm if they have not marked it.'**
  String get confirmDoneHelp;

  /// No description provided for @overBudgetDakshinaNote.
  ///
  /// In en, this message translates to:
  /// **'Your emergency dakshina {price} is above their budget of {budget}.'**
  String overBudgetDakshinaNote(String price, String budget);

  /// No description provided for @askOpen.
  ///
  /// In en, this message translates to:
  /// **'Waiting for replies'**
  String get askOpen;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get termsTitle;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyTitle;

  /// No description provided for @legalInEnglish.
  ///
  /// In en, this message translates to:
  /// **'This legal text is in English. Call us if you would like it explained in Telugu.'**
  String get legalInEnglish;

  /// No description provided for @termsGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get termsGateTitle;

  /// No description provided for @termsChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Our terms have changed'**
  String get termsChangedTitle;

  /// No description provided for @termsGateBody.
  ///
  /// In en, this message translates to:
  /// **'Please read our terms and privacy policy. They explain how bookings work, who sees your details and how to delete your account.'**
  String get termsGateBody;

  /// No description provided for @termsAgreeLabel.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older, and I agree to the terms and conditions and the privacy policy.'**
  String get termsAgreeLabel;

  /// No description provided for @termsAgreeBtn.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get termsAgreeBtn;

  /// No description provided for @loginAgreePrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our'**
  String get loginAgreePrefix;

  /// No description provided for @andWord.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andWord;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountQ.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountQ;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your profile, bookings, requests, reviews and notifications for good. Upcoming bookings are cancelled and the other side is told. Referral rewards not yet paid are lost.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountProvider.
  ///
  /// In en, this message translates to:
  /// **'Your listing, photo, ID proof and location are removed too, and families with upcoming bookings are told.'**
  String get deleteAccountProvider;

  /// No description provided for @deleteAccountBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountBtn;

  /// No description provided for @deleteAccountTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get deleteAccountTypeTitle;

  /// No description provided for @deleteAccountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE'**
  String get deleteAccountTypeLabel;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @providerTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms for poojaris and chefs, including the commission on chef bookings.'**
  String get providerTermsLabel;

  /// No description provided for @providerTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the terms to list yourself.'**
  String get providerTermsRequired;

  /// No description provided for @nBookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'A family cancelled their booking for {time}.'**
  String nBookingCancelled(String time);

  /// No description provided for @nProviderLeft.
  ///
  /// In en, this message translates to:
  /// **'{provider} has left Shubhakaryam. Your booking for {time} is cancelled. Please book again or call us.'**
  String nProviderLeft(String provider, String time);

  /// No description provided for @msgOnlySuperDelete.
  ///
  /// In en, this message translates to:
  /// **'The only super admin cannot delete their account. Make someone else super admin first.'**
  String get msgOnlySuperDelete;

  /// No description provided for @msgDemoDelete.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: nothing is deleted. In the real app your account and data are removed.'**
  String get msgDemoDelete;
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
      <String>['en', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
