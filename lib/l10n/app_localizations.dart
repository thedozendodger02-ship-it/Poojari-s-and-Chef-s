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

  /// No description provided for @bidPrivacy.
  ///
  /// In en, this message translates to:
  /// **'When you bid, others see only \"{label}\", never your name.'**
  String bidPrivacy(String label);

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

  /// No description provided for @topBid.
  ///
  /// In en, this message translates to:
  /// **'top bid'**
  String get topBid;

  /// No description provided for @base.
  ///
  /// In en, this message translates to:
  /// **'base'**
  String get base;

  /// No description provided for @highDemandChip.
  ///
  /// In en, this message translates to:
  /// **'High demand · bidding'**
  String get highDemandChip;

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

  /// No description provided for @detailIntro.
  ///
  /// In en, this message translates to:
  /// **'{spec}. {count} completed bookings. Base fee {price}.'**
  String detailIntro(String spec, int count, String price);

  /// No description provided for @notInDemand.
  ///
  /// In en, this message translates to:
  /// **'Not in high demand: book now at the base fee.'**
  String get notInDemand;

  /// No description provided for @bookAt.
  ///
  /// In en, this message translates to:
  /// **'Book at {price}'**
  String bookAt(String price);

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

  /// No description provided for @noBidsYet.
  ///
  /// In en, this message translates to:
  /// **'No bids yet · starts at base fee'**
  String get noBidsYet;

  /// No description provided for @topBidBy.
  ///
  /// In en, this message translates to:
  /// **'Top bid · {name}'**
  String topBidBy(String name);

  /// No description provided for @familiesBids.
  ///
  /// In en, this message translates to:
  /// **'{families} families\n{bids} bids'**
  String familiesBids(int families, int bids);

  /// No description provided for @biddingClosed.
  ///
  /// In en, this message translates to:
  /// **'Bidding closed'**
  String get biddingClosed;

  /// No description provided for @onlyRequestersShort.
  ///
  /// In en, this message translates to:
  /// **'Only families who requested this slot can bid'**
  String get onlyRequestersShort;

  /// No description provided for @youAreTop.
  ///
  /// In en, this message translates to:
  /// **'You are the top bidder'**
  String get youAreTop;

  /// No description provided for @outbidRaise.
  ///
  /// In en, this message translates to:
  /// **'You were outbid. Raise to stay in'**
  String get outbidRaise;

  /// No description provided for @minNextBid.
  ///
  /// In en, this message translates to:
  /// **'Minimum next bid {price}'**
  String minNextBid(String price);

  /// No description provided for @orEnterBid.
  ///
  /// In en, this message translates to:
  /// **'Or enter your bid'**
  String get orEnterBid;

  /// No description provided for @bid.
  ///
  /// In en, this message translates to:
  /// **'Bid'**
  String get bid;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get enterAmount;

  /// No description provided for @ifWins.
  ///
  /// In en, this message translates to:
  /// **'If this bid wins, the provider gets {payout} (base {base} + half of {extra} extra). You pay {deposit} now to hold the slot.'**
  String ifWins(String payout, String base, String extra, String deposit);

  /// No description provided for @bidHistory.
  ///
  /// In en, this message translates to:
  /// **'Bid history'**
  String get bidHistory;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The provider confirms within 2 hours; you pay {percent}% to hold the slot.'**
  String requestSent(int percent);

  /// No description provided for @slotNowAuction.
  ///
  /// In en, this message translates to:
  /// **'This slot is in high demand, so it is now open for bidding. Open the provider again to place your bid.'**
  String get slotNowAuction;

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
  /// **'Emergency price = provider\'s fee + {percent}%. You can set a maximum budget.'**
  String emergencyPriceNote(int percent);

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
  /// **'{count} guests'**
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
  /// **'Number of guests'**
  String get guestsLabel;

  /// No description provided for @guestsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of guests.'**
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
  /// **'Price is the provider\'s fee + {percent}% emergency charge. Only providers within your budget can accept.'**
  String emergencyFormNote(int percent);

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

  /// No description provided for @bidding.
  ///
  /// In en, this message translates to:
  /// **'Bidding'**
  String get bidding;

  /// No description provided for @noBids.
  ///
  /// In en, this message translates to:
  /// **'No bids. Providers marked \"High demand\" in Explore are open for bidding.'**
  String get noBids;

  /// No description provided for @winningSlot.
  ///
  /// In en, this message translates to:
  /// **'Winning · {slot}'**
  String winningSlot(String slot);

  /// No description provided for @outbidSlot.
  ///
  /// In en, this message translates to:
  /// **'Outbid · {slot}'**
  String outbidSlot(String slot);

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
  /// **'In bidding'**
  String get stInAuction;

  /// No description provided for @stWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get stWon;

  /// No description provided for @stLost.
  ///
  /// In en, this message translates to:
  /// **'Outbid'**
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
  /// **'Your price: {price}'**
  String yourPrice(String price);

  /// No description provided for @youAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked for {price}. Prices are set by Shubhakaryam.'**
  String youAsked(String price);

  /// No description provided for @biddingShare.
  ///
  /// In en, this message translates to:
  /// **'In bidding you get {base} + {percent}% of every rupee bid above it.'**
  String biddingShare(String base, int percent);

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
  /// **'Confirmed. The family can now call you.'**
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
  /// **'Won in bidding'**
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
  /// **'Accepted. Call the family to confirm the details.'**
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
  /// **'Price {price}'**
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
  /// **'Set price'**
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
  /// **'Check the price with the super admin before approving.'**
  String get checkPriceFirst;

  /// No description provided for @checkPhotoId.
  ///
  /// In en, this message translates to:
  /// **'Check that the photo matches the ID proof.'**
  String get checkPhotoId;

  /// No description provided for @priceFor.
  ///
  /// In en, this message translates to:
  /// **'Price for {name}'**
  String priceFor(String name);

  /// No description provided for @theyAsked.
  ///
  /// In en, this message translates to:
  /// **'They asked for {price}.'**
  String theyAsked(String price);

  /// No description provided for @pricePer50.
  ///
  /// In en, this message translates to:
  /// **'Price per 50 guests'**
  String get pricePer50;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @priceSet.
  ///
  /// In en, this message translates to:
  /// **'Price set to {price}.'**
  String priceSet(String price);

  /// No description provided for @onlySuperRates.
  ///
  /// In en, this message translates to:
  /// **'Only the super admin can change these.'**
  String get onlySuperRates;

  /// No description provided for @rShare.
  ///
  /// In en, this message translates to:
  /// **'Your share of the extra over base fee'**
  String get rShare;

  /// No description provided for @rShareHelp.
  ///
  /// In en, this message translates to:
  /// **'Bids and emergency surcharge. 50 = half.'**
  String get rShareHelp;

  /// No description provided for @rStandard.
  ///
  /// In en, this message translates to:
  /// **'Commission on normal bookings'**
  String get rStandard;

  /// No description provided for @rStandardHelp.
  ///
  /// In en, this message translates to:
  /// **'0 = normal bookings are free.'**
  String get rStandardHelp;

  /// No description provided for @rSurcharge.
  ///
  /// In en, this message translates to:
  /// **'Emergency surcharge'**
  String get rSurcharge;

  /// No description provided for @rSurchargeHelp.
  ///
  /// In en, this message translates to:
  /// **'Added to the provider\'s fee for urgent bookings.'**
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

  /// No description provided for @rThreshold.
  ///
  /// In en, this message translates to:
  /// **'Requests that open bidding'**
  String get rThreshold;

  /// No description provided for @rThresholdHelp.
  ///
  /// In en, this message translates to:
  /// **'For the same provider, date and time.'**
  String get rThresholdHelp;

  /// No description provided for @rMinRaise.
  ///
  /// In en, this message translates to:
  /// **'Minimum bid raise'**
  String get rMinRaise;

  /// No description provided for @rMaxMultiple.
  ///
  /// In en, this message translates to:
  /// **'Reject bids above'**
  String get rMaxMultiple;

  /// No description provided for @rMaxMultipleHelp.
  ///
  /// In en, this message translates to:
  /// **'Catches typos such as an extra zero.'**
  String get rMaxMultipleHelp;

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

  /// No description provided for @unitRequests.
  ///
  /// In en, this message translates to:
  /// **'requests'**
  String get unitRequests;

  /// No description provided for @unitTimesCurrent.
  ///
  /// In en, this message translates to:
  /// **'× current'**
  String get unitTimesCurrent;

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

  /// No description provided for @sampleBidding.
  ///
  /// In en, this message translates to:
  /// **'Bidding: base {base}, won at {total} → you {mine}, provider {theirs}.'**
  String sampleBidding(String base, String total, String mine, String theirs);

  /// No description provided for @sampleEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency: base {base} → family pays {total}, you {mine}, provider {theirs}.'**
  String sampleEmergency(String base, String total, String mine, String theirs);

  /// No description provided for @sampleNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal booking of {price} → you {mine}.'**
  String sampleNormal(String price, String mine);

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
  /// **'From bidding'**
  String get fromBidding;

  /// No description provided for @fromEmergencies.
  ///
  /// In en, this message translates to:
  /// **'From emergencies'**
  String get fromEmergencies;

  /// No description provided for @fromNormal.
  ///
  /// In en, this message translates to:
  /// **'From normal bookings'**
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
  /// **'Bidding'**
  String get srcBidding;

  /// No description provided for @srcEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get srcEmergency;

  /// No description provided for @srcNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get srcNormal;

  /// No description provided for @earningLine.
  ///
  /// In en, this message translates to:
  /// **'{source} · base {base} · paid {paid} · provider {provider}'**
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
  /// **'Get bookings in Kadapa. Prices are set with Shubhakaryam.'**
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
  /// **'Rayalaseema meals, tiffins'**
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
  /// **'Your expected fee'**
  String get expectedFee;

  /// No description provided for @expectedFeePer50.
  ///
  /// In en, this message translates to:
  /// **'Your expected fee per 50 guests'**
  String get expectedFeePer50;

  /// No description provided for @feeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your expected fee.'**
  String get feeRequired;

  /// No description provided for @currentPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Your current price is {price}, set by Shubhakaryam. Changing the expected fee asks for a review.'**
  String currentPriceNote(String price);

  /// No description provided for @newPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Shubhakaryam confirms the final price with you. In high demand your slot is auctioned and you also get {percent}% of anything bid above it.'**
  String newPriceNote(int percent);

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

  /// No description provided for @msgBiddingClosed.
  ///
  /// In en, this message translates to:
  /// **'Bidding for this slot has closed.'**
  String get msgBiddingClosed;

  /// No description provided for @msgOnlyRequesters.
  ///
  /// In en, this message translates to:
  /// **'Only families who requested this slot can bid.'**
  String get msgOnlyRequesters;

  /// No description provided for @msgAlreadyTop.
  ///
  /// In en, this message translates to:
  /// **'You are already the top bidder.'**
  String get msgAlreadyTop;

  /// No description provided for @msgBidAtLeast.
  ///
  /// In en, this message translates to:
  /// **'Bid at least {price}.'**
  String msgBidAtLeast(String price);

  /// No description provided for @msgTypo.
  ///
  /// In en, this message translates to:
  /// **'That is over {times}× the current bid. Check the amount.'**
  String msgTypo(String times);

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
  /// **'Your emergency price {price} is above this family\'s budget of {budget}.'**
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
  /// **'Know a poojari or chef? Register them with their photo, ID and location. You get {amount} after their first booking.'**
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
  /// **'You get {amount} after their first booking. We call them before listing them.'**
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
  /// **'Thank you! We will call {name} to confirm. You get {amount} after their first booking.'**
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
  /// **'Waiting for first booking'**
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
  /// **'Paid after their first booking. 0 = off.'**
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
