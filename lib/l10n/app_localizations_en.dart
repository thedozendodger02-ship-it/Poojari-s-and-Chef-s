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
  String get continueBtn => 'Continue';

  @override
  String get invalidPhone => 'Enter a valid 10-digit mobile number.';

  @override
  String get enterName => 'Enter your name.';

  @override
  String get noProviders => 'No providers yet.';

  @override
  String ratingLine(String rating, int count) {
    return '★ $rating · $count bookings';
  }

  @override
  String get newNotRated => 'New · not yet rated';

  @override
  String get sending => 'Sending…';

  @override
  String get muhurthamTime => 'Muhurtham time';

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
  String get emergencyPriceNote =>
      'Poojari: his own emergency dakshina. Chef: their emergency rate per plate. You can set a maximum budget.';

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
    return '$count plates';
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
  String get guestsLabel => 'Number of plates';

  @override
  String get guestsRequired => 'Enter the number of plates.';

  @override
  String get maxBudgetLabel => 'Maximum budget (optional)';

  @override
  String get budgetInvalid => 'Enter an amount or leave empty.';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String get emergencyFormNote =>
      'Poojari: his own emergency dakshina. Chef: their emergency rate × plates. Only those within your budget can accept.';

  @override
  String get sendEmergency => 'Send emergency request';

  @override
  String get emergencySent => 'Request sent to available providers.';

  @override
  String get myBookings => 'My bookings';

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
  String get stInAuction => 'Old bidding (closed)';

  @override
  String get stWon => 'Booked';

  @override
  String get stLost => 'Not booked';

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
    return 'Usual price per plate: $price';
  }

  @override
  String youAsked(String price) {
    return 'You asked for $price.';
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
  String get confirmedCanCall => 'Confirmed. You can now call the family.';

  @override
  String get confirmedBookings => 'Confirmed bookings';

  @override
  String get noConfirmed => 'No confirmed bookings yet.';

  @override
  String get wonInBidding => 'Booked (old bidding)';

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
  String get acceptedCall => 'Accepted. The family has been told.';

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
    return 'Basic amount $price';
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
  String get setPrice => 'Set basic amount';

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
      'Check the basic amount with the super admin before approving.';

  @override
  String get checkPhotoId => 'Check that the photo matches the ID proof.';

  @override
  String priceFor(String name) {
    return 'Basic amount for $name';
  }

  @override
  String theyAsked(String price) {
    return 'They asked for $price.';
  }

  @override
  String get priceLabel => 'Amount';

  @override
  String priceSet(String price) {
    return 'Set to $price.';
  }

  @override
  String get onlySuperRates => 'Only the super admin can change these.';

  @override
  String get rStandard => 'Commission on chef bookings';

  @override
  String get rStandardHelp =>
      'Plates in every 100. 5 = the price of 5 plates for every 100 plates.';

  @override
  String get rSurcharge => 'Emergency extra on basic dakshina';

  @override
  String get rSurchargeHelp =>
      'Poojaris only. Chefs set their own emergency rate per plate.';

  @override
  String get rWindow => 'Emergency window';

  @override
  String get rWindowHelp => 'How soon a booking counts as an emergency.';

  @override
  String get rDeposit => 'Deposit to hold a slot';

  @override
  String get unitHours => 'hours';

  @override
  String get undoChanges => 'Undo changes';

  @override
  String get saveRates => 'Save rates';

  @override
  String get ratesSaved => 'Rates saved. They apply from now on.';

  @override
  String get whatTheseMean => 'What these mean today';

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
  String get fromBidding => 'Old bidding (archived)';

  @override
  String get fromEmergencies => 'From emergencies';

  @override
  String get fromNormal => 'From poojari bookings';

  @override
  String get bookingsHeading => 'Bookings';

  @override
  String get noEarnings => 'No earnings yet.';

  @override
  String get srcBidding => 'Old bidding';

  @override
  String get srcEmergency => 'Emergency';

  @override
  String get srcNormal => 'Poojari';

  @override
  String earningLine(String source, String base, String paid, String provider) {
    return '$source · amount $base · paid $paid · provider $provider';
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
      'Get bookings in Kadapa. Poojaris set their dakshina; chefs quote for each function.';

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
  String get specHintChef => 'Rayalaseema meals, wedding feasts';

  @override
  String get languagesLabel => 'Languages';

  @override
  String get languagesHint => 'Telugu, Sanskrit';

  @override
  String get expectedFee => 'Basic dakshina (for urgent requests)';

  @override
  String get feeRequired => 'Enter the amount.';

  @override
  String currentPriceNote(String price) {
    return 'Now $price, checked by Shubhakaryam. Changing it asks for a review.';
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
    return 'Your emergency amount $price is above this family\'s budget of $budget.';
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
    return 'Know a poojari or chef? Register them with their photo, ID and location. You get $amount after their first function is done.';
  }

  @override
  String get referPitchNoReward =>
      'Register them with their photo, ID and location.';

  @override
  String get referScreenTitle => 'Register a poojari or chef';

  @override
  String referBanner(String amount) {
    return 'You get $amount after their first function is done. We call them before listing them.';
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
    return 'Thank you! We will call $name to confirm. You get $amount after their first function is done.';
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
  String get waitingCount => 'Waiting for function done';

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
  String get rRewardHelp => 'Paid after their first function is done. 0 = off.';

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

  @override
  String get bookChefTitle => 'Book a Chef';

  @override
  String get bookChefSub =>
      'Choose your menu, get sealed quotes, pick one chef.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get dakshinaFromLabel => 'dakshina from';

  @override
  String get getQuotes => 'Get quotes';

  @override
  String upToPlates(int count) {
    return 'Up to $count plates';
  }

  @override
  String get seniorPoojari => 'Senior Poojari';

  @override
  String yearsExperience(int count) {
    return '$count years experience';
  }

  @override
  String ratingReviews(String rating, int reviews, int done) {
    return '★ $rating ($reviews reviews) · $done functions done';
  }

  @override
  String functionsDone(int count) {
    return '$count functions done';
  }

  @override
  String get foodSatvik => 'Pure Satvik';

  @override
  String get foodVeg => 'Veg';

  @override
  String get foodNonveg => 'Non-Veg';

  @override
  String get foodSatvikHelp =>
      'No onion, no garlic. Only Satvik items, only Pure Satvik chefs.';

  @override
  String get foodVegHelp => 'Vegetarian items, Satvik included.';

  @override
  String get foodNonvegHelp => 'Veg and non-veg items.';

  @override
  String get poojasAndDakshina => 'Poojas and dakshina';

  @override
  String muhurthamDakshinaLine(String price) {
    return 'Muhurtham day: $price';
  }

  @override
  String get noPoojasYet => 'Dakshina not set yet.';

  @override
  String get choosePooja => 'Choose the pooja';

  @override
  String get chooseDateTime => 'Choose date and time';

  @override
  String dakshinaForDay(String pooja) {
    return 'Dakshina for $pooja';
  }

  @override
  String get muhurthamDayNote => 'Muhurtham day dakshina applies on this date.';

  @override
  String get bookPoojari => 'Book Poojari';

  @override
  String get booking => 'Booking…';

  @override
  String poojariBooked(String name) {
    return 'Booked. This time is held for you; $name will confirm and you will be notified.';
  }

  @override
  String get timeTakenWarn =>
      'This poojari is already booked near this time. Please choose another time.';

  @override
  String get unavailableHint =>
      'Greyed-out dates: the poojari is not available.';

  @override
  String get firstComeNote =>
      'First come, first booked. The dakshina is the same for every family.';

  @override
  String get needCookTitle => 'Need a cook for this function?';

  @override
  String get needCookSub =>
      'We fill in the date, time and place. Pure Satvik food to start with.';

  @override
  String get needCookBtn => 'Find a cook';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get noReviews => 'No reviews yet.';

  @override
  String get cooksLabel => 'Cooks';

  @override
  String get menuTitle => 'Menu';

  @override
  String menuCount(int count) {
    return '$count items';
  }

  @override
  String get workPhotosTitle => 'Photos of work';

  @override
  String get askQuotes => 'Ask for quotes';

  @override
  String emergencyRateLine(String price) {
    return 'Emergency rate: $price per plate';
  }

  @override
  String get stepFood => 'Food type';

  @override
  String get stepMenu => 'Menu';

  @override
  String get stepDetails => 'Details';

  @override
  String get stepChefs => 'Chefs';

  @override
  String stepOf(int step, String name) {
    return 'Step $step of 4 · $name';
  }

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get searchItems => 'Search items';

  @override
  String selectedItems(int count) {
    return 'Selected items ($count)';
  }

  @override
  String get noneSelected => 'Nothing selected yet. Tick the items you want.';

  @override
  String get addCustomItem => 'Item not in the list? Add it';

  @override
  String get customItemHint => 'Item name';

  @override
  String get add => 'Add';

  @override
  String get customTag => 'your item';

  @override
  String get customItemsNote =>
      'Your own items go to the chefs too, and they quote for them.';

  @override
  String get noItemsFound => 'No items found.';

  @override
  String get platesLabel => 'Number of plates';

  @override
  String get functionTypeLabel => 'Function';

  @override
  String get functionHint => 'Gruhapravesam, wedding, birthday…';

  @override
  String eventAtLabel(String when) {
    return 'Date and time: $when';
  }

  @override
  String get satvikExtras => 'Satvik extras';

  @override
  String get madiLabel => 'Madi cooking (after bath, in madi clothes)';

  @override
  String get naivedyamLabel => 'Naivedyam to God before serving';

  @override
  String get deadlineLabel => 'Chefs can send quotes for';

  @override
  String hoursCount(int count) {
    return '$count hours';
  }

  @override
  String get findingChefs => 'Finding chefs…';

  @override
  String matchingChefsTitle(int count) {
    return 'Chefs who cook all $count items';
  }

  @override
  String matchingNote(int plates) {
    return 'Free on your date, take $plates plates, and cook your food type.';
  }

  @override
  String get noFullMatch => 'No chef cooks all your items. These come closest:';

  @override
  String get noChefsAtAll =>
      'No chef is free for this date and number of plates. Try another date or fewer plates.';

  @override
  String canMakeXofY(int x, int y) {
    return 'Can make $x of $y items';
  }

  @override
  String missingItems(String items) {
    return 'Missing: $items';
  }

  @override
  String get sendToAll => 'Send to all matching chefs';

  @override
  String sendRequest(int count) {
    return 'Send Request ($count)';
  }

  @override
  String requestSentChefs(int count, int hours) {
    return 'Request sent to $count chefs. Quotes come in within $hours hours.';
  }

  @override
  String get quotesSealedNote =>
      'Each chef sees only their own quote. You see all of them.';

  @override
  String get crDetailTitle => 'Cooking request';

  @override
  String platesCount(int count) {
    return '$count plates';
  }

  @override
  String quotesClose(String when) {
    return 'Quotes close $when';
  }

  @override
  String get quotesClosed => 'Quote time is over';

  @override
  String quotesTitle(int count) {
    return 'Quotes ($count)';
  }

  @override
  String get sortPrice => 'Price';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortDone => 'Functions';

  @override
  String perPlate(String price) {
    return '$price per plate';
  }

  @override
  String totalPrice(String price) {
    return 'Total $price';
  }

  @override
  String get incGroceries => 'Groceries';

  @override
  String get incVessels => 'Vessels';

  @override
  String get incStaff => 'Serving staff';

  @override
  String get incCleaning => 'Cleaning';

  @override
  String get incLeaves => 'Banana leaves / plates';

  @override
  String get cookingOnly => 'Cooking only';

  @override
  String get noQuotesYet => 'No quotes yet. The chefs have been told.';

  @override
  String waitingChefs(int count) {
    return '$count not quoted yet';
  }

  @override
  String declinedChefs(int count) {
    return '$count declined';
  }

  @override
  String get selectChef => 'Select';

  @override
  String confirmChefQ(String name, String total) {
    return 'Book $name for $total?';
  }

  @override
  String get confirmChefBody =>
      'The other chefs will be told they were not selected this time.';

  @override
  String get confirmBtn => 'Confirm';

  @override
  String chefBookedMsg(String name) {
    return 'Booked. $name has been told.';
  }

  @override
  String get extendDeadline => 'Extend deadline (once)';

  @override
  String get deadlineExtendedMsg =>
      'Deadline extended. The chefs have been told.';

  @override
  String get cancelChefRequestQ => 'Cancel this cooking request?';

  @override
  String bookedChef(String name) {
    return 'Booked: $name';
  }

  @override
  String get crOpen => 'Waiting for quotes';

  @override
  String get crBooked => 'Booked';

  @override
  String get crCancelled => 'Cancelled';

  @override
  String get crExpired => 'No chef chosen';

  @override
  String quotesCount(int count) {
    return '$count quotes';
  }

  @override
  String get cookingRequests => 'Cooking requests';

  @override
  String get noCookingRequests => 'No cooking requests.';

  @override
  String itemsTitle(int count) {
    return 'Items ($count)';
  }

  @override
  String satvikExtrasLine(String madi, String naivedyam) {
    return 'Madi: $madi · Naivedyam first: $naivedyam';
  }

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get chefInboxTitle => 'Cooking requests for you';

  @override
  String get noChefInbox => 'No cooking requests yet.';

  @override
  String get invInvited => 'Quote now';

  @override
  String get invQuoted => 'Quoted';

  @override
  String get invDeclined => 'Declined';

  @override
  String get invSelected => 'You\'re booked';

  @override
  String get invNotSelected => 'Not selected this time';

  @override
  String get quoteTitle => 'Your quote';

  @override
  String get pricePerPlateLabel => 'Your price per plate';

  @override
  String minPerPlateHelp(String price, String food) {
    return 'At least $price per plate for $food';
  }

  @override
  String totalAuto(int plates, String per, String total) {
    return '$plates plates × $per = $total';
  }

  @override
  String get quoteIncludesQ => 'Your price includes';

  @override
  String get quoteNote => 'Note for the family (optional)';

  @override
  String get sendQuote => 'Send quote';

  @override
  String get updateQuote => 'Update quote';

  @override
  String get quoteSent => 'Quote sent. Only the family sees it.';

  @override
  String get declineRequestQ => 'Decline this request?';

  @override
  String get declinedRequestMsg =>
      'Declined. The family will not see you on this request.';

  @override
  String get quoteSealedChef =>
      'Sealed quote: other chefs cannot see your price, and you cannot see theirs.';

  @override
  String get familyNotes => 'Notes from the family';

  @override
  String get quoteForNoApp => 'Quote for chefs without the app';

  @override
  String get quoteForNoAppNote =>
      'Call the chef, read out the menu, and enter their price per plate.';

  @override
  String quoteForName(String name) {
    return 'Quote for $name';
  }

  @override
  String dakshinaCount(int count) {
    return 'Dakshina set for $count poojas';
  }

  @override
  String get dakshinaLabel => 'Dakshina';

  @override
  String get muhurthamDakshinaLabel => 'Muhurtham day dakshina (optional)';

  @override
  String get muhurthamDakshinaHelp =>
      'For busy auspicious days. At least the normal dakshina.';

  @override
  String get dakshinaFamilyNote =>
      'Families see one dakshina for each pooja. Your muhurtham day dakshina applies on the days you mark. Only you can change these.';

  @override
  String get iPerformThis => 'I perform this pooja';

  @override
  String get savedShort => 'Saved.';

  @override
  String get unavailableDates => 'Unavailable dates';

  @override
  String get addDate => 'Add a date';

  @override
  String get unavailableNote => 'Families cannot book you on these dates.';

  @override
  String get noneYet => 'None yet.';

  @override
  String get myMenu => 'My menu and plates';

  @override
  String menuSummary(int count, int plates) {
    return '$count items on your menu · up to $plates plates';
  }

  @override
  String menuSummaryNoPlates(int count) {
    return '$count items on your menu · set your maximum plates to get requests';
  }

  @override
  String get maxPlatesLabel => 'Maximum plates you can cook';

  @override
  String get foodTypesLabel => 'Food you cook';

  @override
  String get satvikReviewNote =>
      'Turning on Pure Satvik sends your listing for a quick check again.';

  @override
  String get emergencyRateLabel => 'Emergency rate per plate (optional)';

  @override
  String get tickItems => 'Tick the items you cook';

  @override
  String get workPhotos => 'Photos of my work';

  @override
  String get addPhoto => 'Add photo';

  @override
  String photosCount(int count) {
    return '$count of 12 photos';
  }

  @override
  String get removePhotoQ => 'Remove this photo?';

  @override
  String get remove => 'Remove';

  @override
  String get experienceLabel => 'Years of experience';

  @override
  String get usualPerPlate => 'Usual price per plate';

  @override
  String poojaLine(String pooja, String price) {
    return '$pooja · dakshina $price';
  }

  @override
  String extraDakshinaGot(String price) {
    return 'Extra dakshina $price';
  }

  @override
  String get editListingFor => 'Dakshina, dates, menu';

  @override
  String get giveExtraDakshina => 'Give extra dakshina';

  @override
  String get extraDakshinaHelp =>
      'Optional. Only you and the poojari see this. It is never shown to others or used for ranking.';

  @override
  String get extraDakshinaThanks => 'Thank you. The poojari has been told.';

  @override
  String get amountLabel => 'Amount';

  @override
  String get rate => 'Rate';

  @override
  String rateTitle(String name) {
    return 'Rate $name';
  }

  @override
  String get reviewComment => 'Comment (optional)';

  @override
  String get reviewThanks => 'Thank you for your review.';

  @override
  String get rated => 'Rated';

  @override
  String dakshinaAmount(String price) {
    return 'Dakshina $price';
  }

  @override
  String get viewRequest => 'View';

  @override
  String readyNowPlate(int count, String price) {
    return '$count ready now · from $price per plate';
  }

  @override
  String get setEmergencyRateFirst =>
      'Set your emergency rate per plate in \"My menu and plates\" to accept urgent requests.';

  @override
  String get menuTab => 'Menu';

  @override
  String get addCategory => 'Add category';

  @override
  String get addItem => 'Add item';

  @override
  String get editItem => 'Edit item';

  @override
  String get editCategory => 'Edit category';

  @override
  String get nameEnLabel => 'Name in English letters';

  @override
  String get nameEnHelp =>
      'The Telugu name written in English, like \"Vadalu\".';

  @override
  String get nameTeLabel => 'Name in Telugu';

  @override
  String get categoryLabel => 'Category';

  @override
  String get activeLabel => 'Shown to families and chefs';

  @override
  String get hiddenChip => 'Hidden';

  @override
  String get muhurthamDaysTitle => 'Muhurtham days';

  @override
  String get muhurthamDaysNote =>
      'On these days, poojaris\' muhurtham day dakshina applies.';

  @override
  String get rPoojariCommission => 'Commission on dakshina';

  @override
  String get rPoojariCommissionHelp =>
      '0 = poojari bookings are free. Never taken on extra dakshina.';

  @override
  String get rMinVeg => 'Minimum per plate · Veg';

  @override
  String get rMinNonveg => 'Minimum per plate · Non-Veg';

  @override
  String get rMinSatvik => 'Minimum per plate · Pure Satvik';

  @override
  String get rMinHelp => 'Chef quotes below this are refused.';

  @override
  String samplePoojari(String total, String mine, String theirs) {
    return 'Dakshina of $total → you $mine, poojari $theirs.';
  }

  @override
  String sampleChef(String total, String mine, String theirs) {
    return 'Chef booking of $total → you $mine, chef $theirs.';
  }

  @override
  String get fromChefs => 'From chef bookings';

  @override
  String get srcChef => 'Chef';

  @override
  String nBookingNew(String pooja, String when) {
    return 'New booking: $pooja on $when';
  }

  @override
  String nBookingConfirmed(String name, String when) {
    return '$name confirmed your booking for $when';
  }

  @override
  String nBookingDeclined(String name, String when) {
    return '$name cannot come on $when. Please book another.';
  }

  @override
  String nExtraDakshina(String price) {
    return 'A family gave you extra dakshina of $price';
  }

  @override
  String nChefRequestNew(String function, int plates, String when) {
    return 'New cooking request: $function, $plates plates, $when';
  }

  @override
  String nQuoteReceived(String name, String function) {
    return '$name sent a quote for $function';
  }

  @override
  String nDeadlineExtended(String function, String when) {
    return 'Quotes for $function now close $when';
  }

  @override
  String nChefSelected(String function, String when, String price) {
    return 'You\'re booked: $function on $when, total $price';
  }

  @override
  String nChefNotSelected(String function) {
    return 'Not selected this time: $function';
  }

  @override
  String nChefRequestCancelled(String function) {
    return 'The family cancelled: $function';
  }

  @override
  String nEmergencyAccepted(String name, String price) {
    return '$name accepted your urgent request · $price';
  }

  @override
  String get msgChefsViaRequest =>
      'Chefs are booked through a cooking request.';

  @override
  String get msgNoSuchPooja => 'This poojari does not perform this pooja.';

  @override
  String get msgPoojariUnavailable =>
      'The poojari is not available on this date.';

  @override
  String msgMinPlate(String price) {
    return 'The minimum is $price per plate for this food type. Please quote at least that.';
  }

  @override
  String get msgDeadlinePassed => 'The quote deadline has passed.';

  @override
  String get msgNotInvited => 'You were not asked to quote on this request.';

  @override
  String get msgRequestClosed => 'This request is closed.';

  @override
  String get msgOnlySatvik =>
      'Only Pure Satvik chefs can quote on this request.';

  @override
  String get msgExtendOnce => 'The deadline can be extended only once.';

  @override
  String get msgPastFunction => 'The deadline cannot go past the function.';

  @override
  String get msgPlates => 'Enter the number of plates (10 to 10,000).';

  @override
  String get msgFunctionType => 'Enter the function type.';

  @override
  String get msgDeadlineBeforeFunction =>
      'The quote deadline must end before the function. Choose a shorter deadline or a later date.';

  @override
  String get msgSelectItem => 'Select at least one item.';

  @override
  String get msgItemsFood => 'Some items do not suit the food type.';

  @override
  String get msgSelectChef => 'Select at least one chef.';

  @override
  String get msgUpTo20 => 'Select up to 20 chefs.';

  @override
  String get msgChefsNotFree =>
      'Some selected chefs are not available for this request.';

  @override
  String get msgChefNoLongerFree =>
      'This chef is no longer free on that date. Please choose another quote.';

  @override
  String get msgFiveRequests => 'You already have 5 open cooking requests.';

  @override
  String get msgRateAfter => 'You can rate after the function.';

  @override
  String get msgTwelvePhotos => 'You can add up to 12 photos.';

  @override
  String get msgAmountMax => 'Enter an amount up to ₹1,00,000.';

  @override
  String get msgMuhurthamLow =>
      'Muhurtham day dakshina must be at least the normal dakshina.';

  @override
  String get msgMorePlates => 'This is more plates than your maximum.';

  @override
  String get msgSetRate => 'Set your emergency rate per plate first.';

  @override
  String get msgYouDeclined => 'You have declined this request.';

  @override
  String get msgBiddingEnded =>
      'Bidding has ended. Book at the fixed dakshina, or ask chefs for quotes.';

  @override
  String get callShubhakaryam => 'Call Shubhakaryam';

  @override
  String get poojariCallNote =>
      'We connect you with the poojari. If he does not answer, call us and we will give you his number.';

  @override
  String get chefCallNote =>
      'For anything about the cooking, call us. We speak to the chef for you.';

  @override
  String get markFunctionDone => 'Function done';

  @override
  String get functionDoneThanks => 'Marked as done. Thank you!';

  @override
  String get chefSideCallNote =>
      'Shubhakaryam gives you the address and the family\'s needs. Call us for anything.';

  @override
  String commissionLine(int percent, String amount, String payout) {
    return 'Our commission: $percent plates in every 100 ($amount). You receive $payout.';
  }

  @override
  String get noContactHelp =>
      'No phone numbers, emails or links. Shubhakaryam connects you.';

  @override
  String get confirmedChef =>
      'Confirmed. Shubhakaryam will give you the details.';

  @override
  String get noEmergencyDakshina => 'Emergency dakshina not set yet.';

  @override
  String emergencyDakshinaLine(String price) {
    return 'Your emergency dakshina: $price';
  }

  @override
  String get setEmergencyDakshinaFirst =>
      'Set your emergency dakshina in \"My dakshina\" to accept urgent requests.';

  @override
  String get askInboxTitle => 'Families asking for a poojari';

  @override
  String get noAskInbox => 'No requests from families right now.';

  @override
  String repliesClose(String time) {
    return 'reply by $time';
  }

  @override
  String get prInvited => 'New';

  @override
  String get prReplied => 'Replied';

  @override
  String get prDeclined => 'Declined';

  @override
  String get prSelected => 'Booked';

  @override
  String get prNotSelected => 'Not selected';

  @override
  String get noContactMsg =>
      'Phone numbers, emails and links are not allowed here. Shubhakaryam connects you.';

  @override
  String get msgOwnDakshina => 'Only the poojari sets his own dakshina.';

  @override
  String get msgNeedPooja =>
      'Approval needs at least one pooja with its dakshina.';

  @override
  String get msgSetEmergencyDakshina => 'Set your emergency dakshina first.';

  @override
  String get msgDoneAfter =>
      'This can be marked done after the function, on a confirmed booking.';

  @override
  String get msgUseEmergency =>
      'For a function within 12 hours, use Emergency.';

  @override
  String get msgWithinYear => 'Pick a date within a year.';

  @override
  String get msgNotes500 => 'Notes can be up to 500 letters.';

  @override
  String get msgThreeAsks => 'You already have 3 open requests to poojaris.';

  @override
  String get msgNoPoojariFree =>
      'No poojari is free for this pooja at that time. Try another date.';

  @override
  String get msgNotSentToYou => 'This request was not sent to you.';

  @override
  String get msgReplyEnded => 'The reply time has ended.';

  @override
  String get msgDakshinaOnePooja =>
      'Enter the dakshina for at least one pooja.';

  @override
  String get msgEnterDakshina => 'Enter the dakshina.';

  @override
  String get msgPoojariNoLongerFree =>
      'This poojari is no longer free at that time. Please choose another.';

  @override
  String nAskNew(String pooja, String time) {
    return 'A family asks for a poojari: $pooja, $time. Reply with your dakshina.';
  }

  @override
  String nAskReply(String poojari, String pooja) {
    return '$poojari replied for $pooja.';
  }

  @override
  String nAskSelected(String pooja, String time, String dakshina) {
    return 'You are booked: $pooja, $time, dakshina $dakshina.';
  }

  @override
  String nAskNotSelected(String pooja) {
    return 'The family chose another poojari for $pooja this time.';
  }

  @override
  String nAskCancelled(String pooja) {
    return 'The family cancelled their request for $pooja.';
  }

  @override
  String get tabAsk => 'Ask';

  @override
  String get askTitle => 'Ask all poojaris';

  @override
  String askIntro(int hours) {
    return 'Not sure whom to choose? Tell us the pooja and the date. Every free poojari for that pooja replies with his dakshina within $hours hours. Only you see the replies. You choose.';
  }

  @override
  String get askNewRequest => 'New request';

  @override
  String get askMyRequests => 'My requests';

  @override
  String get askNoRequests => 'You have not asked yet.';

  @override
  String askReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
      zero: 'no replies yet',
    );
    return '$_temp0';
  }

  @override
  String get askNoMatch =>
      'No poojari is free for this pooja at that time. Try another date.';

  @override
  String askWillReach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poojaris will get your request.',
      one: '1 poojari will get your request.',
    );
    return '$_temp0';
  }

  @override
  String get askSend => 'Send to poojaris';

  @override
  String askSent(int count, int hours) {
    return 'Sent to $count poojaris. Replies come in within $hours hours.';
  }

  @override
  String get askNotFound => 'This request is no longer available.';

  @override
  String askRepliesTitle(int count) {
    return 'Replies ($count)';
  }

  @override
  String get askSortDakshina => 'Dakshina';

  @override
  String get askSortRating => 'Rating';

  @override
  String get askOnlyYouSee =>
      'Only you see these replies. No poojari sees another\'s.';

  @override
  String get askWaiting =>
      'Waiting for replies. We will tell you as they come.';

  @override
  String get askNoReplies => 'No poojari replied this time.';

  @override
  String get askCancelQ => 'Cancel this request to poojaris?';

  @override
  String askChooseQ(String name, String dakshina) {
    return 'Book $name for $dakshina?';
  }

  @override
  String get askChooseBody =>
      'The other poojaris will be told they were not selected this time.';

  @override
  String askBookedMsg(String name) {
    return 'Booked. $name has been told.';
  }

  @override
  String get askChooseBtn => 'Book Poojari';

  @override
  String askSentTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent to $count poojaris',
      one: 'Sent to 1 poojari',
    );
    return '$_temp0';
  }

  @override
  String askRepliesBy(String time) {
    return 'Replies by $time';
  }

  @override
  String get askReplyTimeOver => 'The reply time is over.';

  @override
  String askYouAreBooked(String dakshina) {
    return 'The family booked you. Dakshina $dakshina.';
  }

  @override
  String get askNotSelectedBox => 'The family chose another poojari this time.';

  @override
  String get askYouDeclined => 'You declined this request.';

  @override
  String get askFamilyCancelled => 'The family cancelled this request.';

  @override
  String get askPrivateReply =>
      'Reply with your dakshina. Only the family sees it; other poojaris do not.';

  @override
  String get askReplySent => 'Reply sent to the family.';

  @override
  String get askSendReply => 'Send reply';

  @override
  String get askUpdateReply => 'Update reply';

  @override
  String get myMuhurthamDays => 'My muhurtham days';

  @override
  String get myMuhurthamDaysNote =>
      'On the days you mark here, your muhurtham day dakshina applies.';

  @override
  String get poojariOwnDakshinaNote =>
      'The poojari sets his own dakshina and muhurtham days.';

  @override
  String get emergencyDakshinaTitle => 'Emergency dakshina';

  @override
  String get emergencyDakshinaHelp =>
      'For urgent requests within 12 hours. Leave empty if you do not take them.';

  @override
  String get yourDakshinaTitle => 'Your dakshina for each pooja';

  @override
  String get theirDakshinaTitle => 'Their dakshina for each pooja';

  @override
  String get dakshinaRegisterHelp =>
      'Fill only the poojas done. Families see exactly this. Shubhakaryam never changes it and takes no commission.';

  @override
  String get changeDakshinaLater =>
      'Change your dakshina, emergency dakshina and muhurtham days from the Work tab.';

  @override
  String get rEmergencyChef => 'Commission on chef emergency bookings';

  @override
  String get rEmergencyChefHelp =>
      'Plates in every 100, for urgent chef bookings.';

  @override
  String get unitPlatesPer100 => 'plates / 100';

  @override
  String get poojariNoCommission =>
      'Poojaris: no commission. The family pays the poojari\'s own dakshina.';

  @override
  String sampleChefEmergency(String total, String mine, String theirs) {
    return 'Chef emergency booking of $total → you $mine, chef $theirs.';
  }

  @override
  String get confirmDoneTitle => 'Function done? (for referral rewards)';

  @override
  String get confirmDoneHelp =>
      'A referral reward is earned only after the function is done. Call the family and confirm if they have not marked it.';

  @override
  String overBudgetDakshinaNote(String price, String budget) {
    return 'Your emergency dakshina $price is above their budget of $budget.';
  }

  @override
  String get askOpen => 'Waiting for replies';

  @override
  String get termsTitle => 'Terms and conditions';

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String get legalInEnglish =>
      'This legal text is in English. Call us if you would like it explained in Telugu.';

  @override
  String get termsGateTitle => 'Before you start';

  @override
  String get termsChangedTitle => 'Our terms have changed';

  @override
  String get termsGateBody =>
      'Please read our terms and privacy policy. They explain how bookings work, who sees your details and how to delete your account.';

  @override
  String get termsAgreeLabel =>
      'I am 18 or older, and I agree to the terms and conditions and the privacy policy.';

  @override
  String get termsAgreeBtn => 'Agree and continue';

  @override
  String get loginAgreePrefix => 'By continuing you agree to our';

  @override
  String get andWord => 'and';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountQ => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'This removes your profile, bookings, requests, reviews and notifications for good. Upcoming bookings are cancelled and the other side is told. Referral rewards not yet paid are lost.';

  @override
  String get deleteAccountProvider =>
      'Your listing, photo, ID proof and location are removed too, and families with upcoming bookings are told.';

  @override
  String get deleteAccountBtn => 'Delete';

  @override
  String get deleteAccountTypeTitle => 'Type DELETE to confirm';

  @override
  String get deleteAccountTypeLabel => 'Type DELETE';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get providerTermsLabel =>
      'I agree to the terms for poojaris and chefs, including the commission on chef bookings.';

  @override
  String get providerTermsRequired =>
      'Please agree to the terms to list yourself.';

  @override
  String nBookingCancelled(String time) {
    return 'A family cancelled their booking for $time.';
  }

  @override
  String nProviderLeft(String provider, String time) {
    return '$provider has left Shubhakaryam. Your booking for $time is cancelled. Please book again or call us.';
  }

  @override
  String get msgOnlySuperDelete =>
      'The only super admin cannot delete their account. Make someone else super admin first.';

  @override
  String get msgDemoDelete =>
      'Demo mode: nothing is deleted. In the real app your account and data are removed.';
}
