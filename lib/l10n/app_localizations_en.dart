// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Shubhakaryam';

  @override
  String get tagline => 'Book Pujari & Chefs';

  @override
  String get cityKadapa => 'Kadapa';

  @override
  String get typePoojari => 'Poojari';

  @override
  String get typeChef => 'Chef';

  @override
  String get typePoojaris => 'Poojaris';

  @override
  String get typeChefs => 'Chefs';

  @override
  String get all => 'All';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get roleProvider => 'Provider';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleSuperAdmin => 'Super admin';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabEmergency => 'Emergency';

  @override
  String get tabBookings => 'Bookings';

  @override
  String get tabWork => 'Work';

  @override
  String get tabAdmin => 'Admin';

  @override
  String get tabAccount => 'Account';

  @override
  String get loadError =>
      'Could not load. Check your internet connection and pull to refresh.';

  @override
  String get retry => 'Retry';

  @override
  String get sampleData => 'Sample data.';

  @override
  String get genericError =>
      'Something went wrong. Check your connection and try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get call => 'Call';

  @override
  String callNumber(String phone) {
    return 'Call · $phone';
  }

  @override
  String callName(String name, String phone) {
    return '$name · $phone';
  }

  @override
  String couldNotDial(String phone) {
    return 'Could not open the dialer. Call $phone.';
  }

  @override
  String get you => 'You';

  @override
  String familyIn(String area) {
    return 'Family in $area';
  }

  @override
  String get earlier => 'Earlier';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get sendCode => 'Send code';

  @override
  String enterCode(String phone) {
    return 'Enter the 6-digit code sent to +91 $phone.';
  }

  @override
  String get code => 'Code';

  @override
  String get verify => 'Verify';

  @override
  String get changeNumber => 'Change number';

  @override
  String get yourName => 'Your name';

  @override
  String get yourArea => 'Your area in Kadapa';

  @override
  String bidPrivacy(String label) {
    return 'When you bid, others see only \"$label\", never your name.';
  }

  @override
  String get continueBtn => 'Continue';

  @override
  String get invalidPhone => 'Enter a valid 10-digit mobile number.';

  @override
  String get enterName => 'Enter your name.';

  @override
  String get noProviders => 'No providers yet.';

  @override
  String get topBid => 'top bid';

  @override
  String get base => 'base';

  @override
  String get highDemandChip => 'High demand · bidding';

  @override
  String ratingLine(String rating, int count) {
    return '★ $rating · $count bookings';
  }

  @override
  String get newNotRated => 'New · not yet rated';

  @override
  String detailIntro(String spec, int count, String price) {
    return '$spec. $count completed bookings. Base fee $price.';
  }

  @override
  String get notInDemand => 'Not in high demand: book now at the base fee.';

  @override
  String bookAt(String price) {
    return 'Book at $price';
  }

  @override
  String get sending => 'Sending…';

  @override
  String get muhurthamTime => 'Muhurtham time';

  @override
  String get noBidsYet => 'No bids yet · starts at base fee';

  @override
  String topBidBy(String name) {
    return 'Top bid · $name';
  }

  @override
  String familiesBids(int families, int bids) {
    return '$families families\n$bids bids';
  }

  @override
  String get biddingClosed => 'Bidding closed';

  @override
  String get onlyRequestersShort =>
      'Only families who requested this slot can bid';

  @override
  String get youAreTop => 'You are the top bidder';

  @override
  String get outbidRaise => 'You were outbid. Raise to stay in';

  @override
  String minNextBid(String price) {
    return 'Minimum next bid $price';
  }

  @override
  String get orEnterBid => 'Or enter your bid';

  @override
  String get bid => 'Bid';

  @override
  String get enterAmount => 'Enter an amount.';

  @override
  String ifWins(String payout, String base, String extra, String deposit) {
    return 'If this bid wins, the provider gets $payout (base $base + half of $extra extra). You pay $deposit now to hold the slot.';
  }

  @override
  String get bidHistory => 'Bid history';

  @override
  String requestSent(int percent) {
    return 'Request sent. The provider confirms within 2 hours; you pay $percent% to hold the slot.';
  }

  @override
  String get slotNowAuction =>
      'This slot is in high demand, so it is now open for bidding. Open the provider again to place your bid.';

  @override
  String viewPhoto(String name) {
    return 'Photo of $name';
  }

  @override
  String get emergencyTitle => 'Emergency booking';

  @override
  String emergencySubtitle(int hours) {
    return 'Need a poojari or chef within $hours hours? Available providers see your request at once.';
  }

  @override
  String get urgentPoojari => 'Urgent poojari';

  @override
  String get urgentChef => 'Urgent chef';

  @override
  String get noneAvailable => 'None available right now';

  @override
  String readyNow(int count, String price) {
    return '$count ready now · from $price';
  }

  @override
  String emergencyPriceNote(int percent) {
    return 'Emergency price = provider\'s fee + $percent%. You can set a maximum budget.';
  }

  @override
  String get yourRequests => 'Your requests';

  @override
  String get noActiveEmergency => 'No active emergency requests.';

  @override
  String get emOpen => 'Looking for a provider';

  @override
  String get emAccepted => 'Accepted';

  @override
  String get emCancelled => 'Cancelled';

  @override
  String get emExpired => 'Expired';

  @override
  String guestsCount(int count) {
    return '$count guests';
  }

  @override
  String budgetOf(String price) {
    return 'budget $price';
  }

  @override
  String isComing(String name, String price) {
    return '$name is coming · $price';
  }

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get requestCancelled => 'Request cancelled.';

  @override
  String get occasionLabel => 'What is the occasion?';

  @override
  String get occasionHintChef => 'Caterer cancelled for engagement lunch';

  @override
  String get occasionHintPoojari => 'Shanti puja, griha pravesham';

  @override
  String get occasionRequired => 'Tell providers what it is for.';

  @override
  String neededAt(String time) {
    return 'Needed at $time';
  }

  @override
  String get neededAtHelp => 'Needed at';

  @override
  String get areaInKadapa => 'Area in Kadapa';

  @override
  String get guestsLabel => 'Number of guests';

  @override
  String get guestsRequired => 'Enter the number of guests.';

  @override
  String get maxBudgetLabel => 'Maximum budget (optional)';

  @override
  String get budgetInvalid => 'Enter an amount or leave empty.';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String emergencyFormNote(int percent) {
    return 'Price is the provider\'s fee + $percent% emergency charge. Only providers within your budget can accept.';
  }

  @override
  String get sendEmergency => 'Send emergency request';

  @override
  String get emergencySent => 'Request sent to available providers.';

  @override
  String get myBookings => 'My bookings';

  @override
  String get bidding => 'Bidding';

  @override
  String get noBids =>
      'No bids. Providers marked \"High demand\" in Explore are open for bidding.';

  @override
  String winningSlot(String slot) {
    return 'Winning · $slot';
  }

  @override
  String outbidSlot(String slot) {
    return 'Outbid · $slot';
  }

  @override
  String get upcoming => 'Upcoming';

  @override
  String get nothingBooked => 'Nothing booked yet.';

  @override
  String get stPending => 'Waiting for provider';

  @override
  String get stConfirmed => 'Confirmed';

  @override
  String get stDeclined => 'Declined';

  @override
  String get stInAuction => 'In bidding';

  @override
  String get stWon => 'Won';

  @override
  String get stLost => 'Outbid';

  @override
  String get stCancelled => 'Cancelled';

  @override
  String payToHold(String deposit) {
    return 'Pay $deposit now to hold the slot, the rest after the ceremony.';
  }

  @override
  String get cancelBookingQ => 'Cancel this booking?';

  @override
  String get keep => 'Keep';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get bookingCancelled => 'Booking cancelled.';

  @override
  String get myWork => 'My work';

  @override
  String get registerFromAccount => 'Register as a provider from Account.';

  @override
  String get verified => 'Verified';

  @override
  String get underReview => 'Under review';

  @override
  String yourPrice(String price) {
    return 'Your price: $price';
  }

  @override
  String youAsked(String price) {
    return 'You asked for $price. Prices are set by Shubhakaryam.';
  }

  @override
  String biddingShare(String base, int percent) {
    return 'In bidding you get $base + $percent% of every rupee bid above it.';
  }

  @override
  String emergencyPay(String total, String payout) {
    return 'Emergency jobs cost the family $total; you receive $payout.';
  }

  @override
  String get uploadIdNote =>
      'Upload your photo and ID proof so we can verify you.';

  @override
  String get idReceived =>
      'Photo and ID received. Verification usually takes 48 hours.';

  @override
  String get editListing => 'Edit listing';

  @override
  String get availableEmergencies => 'Available for emergencies';

  @override
  String get availableEmergenciesOn =>
      'Families with sudden needs can reach you. Turn off when you are busy.';

  @override
  String get availableAfterVerify => 'Available once you are verified.';

  @override
  String get emergencyRequests => 'Emergency requests';

  @override
  String openCount(int count) {
    return '$count open';
  }

  @override
  String get noOpenEmergency => 'No open emergency requests right now.';

  @override
  String get emergencyJobs => 'Emergency jobs you accepted';

  @override
  String youReceive(String price) {
    return 'you receive $price';
  }

  @override
  String get requestsToAnswer => 'Requests to answer';

  @override
  String newCount(int count) {
    return '$count new';
  }

  @override
  String get noNewRequests => 'No new requests.';

  @override
  String get decline => 'Decline';

  @override
  String get accept => 'Accept';

  @override
  String get declinedMsg => 'Declined.';

  @override
  String get confirmedCanCall => 'Confirmed. The family can now call you.';

  @override
  String get confirmedBookings => 'Confirmed bookings';

  @override
  String get noConfirmed => 'No confirmed bookings yet.';

  @override
  String get wonInBidding => 'Won in bidding';

  @override
  String get booked => 'Booked';

  @override
  String overBudgetNote(String price, String budget) {
    return 'Your emergency price $price is above their budget of $budget.';
  }

  @override
  String yourEmergencyPrice(String price) {
    return 'Your emergency price: $price';
  }

  @override
  String get acceptJob => 'Accept this job';

  @override
  String get acceptedCall =>
      'Accepted. Call the family to confirm the details.';

  @override
  String get adminTitle => 'Admin';

  @override
  String get superAdminTitle => 'Super admin';

  @override
  String get providersTab => 'Providers';

  @override
  String providersNew(int count) {
    return 'Providers ($count new)';
  }

  @override
  String get ratesTab => 'Rates & rules';

  @override
  String get usersTab => 'Users';

  @override
  String get earningsTab => 'Earnings';

  @override
  String get waitingReview => 'Waiting for review';

  @override
  String get allProviders => 'All providers';

  @override
  String get nobodyWaiting => 'Nobody is waiting for review.';

  @override
  String daysLine(String days) {
    return 'Days: $days';
  }

  @override
  String get notGiven => 'not given';

  @override
  String priceLine(String price) {
    return 'Price $price';
  }

  @override
  String askedLine(String price) {
    return 'asked $price';
  }

  @override
  String get viewId => 'View ID proof';

  @override
  String get noId => 'No ID proof';

  @override
  String get noPhoto => 'No photo';

  @override
  String get setPrice => 'Set price';

  @override
  String get approve => 'Approve';

  @override
  String get suspend => 'Suspend';

  @override
  String nowLive(String name) {
    return '$name is now live.';
  }

  @override
  String nowHidden(String name) {
    return '$name is hidden.';
  }

  @override
  String get checkPriceFirst =>
      'Check the price with the super admin before approving.';

  @override
  String get checkPhotoId => 'Check that the photo matches the ID proof.';

  @override
  String priceFor(String name) {
    return 'Price for $name';
  }

  @override
  String theyAsked(String price) {
    return 'They asked for $price.';
  }

  @override
  String get pricePer50 => 'Price per 50 guests';

  @override
  String get priceLabel => 'Price';

  @override
  String priceSet(String price) {
    return 'Price set to $price.';
  }

  @override
  String get onlySuperRates => 'Only the super admin can change these.';

  @override
  String get rShare => 'Your share of the extra over base fee';

  @override
  String get rShareHelp => 'Bids and emergency surcharge. 50 = half.';

  @override
  String get rStandard => 'Commission on normal bookings';

  @override
  String get rStandardHelp => '0 = normal bookings are free.';

  @override
  String get rSurcharge => 'Emergency surcharge';

  @override
  String get rSurchargeHelp =>
      'Added to the provider\'s fee for urgent bookings.';

  @override
  String get rWindow => 'Emergency window';

  @override
  String get rWindowHelp => 'How soon a booking counts as an emergency.';

  @override
  String get rThreshold => 'Requests that open bidding';

  @override
  String get rThresholdHelp => 'For the same provider, date and time.';

  @override
  String get rMinRaise => 'Minimum bid raise';

  @override
  String get rMaxMultiple => 'Reject bids above';

  @override
  String get rMaxMultipleHelp => 'Catches typos such as an extra zero.';

  @override
  String get rDeposit => 'Deposit to hold a slot';

  @override
  String get unitHours => 'hours';

  @override
  String get unitRequests => 'requests';

  @override
  String get unitTimesCurrent => '× current';

  @override
  String get undoChanges => 'Undo changes';

  @override
  String get saveRates => 'Save rates';

  @override
  String get ratesSaved => 'Rates saved. They apply from now on.';

  @override
  String get whatTheseMean => 'What these mean today';

  @override
  String sampleBidding(String base, String total, String mine, String theirs) {
    return 'Bidding: base $base, won at $total → you $mine, provider $theirs.';
  }

  @override
  String sampleEmergency(
    String base,
    String total,
    String mine,
    String theirs,
  ) {
    return 'Emergency: base $base → family pays $total, you $mine, provider $theirs.';
  }

  @override
  String sampleNormal(String price, String mine) {
    return 'Normal booking of $price → you $mine.';
  }

  @override
  String get searchUsers => 'Search name or phone';

  @override
  String get onlySuperRoles => 'Only the super admin can change roles.';

  @override
  String get noNameYet => '(no name yet)';

  @override
  String nowRole(String name, String role) {
    return '$name is now $role.';
  }

  @override
  String get totalCommission => 'Total commission';

  @override
  String get fromBidding => 'From bidding';

  @override
  String get fromEmergencies => 'From emergencies';

  @override
  String get fromNormal => 'From normal bookings';

  @override
  String get bookingsHeading => 'Bookings';

  @override
  String get noEarnings => 'No earnings yet.';

  @override
  String get srcBidding => 'Bidding';

  @override
  String get srcEmergency => 'Emergency';

  @override
  String get srcNormal => 'Normal';

  @override
  String earningLine(String source, String base, String paid, String provider) {
    return '$source · base $base · paid $paid · provider $provider';
  }

  @override
  String get couldNotOpenFile => 'Could not open the file.';

  @override
  String demoFile(String path) {
    return 'Demo mode: $path';
  }

  @override
  String get account => 'Account';

  @override
  String get signedIn => 'Signed in';

  @override
  String get workWithUs => 'Work with us';

  @override
  String get registerAsProvider => 'Register as a poojari or chef';

  @override
  String get editMyListing => 'Edit my listing';

  @override
  String get registerPitch =>
      'Get bookings in Kadapa. Prices are set with Shubhakaryam.';

  @override
  String liveAs(String type) {
    return 'Live · $type';
  }

  @override
  String get help => 'Help';

  @override
  String get support => 'Support';

  @override
  String supportText(String phone) {
    return 'For cancellations after a provider has accepted, disputes or payments, call $phone.';
  }

  @override
  String get language => 'Language';

  @override
  String get languageFixed => 'Chosen when you first opened the app.';

  @override
  String get demoViewAs => 'Demo: view the app as';

  @override
  String get demoNote => 'Sample data only. Switch to try each kind of user.';

  @override
  String get signOut => 'Sign out';

  @override
  String get joinProvider => 'Join as a provider';

  @override
  String get myListing => 'My listing';

  @override
  String get fullName => 'Full name';

  @override
  String get cityArea => 'City and service area';

  @override
  String get specialities => 'Specialities';

  @override
  String get specHintPoojari => 'Griha pravesham, Rudrabhishekam';

  @override
  String get specHintChef => 'Rayalaseema meals, tiffins';

  @override
  String get languagesLabel => 'Languages';

  @override
  String get languagesHint => 'Telugu, Sanskrit';

  @override
  String get expectedFee => 'Your expected fee';

  @override
  String get expectedFeePer50 => 'Your expected fee per 50 guests';

  @override
  String get feeRequired => 'Enter your expected fee.';

  @override
  String currentPriceNote(String price) {
    return 'Your current price is $price, set by Shubhakaryam. Changing the expected fee asks for a review.';
  }

  @override
  String newPriceNote(int percent) {
    return 'Shubhakaryam confirms the final price with you. In high demand your slot is auctioned and you also get $percent% of anything bid above it.';
  }

  @override
  String get availableOn => 'Available on';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String get yourPhoto => 'Your photo';

  @override
  String get photoNote =>
      'A clear photo of your face. Families who know you will recognise you. Changing it later needs a new review.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get photoUploaded => 'Photo uploaded.';

  @override
  String get photoRequired => 'Add your photo.';

  @override
  String get uploadId => 'Upload ID proof (Aadhaar or PAN)';

  @override
  String idUploadedFile(String file) {
    return 'ID proof: $file · replace';
  }

  @override
  String get idUploadedShort => 'Uploaded';

  @override
  String get idNote =>
      'JPG, PNG or PDF, up to 5 MB. Only Shubhakaryam staff can see it.';

  @override
  String get idRequired => 'Upload your ID proof.';

  @override
  String get idUploadedMsg => 'ID proof uploaded.';

  @override
  String get fileTooBig => 'Choose a file under 5 MB.';

  @override
  String get saving => 'Saving…';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get submitVerify => 'Submit for verification';

  @override
  String get savedUpdated => 'Saved. Your listing is updated.';

  @override
  String get savedReview =>
      'Saved. Your new photo or ID will be checked before your listing shows again.';

  @override
  String submittedNote(String name) {
    return '$name is submitted for verification. We check your photo and ID and set your price with you, usually within 48 hours. Your listing goes live after that.';
  }

  @override
  String get msgSignIn => 'Sign in first.';

  @override
  String get msgBiddingClosed => 'Bidding for this slot has closed.';

  @override
  String get msgOnlyRequesters =>
      'Only families who requested this slot can bid.';

  @override
  String get msgAlreadyTop => 'You are already the top bidder.';

  @override
  String msgBidAtLeast(String price) {
    return 'Bid at least $price.';
  }

  @override
  String msgTypo(String times) {
    return 'That is over $times× the current bid. Check the amount.';
  }

  @override
  String get msgProviderUnavailable => 'This provider is not available.';

  @override
  String get msgPickFuture => 'Pick a time in the future.';

  @override
  String msgEmergencyWindow(String hours) {
    return 'Emergency requests are for the next $hours hours. For later dates, book normally.';
  }

  @override
  String get msgTooMany => 'You already have 3 open emergency requests.';

  @override
  String get msgOnlyVerified => 'Only verified providers can accept.';

  @override
  String get msgTurnOn => 'Turn on emergency availability first.';

  @override
  String get msgTaken => 'This request has already been taken or has expired.';

  @override
  String msgOverBudget(String price, String budget) {
    return 'Your emergency price $price is above this family\'s budget of $budget.';
  }

  @override
  String get msgOnlyOpenCancel =>
      'Only open requests can be cancelled here. Call support for accepted ones.';

  @override
  String get msgAnswered => 'Request not found or already answered.';

  @override
  String get msgCannotCancel => 'This booking cannot be cancelled here.';

  @override
  String get msgOnlySuper => 'Only the super admin can do this.';

  @override
  String get msgAdminsOnly => 'Admins only.';

  @override
  String get msgOwnRole => 'You cannot change your own role.';

  @override
  String msgBadRates(String detail) {
    return 'Check the values: $detail';
  }

  @override
  String referEarnTitle(String amount) {
    return 'Earn $amount: register a poojari or chef';
  }

  @override
  String get referTitleNoReward => 'Register a poojari or chef you know';

  @override
  String referPitch(String amount) {
    return 'Know a poojari or chef? Register them with their photo, ID and location. You get $amount after their first booking.';
  }

  @override
  String get referPitchNoReward =>
      'Register them with their photo, ID and location.';

  @override
  String get referScreenTitle => 'Register a poojari or chef';

  @override
  String referBanner(String amount) {
    return 'You get $amount after their first booking. We call them before listing them.';
  }

  @override
  String get referBannerNoReward => 'We call them before listing them.';

  @override
  String get theirName => 'Their full name';

  @override
  String get theirPhone => 'Their mobile number';

  @override
  String get theirPhoneHelp =>
      'They sign in with this number to manage their bookings.';

  @override
  String get theirPhoto => 'Their photo';

  @override
  String get theirPhotoNote => 'A clear photo of their face, taken now.';

  @override
  String get consentLabel =>
      'They agreed to be listed and to share their photo, ID and location.';

  @override
  String get consentRequired => 'Ask them first, then tick the box.';

  @override
  String get submitReferral => 'Submit';

  @override
  String referDone(String name, String amount) {
    return 'Thank you! We will call $name to confirm. You get $amount after their first booking.';
  }

  @override
  String referDoneNoReward(String name) {
    return 'Thank you! We will call $name to confirm.';
  }

  @override
  String get registerAnother => 'Register another';

  @override
  String get myReferrals => 'People you registered';

  @override
  String refSummary(String earned, String paid) {
    return 'Earned $earned · Paid $paid';
  }

  @override
  String get refWaitingApproval => 'Waiting for approval';

  @override
  String get refWaitingBooking => 'Approved · reward after first booking';

  @override
  String refEarned(String amount) {
    return 'Earned $amount · to be paid';
  }

  @override
  String refPaid(String amount) {
    return 'Paid $amount';
  }

  @override
  String get refCancelled => 'No reward';

  @override
  String get refApproved => 'Approved';

  @override
  String get upiTitle => 'UPI ID for rewards';

  @override
  String get upiNotSet => 'Add your UPI ID so we can send your rewards.';

  @override
  String get upiSaved => 'UPI ID saved.';

  @override
  String get upiInvalid => 'Enter a UPI ID like name@okaxis.';

  @override
  String get locationTitle => 'Location';

  @override
  String get locationNoteSelf =>
      'Taken from your phone\'s GPS at your home. Only Shubhakaryam staff can see it.';

  @override
  String get locationNoteRefer =>
      'Stand at their home and take the location. Only Shubhakaryam staff can see it.';

  @override
  String get takeLocation => 'Take location here';

  @override
  String get retakeLocation => 'Take again';

  @override
  String get gettingLocation => 'Getting location…';

  @override
  String locationSaved(int metres) {
    return 'Location taken · ±$metres m';
  }

  @override
  String locationRough(int metres) {
    return 'The location is rough (±$metres m). Try again outdoors.';
  }

  @override
  String get locationRequired => 'Take the location.';

  @override
  String get locServiceOff => 'Turn on location (GPS) and try again.';

  @override
  String get locDenied => 'Allow location to continue.';

  @override
  String get locDeniedForever =>
      'Location is blocked for this app. Allow it in your phone settings.';

  @override
  String get locFailed =>
      'Could not get the location. Go outside or near a window and try again.';

  @override
  String get locMocked =>
      'Your phone is using a fake location app. Turn it off and try again.';

  @override
  String get openMap => 'Open map';

  @override
  String get addLocationNote => 'Add your location. It is needed for approval.';

  @override
  String get noAppChip => 'No app yet';

  @override
  String addedByLine(String name, String amount) {
    return 'Registered by $name · reward $amount';
  }

  @override
  String addedByNoReward(String name) {
    return 'Registered by $name';
  }

  @override
  String get callProvider => 'Call';

  @override
  String distanceLine(String km, int metres) {
    return '$km km from Kadapa centre · ±$metres m';
  }

  @override
  String get flagNoLocation => 'No location yet';

  @override
  String get flagMocked => 'Phone reported a fake GPS app';

  @override
  String flagFar(String km) {
    return 'Far from Kadapa ($km km)';
  }

  @override
  String flagNear(String name, int metres) {
    return '$name is registered $metres m away';
  }

  @override
  String get flagNoCall => 'Not called yet';

  @override
  String callFirstTitle(String name) {
    return 'Call $name first';
  }

  @override
  String get callFirstBody =>
      'Someone else registered this person. Call them and check that they agreed to be listed and that the details are right.';

  @override
  String get calledAgreed => 'I called, they agreed';

  @override
  String get answerForNoApp => 'Answer for providers without the app';

  @override
  String get answerForNoAppNote =>
      'Call the provider, then accept or decline for them.';

  @override
  String get referralsTab => 'Referrals';

  @override
  String get toPay => 'To pay';

  @override
  String get paidTotal => 'Paid';

  @override
  String get waitingCount => 'Waiting for first booking';

  @override
  String get rwPending => 'Waiting';

  @override
  String get rwEarned => 'To pay';

  @override
  String get rwPaid => 'Paid';

  @override
  String get rwCancelled => 'Cancelled';

  @override
  String rewardFor(String name) {
    return 'Registered by $name';
  }

  @override
  String get noUpi => 'no UPI ID yet';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get paidNoteLabel => 'UPI reference (optional)';

  @override
  String get cancelReward => 'Cancel reward';

  @override
  String get cancelReasonLabel => 'Reason';

  @override
  String get markedPaid => 'Marked paid.';

  @override
  String get rewardCancelled => 'Reward cancelled.';

  @override
  String get noReferrals => 'No referrals yet.';

  @override
  String get rRewardPoojari => 'Reward for registering a poojari';

  @override
  String get rRewardChef => 'Reward for registering a chef';

  @override
  String get rRewardHelp => 'Paid after their first booking. 0 = off.';

  @override
  String get msgOwnNumber =>
      'This is your own number. To list yourself, use \"Register as a poojari or chef\".';

  @override
  String get msgNumberTaken => 'This number is already registered.';

  @override
  String get msgTenPerDay => 'You can register up to 10 people a day.';

  @override
  String get msgLocationIndia =>
      'Location must be in India. Turn on location and try again.';

  @override
  String get msgNeedPhoto => 'Approval needs a photo.';

  @override
  String get msgNeedId => 'Approval needs an ID proof.';

  @override
  String get msgNeedLocation => 'Approval needs the location.';

  @override
  String get msgCallFirst => 'Call the provider to confirm before approving.';

  @override
  String get msgOnlyEarnedPaid => 'Only earned rewards can be marked paid.';

  @override
  String get msgCannotCancelReward => 'This reward cannot be cancelled.';

  @override
  String get msgNeedsApp =>
      'Emergency availability needs the provider to use the app.';

  @override
  String get msgEnterName => 'Enter the name.';

  @override
  String get msgEnterFee => 'Enter the expected fee.';

  @override
  String get msgAddPhoto => 'Add a photo.';

  @override
  String get msgUploadId => 'Upload the ID proof.';
}
