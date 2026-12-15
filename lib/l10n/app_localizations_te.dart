// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appName => 'శుభకార్యం';

  @override
  String get tagline => 'పూజారి & వంటవారిని బుక్ చేయండి';

  @override
  String get cityKadapa => 'కడప';

  @override
  String get typePoojari => 'పూజారి';

  @override
  String get typeChef => 'వంటవారు';

  @override
  String get typePoojaris => 'పూజారులు';

  @override
  String get typeChefs => 'వంటవారు';

  @override
  String get all => 'అన్నీ';

  @override
  String get roleCustomer => 'కస్టమర్';

  @override
  String get roleProvider => 'సేవాదారు';

  @override
  String get roleAdmin => 'అడ్మిన్';

  @override
  String get roleSuperAdmin => 'సూపర్ అడ్మిన్';

  @override
  String get tabExplore => 'హోమ్';

  @override
  String get tabEmergency => 'అత్యవసరం';

  @override
  String get tabBookings => 'బుకింగ్‌లు';

  @override
  String get tabWork => 'నా పని';

  @override
  String get tabAdmin => 'అడ్మిన్';

  @override
  String get tabAccount => 'ఖాతా';

  @override
  String get loadError =>
      'లోడ్ కాలేదు. ఇంటర్నెట్ చూసి, కిందకు లాగి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get retry => 'మళ్ళీ ప్రయత్నించండి';

  @override
  String get sampleData => 'నమూనా వివరాలు.';

  @override
  String get genericError =>
      'ఏదో పొరపాటు జరిగింది. ఇంటర్నెట్ చూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get cancel => 'రద్దు';

  @override
  String get save => 'సేవ్ చేయండి';

  @override
  String get done => 'పూర్తయింది';

  @override
  String get call => 'కాల్ చేయండి';

  @override
  String callNumber(String phone) {
    return 'కాల్ · $phone';
  }

  @override
  String callName(String name, String phone) {
    return '$name · $phone';
  }

  @override
  String couldNotDial(String phone) {
    return 'డయలర్ తెరవలేకపోయాం. $phone కు కాల్ చేయండి.';
  }

  @override
  String get you => 'మీరు';

  @override
  String familyIn(String area) {
    return '$area కుటుంబం';
  }

  @override
  String get earlier => 'గతంలో';

  @override
  String get mobileNumber => 'మొబైల్ నంబర్';

  @override
  String get sendCode => 'కోడ్ పంపండి';

  @override
  String enterCode(String phone) {
    return '+91 $phone కు వచ్చిన 6 అంకెల కోడ్ ఇవ్వండి.';
  }

  @override
  String get code => 'కోడ్';

  @override
  String get verify => 'నిర్ధారించండి';

  @override
  String get changeNumber => 'నంబర్ మార్చండి';

  @override
  String get yourName => 'మీ పేరు';

  @override
  String get yourArea => 'కడపలో మీ ప్రాంతం';

  @override
  String get continueBtn => 'కొనసాగించండి';

  @override
  String get invalidPhone => 'సరైన 10 అంకెల మొబైల్ నంబర్ ఇవ్వండి.';

  @override
  String get enterName => 'మీ పేరు ఇవ్వండి.';

  @override
  String get noProviders => 'ఇంకా ఎవరూ లేరు.';

  @override
  String ratingLine(String rating, int count) {
    return '★ $rating · $count బుకింగ్‌లు';
  }

  @override
  String get newNotRated => 'కొత్తవారు · ఇంకా రేటింగ్ లేదు';

  @override
  String get sending => 'పంపుతున్నాం…';

  @override
  String get muhurthamTime => 'ముహూర్తం సమయం';

  @override
  String viewPhoto(String name) {
    return '$name ఫోటో';
  }

  @override
  String get emergencyTitle => 'అత్యవసర బుకింగ్';

  @override
  String emergencySubtitle(int hours) {
    return '$hours గంటల్లో పూజారి లేదా వంటవారు కావాలా? అందుబాటులో ఉన్నవారికి మీ అభ్యర్థన వెంటనే కనిపిస్తుంది.';
  }

  @override
  String get urgentPoojari => 'అత్యవసర పూజారి';

  @override
  String get urgentChef => 'అత్యవసర వంటవారు';

  @override
  String get noneAvailable => 'ఇప్పుడు ఎవరూ అందుబాటులో లేరు';

  @override
  String readyNow(int count, String price) {
    return '$count మంది సిద్ధం · $price నుండి';
  }

  @override
  String get emergencyPriceNote =>
      'పూజారి: ఆయన స్వంత అత్యవసర దక్షిణ. వంటవారు: వారి అత్యవసర ధర ప్లేట్‌కు. మీరు గరిష్ట బడ్జెట్ పెట్టవచ్చు.';

  @override
  String get yourRequests => 'మీ అభ్యర్థనలు';

  @override
  String get noActiveEmergency => 'అత్యవసర అభ్యర్థనలు ఏవీ లేవు.';

  @override
  String get emOpen => 'సేవాదారు కోసం చూస్తున్నాం';

  @override
  String get emAccepted => 'అంగీకరించారు';

  @override
  String get emCancelled => 'రద్దయింది';

  @override
  String get emExpired => 'గడువు ముగిసింది';

  @override
  String guestsCount(int count) {
    return '$count ప్లేట్లు';
  }

  @override
  String budgetOf(String price) {
    return 'బడ్జెట్ $price';
  }

  @override
  String isComing(String name, String price) {
    return '$name వస్తున్నారు · $price';
  }

  @override
  String get cancelRequest => 'అభ్యర్థన రద్దు';

  @override
  String get requestCancelled => 'అభ్యర్థన రద్దయింది.';

  @override
  String get occasionLabel => 'ఏ కార్యక్రమం?';

  @override
  String get occasionHintChef => 'నిశ్చితార్థం భోజనానికి వంటవారు రాలేదు';

  @override
  String get occasionHintPoojari => 'శాంతి పూజ, గృహ ప్రవేశం';

  @override
  String get occasionRequired => 'దేనికోసమో చెప్పండి.';

  @override
  String neededAt(String time) {
    return 'కావాల్సిన సమయం $time';
  }

  @override
  String get neededAtHelp => 'కావాల్సిన సమయం';

  @override
  String get areaInKadapa => 'కడపలో ప్రాంతం';

  @override
  String get guestsLabel => 'ప్లేట్ల సంఖ్య';

  @override
  String get guestsRequired => 'ప్లేట్ల సంఖ్య ఇవ్వండి.';

  @override
  String get maxBudgetLabel => 'గరిష్ట బడ్జెట్ (ఐచ్ఛికం)';

  @override
  String get budgetInvalid => 'మొత్తం ఇవ్వండి లేదా ఖాళీగా వదలండి.';

  @override
  String get notesLabel => 'గమనికలు (ఐచ్ఛికం)';

  @override
  String get emergencyFormNote =>
      'పూజారి: ఆయన స్వంత అత్యవసర దక్షిణ. వంటవారు: వారి అత్యవసర ధర × ప్లేట్లు. మీ బడ్జెట్‌లో ఉన్నవారు మాత్రమే అంగీకరించగలరు.';

  @override
  String get sendEmergency => 'అత్యవసర అభ్యర్థన పంపండి';

  @override
  String get emergencySent => 'అందుబాటులో ఉన్నవారికి అభ్యర్థన పంపాం.';

  @override
  String get myBookings => 'నా బుకింగ్‌లు';

  @override
  String get upcoming => 'రాబోయేవి';

  @override
  String get nothingBooked => 'ఇంకా ఏమీ బుక్ చేయలేదు.';

  @override
  String get stPending => 'సేవాదారు కోసం వేచి ఉంది';

  @override
  String get stConfirmed => 'ఖాయమైంది';

  @override
  String get stDeclined => 'తిరస్కరించారు';

  @override
  String get stInAuction => 'పాత వేలం (ముగిసింది)';

  @override
  String get stWon => 'బుక్ అయింది';

  @override
  String get stLost => 'బుక్ కాలేదు';

  @override
  String get stCancelled => 'రద్దయింది';

  @override
  String payToHold(String deposit) {
    return 'సమయం ఖాయానికి ఇప్పుడు $deposit చెల్లించండి, మిగతాది కార్యక్రమం తర్వాత.';
  }

  @override
  String get cancelBookingQ => 'ఈ బుకింగ్ రద్దు చేయాలా?';

  @override
  String get keep => 'ఉంచండి';

  @override
  String get cancelBooking => 'బుకింగ్ రద్దు';

  @override
  String get bookingCancelled => 'బుకింగ్ రద్దయింది.';

  @override
  String get myWork => 'నా పని';

  @override
  String get registerFromAccount => 'ఖాతా నుండి సేవాదారుగా నమోదు చేసుకోండి.';

  @override
  String get verified => 'ధృవీకరించబడింది';

  @override
  String get underReview => 'పరిశీలనలో ఉంది';

  @override
  String yourPrice(String price) {
    return 'సాధారణంగా ప్లేట్‌కు: $price';
  }

  @override
  String youAsked(String price) {
    return 'మీరు $price అడిగారు.';
  }

  @override
  String emergencyPay(String total, String payout) {
    return 'అత్యవసర పనికి కుటుంబం $total చెల్లిస్తుంది; మీకు $payout వస్తుంది.';
  }

  @override
  String get uploadIdNote =>
      'ధృవీకరణ కోసం మీ ఫోటో, గుర్తింపు పత్రం అప్‌లోడ్ చేయండి.';

  @override
  String get idReceived => 'ఫోటో, గుర్తింపు అందాయి. ధృవీకరణకు సుమారు 48 గంటలు.';

  @override
  String get editListing => 'వివరాలు మార్చండి';

  @override
  String get availableEmergencies => 'అత్యవసర పనులకు అందుబాటులో';

  @override
  String get availableEmergenciesOn =>
      'అకస్మాత్తు అవసరం ఉన్న కుటుంబాలు మిమ్మల్ని చేరగలరు. పనిలో ఉన్నప్పుడు ఆపండి.';

  @override
  String get availableAfterVerify => 'ధృవీకరణ తర్వాత అందుబాటులోకి వస్తుంది.';

  @override
  String get emergencyRequests => 'అత్యవసర అభ్యర్థనలు';

  @override
  String openCount(int count) {
    return '$count తెరిచి ఉన్నాయి';
  }

  @override
  String get noOpenEmergency => 'ఇప్పుడు అత్యవసర అభ్యర్థనలు లేవు.';

  @override
  String get emergencyJobs => 'మీరు అంగీకరించిన అత్యవసర పనులు';

  @override
  String youReceive(String price) {
    return 'మీకు $price';
  }

  @override
  String get requestsToAnswer => 'జవాబివ్వాల్సిన అభ్యర్థనలు';

  @override
  String newCount(int count) {
    return '$count కొత్తవి';
  }

  @override
  String get noNewRequests => 'కొత్త అభ్యర్థనలు లేవు.';

  @override
  String get decline => 'తిరస్కరించండి';

  @override
  String get accept => 'అంగీకరించండి';

  @override
  String get declinedMsg => 'తిరస్కరించారు.';

  @override
  String get confirmedCanCall =>
      'ఖాయమైంది. ఇప్పుడు మీరు కుటుంబానికి కాల్ చేయవచ్చు.';

  @override
  String get confirmedBookings => 'ఖాయమైన బుకింగ్‌లు';

  @override
  String get noConfirmed => 'ఇంకా ఖాయమైన బుకింగ్‌లు లేవు.';

  @override
  String get wonInBidding => 'బుక్ అయింది (పాత వేలం)';

  @override
  String get booked => 'బుక్ అయింది';

  @override
  String overBudgetNote(String price, String budget) {
    return 'మీ అత్యవసర ధర $price వారి బడ్జెట్ $budget కంటే ఎక్కువ.';
  }

  @override
  String yourEmergencyPrice(String price) {
    return 'మీ అత్యవసర ధర: $price';
  }

  @override
  String get acceptJob => 'ఈ పని అంగీకరించండి';

  @override
  String get acceptedCall => 'అంగీకరించారు. కుటుంబానికి తెలియజేశాం.';

  @override
  String get adminTitle => 'అడ్మిన్';

  @override
  String get superAdminTitle => 'సూపర్ అడ్మిన్';

  @override
  String get providersTab => 'సేవాదారులు';

  @override
  String providersNew(int count) {
    return 'సేవాదారులు ($count కొత్త)';
  }

  @override
  String get ratesTab => 'ధరలు & నియమాలు';

  @override
  String get usersTab => 'వినియోగదారులు';

  @override
  String get earningsTab => 'ఆదాయం';

  @override
  String get waitingReview => 'పరిశీలనకు వేచి';

  @override
  String get allProviders => 'అందరూ';

  @override
  String get nobodyWaiting => 'పరిశీలనకు ఎవరూ వేచి లేరు.';

  @override
  String daysLine(String days) {
    return 'రోజులు: $days';
  }

  @override
  String get notGiven => 'ఇవ్వలేదు';

  @override
  String priceLine(String price) {
    return 'ప్రాథమిక మొత్తం $price';
  }

  @override
  String askedLine(String price) {
    return 'అడిగింది $price';
  }

  @override
  String get viewId => 'గుర్తింపు చూడండి';

  @override
  String get noId => 'గుర్తింపు లేదు';

  @override
  String get noPhoto => 'ఫోటో లేదు';

  @override
  String get setPrice => 'ప్రాథమిక మొత్తం పెట్టండి';

  @override
  String get approve => 'ఆమోదించండి';

  @override
  String get suspend => 'నిలిపివేయండి';

  @override
  String nowLive(String name) {
    return '$name ఇప్పుడు యాప్‌లో కనిపిస్తారు.';
  }

  @override
  String nowHidden(String name) {
    return '$name దాచబడ్డారు.';
  }

  @override
  String get checkPriceFirst =>
      'ఆమోదించే ముందు ప్రాథమిక మొత్తం సూపర్ అడ్మిన్‌తో ఖాయం చేసుకోండి.';

  @override
  String get checkPhotoId => 'ఫోటో, గుర్తింపు పత్రం సరిపోతున్నాయో చూడండి.';

  @override
  String priceFor(String name) {
    return '$name ప్రాథమిక మొత్తం';
  }

  @override
  String theyAsked(String price) {
    return 'వారు $price అడిగారు.';
  }

  @override
  String get priceLabel => 'మొత్తం';

  @override
  String priceSet(String price) {
    return '$price గా పెట్టాం.';
  }

  @override
  String get onlySuperRates => 'వీటిని సూపర్ అడ్మిన్ మాత్రమే మార్చగలరు.';

  @override
  String get rStandard => 'వంటవారి బుకింగ్‌లపై కమీషన్';

  @override
  String get rStandardHelp =>
      'ప్రతి 100 ప్లేట్లకు. 5 = ప్రతి 100 ప్లేట్లకు 5 ప్లేట్ల ధర.';

  @override
  String get rSurcharge => 'ప్రాథమిక దక్షిణపై అత్యవసర అదనం';

  @override
  String get rSurchargeHelp =>
      'పూజారులకు మాత్రమే. వంటవారు తమ అత్యవసర ధర తామే పెడతారు.';

  @override
  String get rWindow => 'అత్యవసర గడువు';

  @override
  String get rWindowHelp => 'ఎంత త్వరలో అయితే అత్యవసరంగా లెక్క.';

  @override
  String get rDeposit => 'సమయం ఖాయానికి ముందస్తు';

  @override
  String get unitHours => 'గంటలు';

  @override
  String get undoChanges => 'మార్పులు వెనక్కి';

  @override
  String get saveRates => 'ధరలు సేవ్ చేయండి';

  @override
  String get ratesSaved => 'ధరలు సేవ్ అయ్యాయి. ఇప్పటినుండి అమలు.';

  @override
  String get whatTheseMean => 'ఇవి ఇప్పుడు ఎలా పనిచేస్తాయి';

  @override
  String get searchUsers => 'పేరు లేదా ఫోన్ వెతకండి';

  @override
  String get onlySuperRoles => 'పాత్రలు సూపర్ అడ్మిన్ మాత్రమే మార్చగలరు.';

  @override
  String get noNameYet => '(ఇంకా పేరు లేదు)';

  @override
  String nowRole(String name, String role) {
    return '$name ఇప్పుడు $role.';
  }

  @override
  String get totalCommission => 'మొత్తం కమీషన్';

  @override
  String get fromBidding => 'పాత వేలం (భద్రపరిచింది)';

  @override
  String get fromEmergencies => 'అత్యవసరాల నుండి';

  @override
  String get fromNormal => 'పూజారి బుకింగ్‌ల నుండి';

  @override
  String get bookingsHeading => 'బుకింగ్‌లు';

  @override
  String get noEarnings => 'ఇంకా ఆదాయం లేదు.';

  @override
  String get srcBidding => 'పాత వేలం';

  @override
  String get srcEmergency => 'అత్యవసరం';

  @override
  String get srcNormal => 'పూజారి';

  @override
  String earningLine(String source, String base, String paid, String provider) {
    return '$source · మొత్తం $base · చెల్లింపు $paid · సేవాదారు $provider';
  }

  @override
  String get couldNotOpenFile => 'ఫైల్ తెరవలేకపోయాం.';

  @override
  String demoFile(String path) {
    return 'డెమో: $path';
  }

  @override
  String get account => 'ఖాతా';

  @override
  String get signedIn => 'లాగిన్ అయ్యారు';

  @override
  String get workWithUs => 'మాతో పనిచేయండి';

  @override
  String get registerAsProvider => 'పూజారి లేదా వంటవారిగా నమోదు';

  @override
  String get editMyListing => 'నా వివరాలు మార్చండి';

  @override
  String get registerPitch =>
      'కడపలో బుకింగ్‌లు పొందండి. పూజారులు దక్షిణ పెడతారు; వంటవారు ప్రతి కార్యక్రమానికి కొటేషన్ ఇస్తారు.';

  @override
  String liveAs(String type) {
    return 'యాప్‌లో ఉన్నారు · $type';
  }

  @override
  String get help => 'సహాయం';

  @override
  String get support => 'సహాయ కేంద్రం';

  @override
  String supportText(String phone) {
    return 'సేవాదారు అంగీకరించిన తర్వాత రద్దు, సమస్యలు లేదా చెల్లింపుల కోసం $phone కు కాల్ చేయండి.';
  }

  @override
  String get language => 'భాష';

  @override
  String get languageFixed => 'యాప్ మొదట తెరిచినప్పుడు ఎంచుకున్నారు.';

  @override
  String get demoViewAs => 'డెమో: యాప్‌ను ఇలా చూడండి';

  @override
  String get demoNote =>
      'నమూనా వివరాలు మాత్రమే. ప్రతి రకం వినియోగదారుగా ప్రయత్నించండి.';

  @override
  String get signOut => 'లాగ్ అవుట్';

  @override
  String get joinProvider => 'సేవాదారుగా చేరండి';

  @override
  String get myListing => 'నా వివరాలు';

  @override
  String get fullName => 'పూర్తి పేరు';

  @override
  String get cityArea => 'ఊరు, సేవ ప్రాంతం';

  @override
  String get specialities => 'ప్రత్యేకతలు';

  @override
  String get specHintPoojari => 'గృహ ప్రవేశం, రుద్రాభిషేకం';

  @override
  String get specHintChef => 'రాయలసీమ భోజనం, పెళ్ళి విందులు';

  @override
  String get languagesLabel => 'భాషలు';

  @override
  String get languagesHint => 'తెలుగు, సంస్కృతం';

  @override
  String get expectedFee => 'ప్రాథమిక దక్షిణ (అత్యవసర అభ్యర్థనలకు)';

  @override
  String get feeRequired => 'మొత్తం ఇవ్వండి.';

  @override
  String currentPriceNote(String price) {
    return 'ఇప్పుడు $price, శుభకార్యం పరిశీలించింది. మారిస్తే మళ్ళీ పరిశీలిస్తాం.';
  }

  @override
  String get availableOn => 'అందుబాటులో ఉండే రోజులు';

  @override
  String get dayMon => 'సోమ';

  @override
  String get dayTue => 'మంగళ';

  @override
  String get dayWed => 'బుధ';

  @override
  String get dayThu => 'గురు';

  @override
  String get dayFri => 'శుక్ర';

  @override
  String get daySat => 'శని';

  @override
  String get daySun => 'ఆది';

  @override
  String get yourPhoto => 'మీ ఫోటో';

  @override
  String get photoNote =>
      'మీ ముఖం స్పష్టంగా కనిపించే ఫోటో. మిమ్మల్ని తెలిసిన కుటుంబాలు గుర్తుపడతారు. తర్వాత మారిస్తే మళ్ళీ పరిశీలన అవసరం.';

  @override
  String get takePhoto => 'ఫోటో తీయండి';

  @override
  String get chooseFromGallery => 'గ్యాలరీ నుండి';

  @override
  String get photoUploaded => 'ఫోటో అప్‌లోడ్ అయింది.';

  @override
  String get photoRequired => 'మీ ఫోటో జోడించండి.';

  @override
  String get uploadId => 'గుర్తింపు పత్రం (ఆధార్ లేదా పాన్) అప్‌లోడ్';

  @override
  String idUploadedFile(String file) {
    return 'గుర్తింపు: $file · మార్చండి';
  }

  @override
  String get idUploadedShort => 'అప్‌లోడ్ అయింది';

  @override
  String get idNote =>
      'JPG, PNG లేదా PDF, 5 MB వరకు. శుభకార్యం సిబ్బంది మాత్రమే చూడగలరు.';

  @override
  String get idRequired => 'గుర్తింపు పత్రం అప్‌లోడ్ చేయండి.';

  @override
  String get idUploadedMsg => 'గుర్తింపు అప్‌లోడ్ అయింది.';

  @override
  String get fileTooBig => '5 MB కంటే చిన్న ఫైల్ ఎంచుకోండి.';

  @override
  String get saving => 'సేవ్ చేస్తున్నాం…';

  @override
  String get saveChanges => 'మార్పులు సేవ్ చేయండి';

  @override
  String get submitVerify => 'ధృవీకరణకు పంపండి';

  @override
  String get savedUpdated => 'సేవ్ అయింది. మీ వివరాలు మారాయి.';

  @override
  String get savedReview =>
      'సేవ్ అయింది. కొత్త ఫోటో/గుర్తింపు పరిశీలించాక మీ వివరాలు మళ్ళీ కనిపిస్తాయి.';

  @override
  String submittedNote(String name) {
    return '$name ధృవీకరణకు పంపబడింది. మీ ఫోటో, గుర్తింపు చూసి, మీతో ధర ఖాయం చేస్తాం (సుమారు 48 గంటల్లో). తర్వాత మీ వివరాలు యాప్‌లో కనిపిస్తాయి.';
  }

  @override
  String get msgSignIn => 'ముందుగా లాగిన్ అవ్వండి.';

  @override
  String get msgProviderUnavailable => 'ఈ సేవాదారు అందుబాటులో లేరు.';

  @override
  String get msgPickFuture => 'రాబోయే సమయం ఎంచుకోండి.';

  @override
  String msgEmergencyWindow(String hours) {
    return 'అత్యవసర అభ్యర్థనలు తదుపరి $hours గంటలకే. తర్వాతి తేదీలకు సాధారణంగా బుక్ చేయండి.';
  }

  @override
  String get msgTooMany => 'మీకు ఇప్పటికే 3 అత్యవసర అభ్యర్థనలు ఉన్నాయి.';

  @override
  String get msgOnlyVerified => 'ధృవీకరించిన సేవాదారులు మాత్రమే అంగీకరించగలరు.';

  @override
  String get msgTurnOn => 'ముందుగా అత్యవసర అందుబాటు ఆన్ చేయండి.';

  @override
  String get msgTaken =>
      'ఈ అభ్యర్థన ఇప్పటికే ఎవరో తీసుకున్నారు లేదా గడువు ముగిసింది.';

  @override
  String msgOverBudget(String price, String budget) {
    return 'మీ అత్యవసర మొత్తం $price ఈ కుటుంబం బడ్జెట్ $budget కంటే ఎక్కువ.';
  }

  @override
  String get msgOnlyOpenCancel =>
      'తెరిచి ఉన్న అభ్యర్థనలే ఇక్కడ రద్దు చేయవచ్చు. అంగీకరించినవాటికి సహాయ కేంద్రానికి కాల్ చేయండి.';

  @override
  String get msgAnswered => 'అభ్యర్థన లేదు లేదా ఇప్పటికే జవాబిచ్చారు.';

  @override
  String get msgCannotCancel => 'ఈ బుకింగ్ ఇక్కడ రద్దు చేయలేరు.';

  @override
  String get msgOnlySuper => 'ఇది సూపర్ అడ్మిన్ మాత్రమే చేయగలరు.';

  @override
  String get msgAdminsOnly => 'అడ్మిన్‌లకు మాత్రమే.';

  @override
  String get msgOwnRole => 'మీ పాత్రను మీరే మార్చలేరు.';

  @override
  String msgBadRates(String detail) {
    return 'విలువలు చూసుకోండి: $detail';
  }

  @override
  String referEarnTitle(String amount) {
    return '$amount సంపాదించండి: పూజారి లేదా వంటవారిని నమోదు చేయండి';
  }

  @override
  String get referTitleNoReward =>
      'మీకు తెలిసిన పూజారి లేదా వంటవారిని నమోదు చేయండి';

  @override
  String referPitch(String amount) {
    return 'మీకు తెలిసిన పూజారి లేదా వంటవారు ఉన్నారా? వారి ఫోటో, గుర్తింపు, లొకేషన్‌తో నమోదు చేయండి. వారి మొదటి కార్యక్రమం పూర్తయిన తర్వాత మీకు $amount వస్తుంది.';
  }

  @override
  String get referPitchNoReward =>
      'వారి ఫోటో, గుర్తింపు, లొకేషన్‌తో నమోదు చేయండి.';

  @override
  String get referScreenTitle => 'పూజారి లేదా వంటవారి నమోదు';

  @override
  String referBanner(String amount) {
    return 'వారి మొదటి కార్యక్రమం పూర్తయిన తర్వాత మీకు $amount వస్తుంది. జాబితాలో చేర్చే ముందు మేము వారికి కాల్ చేస్తాం.';
  }

  @override
  String get referBannerNoReward =>
      'జాబితాలో చేర్చే ముందు మేము వారికి కాల్ చేస్తాం.';

  @override
  String get theirName => 'వారి పూర్తి పేరు';

  @override
  String get theirPhone => 'వారి మొబైల్ నంబర్';

  @override
  String get theirPhoneHelp =>
      'బుకింగ్‌లు చూసుకోవడానికి వారు ఈ నంబర్‌తో లాగిన్ అవుతారు.';

  @override
  String get theirPhoto => 'వారి ఫోటో';

  @override
  String get theirPhotoNote =>
      'వారి ముఖం స్పష్టంగా కనిపించే ఫోటో, ఇప్పుడే తీసింది.';

  @override
  String get consentLabel =>
      'జాబితాలో చేరడానికి, ఫోటో, గుర్తింపు, లొకేషన్ ఇవ్వడానికి వారు ఒప్పుకున్నారు.';

  @override
  String get consentRequired => 'ముందు వారిని అడిగి, బాక్స్ టిక్ చేయండి.';

  @override
  String get submitReferral => 'పంపండి';

  @override
  String referDone(String name, String amount) {
    return 'ధన్యవాదాలు! నిర్ధారణ కోసం $name కు కాల్ చేస్తాం. వారి మొదటి కార్యక్రమం పూర్తయిన తర్వాత మీకు $amount వస్తుంది.';
  }

  @override
  String referDoneNoReward(String name) {
    return 'ధన్యవాదాలు! నిర్ధారణ కోసం $name కు కాల్ చేస్తాం.';
  }

  @override
  String get registerAnother => 'మరొకరిని నమోదు చేయండి';

  @override
  String get myReferrals => 'మీరు నమోదు చేసినవారు';

  @override
  String refSummary(String earned, String paid) {
    return 'సంపాదించింది $earned · చెల్లించింది $paid';
  }

  @override
  String get refWaitingApproval => 'ఆమోదం కోసం వేచి ఉంది';

  @override
  String get refWaitingBooking => 'ఆమోదించారు · మొదటి బుకింగ్ తర్వాత బహుమతి';

  @override
  String refEarned(String amount) {
    return '$amount సంపాదించారు · చెల్లించాలి';
  }

  @override
  String refPaid(String amount) {
    return '$amount చెల్లించాం';
  }

  @override
  String get refCancelled => 'బహుమతి లేదు';

  @override
  String get refApproved => 'ఆమోదించారు';

  @override
  String get upiTitle => 'బహుమతి కోసం UPI ID';

  @override
  String get upiNotSet => 'బహుమతి పంపడానికి మీ UPI ID ఇవ్వండి.';

  @override
  String get upiSaved => 'UPI ID సేవ్ అయింది.';

  @override
  String get upiInvalid => 'name@okaxis లాంటి UPI ID ఇవ్వండి.';

  @override
  String get locationTitle => 'లొకేషన్';

  @override
  String get locationNoteSelf =>
      'మీ ఇంటి వద్ద ఫోన్ GPS నుండి తీసుకుంటాం. శుభకార్యం సిబ్బంది మాత్రమే చూడగలరు.';

  @override
  String get locationNoteRefer =>
      'వారి ఇంటి వద్ద నిలబడి లొకేషన్ తీసుకోండి. శుభకార్యం సిబ్బంది మాత్రమే చూడగలరు.';

  @override
  String get takeLocation => 'ఇక్కడి లొకేషన్ తీసుకోండి';

  @override
  String get retakeLocation => 'మళ్ళీ తీసుకోండి';

  @override
  String get gettingLocation => 'లొకేషన్ తీసుకుంటున్నాం…';

  @override
  String locationSaved(int metres) {
    return 'లొకేషన్ తీసుకున్నాం · ±$metres మీ';
  }

  @override
  String locationRough(int metres) {
    return 'లొకేషన్ సరిగ్గా లేదు (±$metres మీ). బయటకు వెళ్ళి మళ్ళీ ప్రయత్నించండి.';
  }

  @override
  String get locationRequired => 'లొకేషన్ తీసుకోండి.';

  @override
  String get locServiceOff => 'లొకేషన్ (GPS) ఆన్ చేసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get locDenied => 'కొనసాగడానికి లొకేషన్ అనుమతి ఇవ్వండి.';

  @override
  String get locDeniedForever =>
      'ఈ యాప్‌కు లొకేషన్ బ్లాక్ అయింది. ఫోన్ సెట్టింగ్స్‌లో అనుమతి ఇవ్వండి.';

  @override
  String get locFailed =>
      'లొకేషన్ రాలేదు. బయట లేదా కిటికీ దగ్గరకు వెళ్ళి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get locMocked =>
      'మీ ఫోన్ నకిలీ లొకేషన్ యాప్ వాడుతోంది. దాన్ని ఆపి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get openMap => 'మ్యాప్ తెరవండి';

  @override
  String get addLocationNote => 'మీ లొకేషన్ ఇవ్వండి. ఆమోదానికి ఇది అవసరం.';

  @override
  String get noAppChip => 'యాప్ ఇంకా లేదు';

  @override
  String addedByLine(String name, String amount) {
    return '$name నమోదు చేశారు · బహుమతి $amount';
  }

  @override
  String addedByNoReward(String name) {
    return '$name నమోదు చేశారు';
  }

  @override
  String get callProvider => 'కాల్';

  @override
  String distanceLine(String km, int metres) {
    return 'కడప కేంద్రం నుండి $km కి.మీ · ±$metres మీ';
  }

  @override
  String get flagNoLocation => 'లొకేషన్ ఇంకా లేదు';

  @override
  String get flagMocked => 'ఫోన్‌లో నకిలీ GPS యాప్ కనిపించింది';

  @override
  String flagFar(String km) {
    return 'కడపకు దూరం ($km కి.మీ)';
  }

  @override
  String flagNear(String name, int metres) {
    return '$name $metres మీ దూరంలో నమోదయ్యారు';
  }

  @override
  String get flagNoCall => 'ఇంకా కాల్ చేయలేదు';

  @override
  String callFirstTitle(String name) {
    return 'ముందు $name కు కాల్ చేయండి';
  }

  @override
  String get callFirstBody =>
      'వీరిని వేరొకరు నమోదు చేశారు. కాల్ చేసి, వారు ఒప్పుకున్నారో, వివరాలు సరైనవో చూడండి.';

  @override
  String get calledAgreed => 'కాల్ చేశాను, ఒప్పుకున్నారు';

  @override
  String get answerForNoApp => 'యాప్ లేని సేవాదారుల తరపున జవాబు';

  @override
  String get answerForNoAppNote =>
      'సేవాదారుకి కాల్ చేసి, వారి తరపున అంగీకరించండి లేదా తిరస్కరించండి.';

  @override
  String get referralsTab => 'రెఫరల్స్';

  @override
  String get toPay => 'చెల్లించాలి';

  @override
  String get paidTotal => 'చెల్లించాం';

  @override
  String get waitingCount => 'కార్యక్రమం పూర్తి కోసం వేచి';

  @override
  String get rwPending => 'వేచి ఉంది';

  @override
  String get rwEarned => 'చెల్లించాలి';

  @override
  String get rwPaid => 'చెల్లించాం';

  @override
  String get rwCancelled => 'రద్దు';

  @override
  String rewardFor(String name) {
    return 'నమోదు చేసినవారు: $name';
  }

  @override
  String get noUpi => 'UPI ID ఇంకా లేదు';

  @override
  String get markPaid => 'చెల్లించినట్లు గుర్తించండి';

  @override
  String get paidNoteLabel => 'UPI రిఫరెన్స్ (ఐచ్ఛికం)';

  @override
  String get cancelReward => 'బహుమతి రద్దు';

  @override
  String get cancelReasonLabel => 'కారణం';

  @override
  String get markedPaid => 'చెల్లించినట్లు గుర్తించాం.';

  @override
  String get rewardCancelled => 'బహుమతి రద్దు అయింది.';

  @override
  String get noReferrals => 'ఇంకా రెఫరల్స్ లేవు.';

  @override
  String get rRewardPoojari => 'పూజారిని నమోదు చేసినందుకు బహుమతి';

  @override
  String get rRewardChef => 'వంటవారిని నమోదు చేసినందుకు బహుమతి';

  @override
  String get rRewardHelp =>
      'వారి మొదటి కార్యక్రమం పూర్తయిన తర్వాత. 0 = ఆపివేయి.';

  @override
  String get msgOwnNumber =>
      'ఇది మీ సొంత నంబర్. మిమ్మల్ని మీరు చేర్చుకోవడానికి \"పూజారి లేదా వంటవారిగా నమోదు\" వాడండి.';

  @override
  String get msgNumberTaken => 'ఈ నంబర్ ఇప్పటికే నమోదైంది.';

  @override
  String get msgTenPerDay => 'రోజుకు 10 మంది వరకు నమోదు చేయగలరు.';

  @override
  String get msgLocationIndia =>
      'లొకేషన్ భారతదేశంలో ఉండాలి. లొకేషన్ ఆన్ చేసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get msgNeedPhoto => 'ఆమోదానికి ఫోటో అవసరం.';

  @override
  String get msgNeedId => 'ఆమోదానికి గుర్తింపు పత్రం అవసరం.';

  @override
  String get msgNeedLocation => 'ఆమోదానికి లొకేషన్ అవసరం.';

  @override
  String get msgCallFirst =>
      'ఆమోదించే ముందు సేవాదారుకి కాల్ చేసి నిర్ధారించండి.';

  @override
  String get msgOnlyEarnedPaid =>
      'సంపాదించిన బహుమతులనే చెల్లించినట్లు గుర్తించవచ్చు.';

  @override
  String get msgCannotCancelReward => 'ఈ బహుమతిని రద్దు చేయలేం.';

  @override
  String get msgNeedsApp => 'అత్యవసర సేవకు సేవాదారు యాప్ వాడాలి.';

  @override
  String get msgEnterName => 'పేరు ఇవ్వండి.';

  @override
  String get msgEnterFee => 'ఆశించే ధర ఇవ్వండి.';

  @override
  String get msgAddPhoto => 'ఫోటో ఇవ్వండి.';

  @override
  String get msgUploadId => 'గుర్తింపు పత్రం అప్‌లోడ్ చేయండి.';

  @override
  String get bookChefTitle => 'వంటవారిని బుక్ చేయండి';

  @override
  String get bookChefSub =>
      'మెనూ ఎంచుకోండి, కొటేషన్లు పొందండి, ఒకరిని ఎంచుకోండి.';

  @override
  String get notificationsTitle => 'సందేశాలు';

  @override
  String get noNotifications => 'ఇంకా సందేశాలు లేవు.';

  @override
  String get dakshinaFromLabel => 'దక్షిణ నుండి';

  @override
  String get getQuotes => 'కొటేషన్';

  @override
  String upToPlates(int count) {
    return '$count ప్లేట్ల వరకు';
  }

  @override
  String get seniorPoojari => 'సీనియర్ పూజారి';

  @override
  String yearsExperience(int count) {
    return '$count సంవత్సరాల అనుభవం';
  }

  @override
  String ratingReviews(String rating, int reviews, int done) {
    return '★ $rating ($reviews సమీక్షలు) · $done కార్యక్రమాలు';
  }

  @override
  String functionsDone(int count) {
    return '$count కార్యక్రమాలు పూర్తి';
  }

  @override
  String get foodSatvik => 'శుద్ధ సాత్విక';

  @override
  String get foodVeg => 'శాకాహారం';

  @override
  String get foodNonveg => 'మాంసాహారం';

  @override
  String get foodSatvikHelp =>
      'ఉల్లి, వెల్లుల్లి లేకుండా. సాత్విక వంటకాలు, శుద్ధ సాత్విక వంటవారు మాత్రమే.';

  @override
  String get foodVegHelp => 'శాకాహార వంటకాలు, సాత్వికతో సహా.';

  @override
  String get foodNonvegHelp => 'శాకాహారం, మాంసాహారం వంటకాలు.';

  @override
  String get poojasAndDakshina => 'పూజలు మరియు దక్షిణ';

  @override
  String muhurthamDakshinaLine(String price) {
    return 'ముహూర్తం రోజు: $price';
  }

  @override
  String get noPoojasYet => 'దక్షిణ ఇంకా పెట్టలేదు.';

  @override
  String get choosePooja => 'పూజ ఎంచుకోండి';

  @override
  String get chooseDateTime => 'తేదీ, సమయం ఎంచుకోండి';

  @override
  String dakshinaForDay(String pooja) {
    return '$pooja కి దక్షిణ';
  }

  @override
  String get muhurthamDayNote =>
      'ఈ తేదీ ముహూర్తం రోజు, ముహూర్తం దక్షిణ వర్తిస్తుంది.';

  @override
  String get bookPoojari => 'పూజారిని బుక్ చేయండి';

  @override
  String get booking => 'బుక్ చేస్తున్నాం…';

  @override
  String poojariBooked(String name) {
    return 'బుక్ అయింది. ఈ సమయం మీకోసం ఉంచాం; $name ఖాయం చేస్తారు, మీకు సందేశం వస్తుంది.';
  }

  @override
  String get timeTakenWarn =>
      'ఈ సమయానికి దగ్గరలో పూజారి బుక్ అయ్యారు. వేరే సమయం ఎంచుకోండి.';

  @override
  String get unavailableHint => 'బూడిద రంగు తేదీల్లో పూజారి అందుబాటులో లేరు.';

  @override
  String get firstComeNote => 'ముందు వచ్చినవారికి ముందు. దక్షిణ అందరికీ ఒకటే.';

  @override
  String get needCookTitle => 'ఈ కార్యక్రమానికి వంటవారు కావాలా?';

  @override
  String get needCookSub =>
      'తేదీ, సమయం, ప్రాంతం మేమే నింపుతాం. మొదట శుద్ధ సాత్విక ఆహారం.';

  @override
  String get needCookBtn => 'వంటవారిని చూడండి';

  @override
  String get reviewsTitle => 'సమీక్షలు';

  @override
  String get noReviews => 'ఇంకా సమీక్షలు లేవు.';

  @override
  String get cooksLabel => 'వండేవి';

  @override
  String get menuTitle => 'మెనూ';

  @override
  String menuCount(int count) {
    return '$count వంటకాలు';
  }

  @override
  String get workPhotosTitle => 'పని ఫోటోలు';

  @override
  String get askQuotes => 'కొటేషన్ అడగండి';

  @override
  String emergencyRateLine(String price) {
    return 'అత్యవసర ధర: ప్లేట్‌కు $price';
  }

  @override
  String get stepFood => 'ఆహార రకం';

  @override
  String get stepMenu => 'మెనూ';

  @override
  String get stepDetails => 'వివరాలు';

  @override
  String get stepChefs => 'వంటవారు';

  @override
  String stepOf(int step, String name) {
    return 'దశ $step/4 · $name';
  }

  @override
  String get next => 'తర్వాత';

  @override
  String get back => 'వెనక్కి';

  @override
  String get searchItems => 'వంటకాలు వెతకండి';

  @override
  String selectedItems(int count) {
    return 'ఎంచుకున్న వంటకాలు ($count)';
  }

  @override
  String get noneSelected =>
      'ఇంకా ఏమీ ఎంచుకోలేదు. కావలసిన వంటకాలు టిక్ చేయండి.';

  @override
  String get addCustomItem => 'జాబితాలో లేదా? చేర్చండి';

  @override
  String get customItemHint => 'వంటకం పేరు';

  @override
  String get add => 'చేర్చండి';

  @override
  String get customTag => 'మీ వంటకం';

  @override
  String get customItemsNote =>
      'మీరు చేర్చిన వంటకాలు కూడా వంటవారికి వెళ్తాయి, వాటికీ కొటేషన్ ఇస్తారు.';

  @override
  String get noItemsFound => 'వంటకాలు దొరకలేదు.';

  @override
  String get platesLabel => 'ప్లేట్ల సంఖ్య';

  @override
  String get functionTypeLabel => 'కార్యక్రమం';

  @override
  String get functionHint => 'గృహప్రవేశం, పెళ్ళి, పుట్టినరోజు…';

  @override
  String eventAtLabel(String when) {
    return 'తేదీ, సమయం: $when';
  }

  @override
  String get satvikExtras => 'సాత్విక ప్రత్యేకతలు';

  @override
  String get madiLabel => 'మడి వంట (స్నానం చేసి, మడి బట్టలతో)';

  @override
  String get naivedyamLabel => 'వడ్డించే ముందు దేవునికి నైవేద్యం';

  @override
  String get deadlineLabel => 'కొటేషన్లకు సమయం';

  @override
  String hoursCount(int count) {
    return '$count గంటలు';
  }

  @override
  String get findingChefs => 'వంటవారిని వెతుకుతున్నాం…';

  @override
  String matchingChefsTitle(int count) {
    return 'అన్ని $count వంటకాలు చేసే వంటవారు';
  }

  @override
  String matchingNote(int plates) {
    return 'మీ తేదీన ఖాళీగా ఉన్నారు, $plates ప్లేట్లు చేయగలరు, మీ ఆహార రకం వండుతారు.';
  }

  @override
  String get noFullMatch => 'అన్ని వంటకాలు చేసేవారు లేరు. దగ్గరగా ఉన్నవారు:';

  @override
  String get noChefsAtAll =>
      'ఈ తేదీకి, ఇన్ని ప్లేట్లకు ఎవరూ ఖాళీగా లేరు. వేరే తేదీ లేదా తక్కువ ప్లేట్లు ప్రయత్నించండి.';

  @override
  String canMakeXofY(int x, int y) {
    return '$y లో $x వంటకాలు చేయగలరు';
  }

  @override
  String missingItems(String items) {
    return 'లేనివి: $items';
  }

  @override
  String get sendToAll => 'సరిపోయే అందరికీ పంపండి';

  @override
  String sendRequest(int count) {
    return 'అభ్యర్థన పంపండి ($count)';
  }

  @override
  String requestSentChefs(int count, int hours) {
    return '$count మంది వంటవారికి పంపాం. $hours గంటల్లో కొటేషన్లు వస్తాయి.';
  }

  @override
  String get quotesSealedNote =>
      'ప్రతి వంటవారికి వారి కొటేషన్ మాత్రమే కనిపిస్తుంది. మీకు అన్నీ కనిపిస్తాయి.';

  @override
  String get crDetailTitle => 'వంట అభ్యర్థన';

  @override
  String platesCount(int count) {
    return '$count ప్లేట్లు';
  }

  @override
  String quotesClose(String when) {
    return 'కొటేషన్లు $when కి ముగుస్తాయి';
  }

  @override
  String get quotesClosed => 'కొటేషన్ల సమయం ముగిసింది';

  @override
  String quotesTitle(int count) {
    return 'కొటేషన్లు ($count)';
  }

  @override
  String get sortPrice => 'ధర';

  @override
  String get sortRating => 'రేటింగ్';

  @override
  String get sortDone => 'కార్యక్రమాలు';

  @override
  String perPlate(String price) {
    return 'ప్లేట్‌కు $price';
  }

  @override
  String totalPrice(String price) {
    return 'మొత్తం $price';
  }

  @override
  String get incGroceries => 'సరుకులు';

  @override
  String get incVessels => 'పాత్రలు';

  @override
  String get incStaff => 'వడ్డించేవారు';

  @override
  String get incCleaning => 'శుభ్రం';

  @override
  String get incLeaves => 'అరిటాకులు / ప్లేట్లు';

  @override
  String get cookingOnly => 'వంట మాత్రమే';

  @override
  String get noQuotesYet => 'ఇంకా కొటేషన్లు రాలేదు. వంటవారికి తెలియజేశాం.';

  @override
  String waitingChefs(int count) {
    return '$count మంది ఇంకా ఇవ్వలేదు';
  }

  @override
  String declinedChefs(int count) {
    return '$count మంది నిరాకరించారు';
  }

  @override
  String get selectChef => 'ఎంచుకోండి';

  @override
  String confirmChefQ(String name, String total) {
    return '$name ను $total కు బుక్ చేయాలా?';
  }

  @override
  String get confirmChefBody =>
      'మిగతా వంటవారికి ఈసారి ఎంపిక కాలేదని తెలియజేస్తాం.';

  @override
  String get confirmBtn => 'ఖాయం చేయండి';

  @override
  String chefBookedMsg(String name) {
    return 'బుక్ అయింది. $name కి తెలియజేశాం.';
  }

  @override
  String get extendDeadline => 'గడువు పొడిగించండి (ఒక్కసారి)';

  @override
  String get deadlineExtendedMsg => 'గడువు పొడిగించాం. వంటవారికి తెలియజేశాం.';

  @override
  String get cancelChefRequestQ => 'ఈ వంట అభ్యర్థన రద్దు చేయాలా?';

  @override
  String bookedChef(String name) {
    return 'బుక్ అయింది: $name';
  }

  @override
  String get crOpen => 'కొటేషన్ల కోసం';

  @override
  String get crBooked => 'బుక్ అయింది';

  @override
  String get crCancelled => 'రద్దయింది';

  @override
  String get crExpired => 'ఎవరినీ ఎంచుకోలేదు';

  @override
  String quotesCount(int count) {
    return '$count కొటేషన్లు';
  }

  @override
  String get cookingRequests => 'వంట అభ్యర్థనలు';

  @override
  String get noCookingRequests => 'వంట అభ్యర్థనలు లేవు.';

  @override
  String itemsTitle(int count) {
    return 'వంటకాలు ($count)';
  }

  @override
  String satvikExtrasLine(String madi, String naivedyam) {
    return 'మడి: $madi · ముందు నైవేద్యం: $naivedyam';
  }

  @override
  String get yes => 'అవును';

  @override
  String get no => 'కాదు';

  @override
  String get chefInboxTitle => 'మీకు వచ్చిన వంట అభ్యర్థనలు';

  @override
  String get noChefInbox => 'ఇంకా వంట అభ్యర్థనలు లేవు.';

  @override
  String get invInvited => 'కొటేషన్ ఇవ్వండి';

  @override
  String get invQuoted => 'కొటేషన్ ఇచ్చారు';

  @override
  String get invDeclined => 'నిరాకరించారు';

  @override
  String get invSelected => 'మీరు బుక్ అయ్యారు';

  @override
  String get invNotSelected => 'ఈసారి ఎంపిక కాలేదు';

  @override
  String get quoteTitle => 'మీ కొటేషన్';

  @override
  String get pricePerPlateLabel => 'ప్లేట్‌కు మీ ధర';

  @override
  String minPerPlateHelp(String price, String food) {
    return '$food కు ప్లేట్‌కు కనీసం $price';
  }

  @override
  String totalAuto(int plates, String per, String total) {
    return '$plates ప్లేట్లు × $per = $total';
  }

  @override
  String get quoteIncludesQ => 'మీ ధరలో ఉన్నవి';

  @override
  String get quoteNote => 'కుటుంబానికి సందేశం (ఐచ్ఛికం)';

  @override
  String get sendQuote => 'కొటేషన్ పంపండి';

  @override
  String get updateQuote => 'కొటేషన్ మార్చండి';

  @override
  String get quoteSent => 'కొటేషన్ పంపాం. కుటుంబానికి మాత్రమే కనిపిస్తుంది.';

  @override
  String get declineRequestQ => 'ఈ అభ్యర్థన నిరాకరించాలా?';

  @override
  String get declinedRequestMsg => 'నిరాకరించారు.';

  @override
  String get quoteSealedChef =>
      'మీ కొటేషన్ రహస్యం: ఇతరులకు మీ ధర కనిపించదు, మీకు వారిది కనిపించదు.';

  @override
  String get familyNotes => 'కుటుంబం సూచనలు';

  @override
  String get quoteForNoApp => 'యాప్ లేని వంటవారి తరఫున కొటేషన్';

  @override
  String get quoteForNoAppNote =>
      'వంటవారికి కాల్ చేసి, మెనూ చెప్పి, వారి ప్లేట్ ధర ఇక్కడ ఇవ్వండి.';

  @override
  String quoteForName(String name) {
    return '$name తరఫున కొటేషన్';
  }

  @override
  String dakshinaCount(int count) {
    return '$count పూజలకు దక్షిణ పెట్టారు';
  }

  @override
  String get dakshinaLabel => 'దక్షిణ';

  @override
  String get muhurthamDakshinaLabel => 'ముహూర్తం రోజు దక్షిణ (ఐచ్ఛికం)';

  @override
  String get muhurthamDakshinaHelp =>
      'రద్దీ ముహూర్తం రోజులకు. సాధారణ దక్షిణ కంటే తక్కువ కాకూడదు.';

  @override
  String get dakshinaFamilyNote =>
      'ప్రతి పూజకు కుటుంబాలకు ఒకే దక్షిణ కనిపిస్తుంది. మీరు గుర్తించిన రోజుల్లో మీ ముహూర్తం దక్షిణ వర్తిస్తుంది. వీటిని మీరు మాత్రమే మార్చగలరు.';

  @override
  String get iPerformThis => 'ఈ పూజ చేస్తాను';

  @override
  String get savedShort => 'సేవ్ అయింది.';

  @override
  String get unavailableDates => 'అందుబాటులో లేని తేదీలు';

  @override
  String get addDate => 'తేదీ చేర్చండి';

  @override
  String get unavailableNote => 'ఈ తేదీల్లో కుటుంబాలు మిమ్మల్ని బుక్ చేయలేరు.';

  @override
  String get noneYet => 'ఇంకా లేవు.';

  @override
  String get myMenu => 'నా మెనూ, ప్లేట్లు';

  @override
  String menuSummary(int count, int plates) {
    return 'మీ మెనూలో $count వంటకాలు · $plates ప్లేట్ల వరకు';
  }

  @override
  String menuSummaryNoPlates(int count) {
    return 'మీ మెనూలో $count వంటకాలు · అభ్యర్థనలు రావాలంటే గరిష్ట ప్లేట్లు పెట్టండి';
  }

  @override
  String get maxPlatesLabel => 'మీరు వండగల గరిష్ట ప్లేట్లు';

  @override
  String get foodTypesLabel => 'మీరు వండే ఆహారం';

  @override
  String get satvikReviewNote =>
      'శుద్ధ సాత్విక ఆన్ చేస్తే మీ వివరాలు మళ్ళీ పరిశీలిస్తాం.';

  @override
  String get emergencyRateLabel => 'అత్యవసర ధర ప్లేట్‌కు (ఐచ్ఛికం)';

  @override
  String get tickItems => 'మీరు వండే వంటకాలు టిక్ చేయండి';

  @override
  String get workPhotos => 'నా పని ఫోటోలు';

  @override
  String get addPhoto => 'ఫోటో చేర్చండి';

  @override
  String photosCount(int count) {
    return '12 లో $count ఫోటోలు';
  }

  @override
  String get removePhotoQ => 'ఈ ఫోటో తీసివేయాలా?';

  @override
  String get remove => 'తీసివేయండి';

  @override
  String get experienceLabel => 'అనుభవం (సంవత్సరాలు)';

  @override
  String get usualPerPlate => 'సాధారణంగా ప్లేట్‌కు ధర';

  @override
  String poojaLine(String pooja, String price) {
    return '$pooja · దక్షిణ $price';
  }

  @override
  String extraDakshinaGot(String price) {
    return 'అదనపు దక్షిణ $price';
  }

  @override
  String get editListingFor => 'దక్షిణ, తేదీలు, మెనూ';

  @override
  String get giveExtraDakshina => 'అదనపు దక్షిణ ఇవ్వండి';

  @override
  String get extraDakshinaHelp =>
      'ఐచ్ఛికం. మీకు, పూజారికి మాత్రమే కనిపిస్తుంది. ఇతరులకు చూపించం, ర్యాంకింగ్‌కు వాడం.';

  @override
  String get extraDakshinaThanks => 'ధన్యవాదాలు. పూజారికి తెలియజేశాం.';

  @override
  String get amountLabel => 'మొత్తం';

  @override
  String get rate => 'రేటింగ్ ఇవ్వండి';

  @override
  String rateTitle(String name) {
    return '$name కు రేటింగ్';
  }

  @override
  String get reviewComment => 'అభిప్రాయం (ఐచ్ఛికం)';

  @override
  String get reviewThanks => 'మీ సమీక్షకు ధన్యవాదాలు.';

  @override
  String get rated => 'రేటింగ్ ఇచ్చారు';

  @override
  String dakshinaAmount(String price) {
    return 'దక్షిణ $price';
  }

  @override
  String get viewRequest => 'చూడండి';

  @override
  String readyNowPlate(int count, String price) {
    return '$count మంది సిద్ధం · ప్లేట్‌కు $price నుండి';
  }

  @override
  String get setEmergencyRateFirst =>
      'అత్యవసర అభ్యర్థనలు అంగీకరించడానికి \"నా మెనూ, ప్లేట్లు\" లో అత్యవసర ధర పెట్టండి.';

  @override
  String get menuTab => 'మెనూ';

  @override
  String get addCategory => 'విభాగం చేర్చండి';

  @override
  String get addItem => 'వంటకం చేర్చండి';

  @override
  String get editItem => 'వంటకం మార్చండి';

  @override
  String get editCategory => 'విభాగం మార్చండి';

  @override
  String get nameEnLabel => 'ఆంగ్ల అక్షరాల్లో పేరు';

  @override
  String get nameEnHelp => 'తెలుగు పేరునే ఆంగ్ల అక్షరాల్లో, ఉదా. \"Vadalu\".';

  @override
  String get nameTeLabel => 'తెలుగులో పేరు';

  @override
  String get categoryLabel => 'విభాగం';

  @override
  String get activeLabel => 'కుటుంబాలకు, వంటవారికి కనిపిస్తుంది';

  @override
  String get hiddenChip => 'దాచబడింది';

  @override
  String get muhurthamDaysTitle => 'ముహూర్తం రోజులు';

  @override
  String get muhurthamDaysNote =>
      'ఈ రోజుల్లో పూజారుల ముహూర్తం దక్షిణ వర్తిస్తుంది.';

  @override
  String get rPoojariCommission => 'దక్షిణపై కమీషన్';

  @override
  String get rPoojariCommissionHelp =>
      '0 = పూజారి బుకింగ్‌లు ఉచితం. అదనపు దక్షిణపై ఎప్పుడూ తీసుకోం.';

  @override
  String get rMinVeg => 'ప్లేట్‌కు కనీసం · శాకాహారం';

  @override
  String get rMinNonveg => 'ప్లేట్‌కు కనీసం · మాంసాహారం';

  @override
  String get rMinSatvik => 'ప్లేట్‌కు కనీసం · శుద్ధ సాత్విక';

  @override
  String get rMinHelp => 'దీనికంటే తక్కువ కొటేషన్లు అంగీకరించం.';

  @override
  String samplePoojari(String total, String mine, String theirs) {
    return '$total దక్షిణ → మీకు $mine, పూజారికి $theirs.';
  }

  @override
  String sampleChef(String total, String mine, String theirs) {
    return '$total వంట బుకింగ్ → మీకు $mine, వంటవారికి $theirs.';
  }

  @override
  String get fromChefs => 'వంటవారి బుకింగ్‌ల నుండి';

  @override
  String get srcChef => 'వంటవారు';

  @override
  String nBookingNew(String pooja, String when) {
    return 'కొత్త బుకింగ్: $when న $pooja';
  }

  @override
  String nBookingConfirmed(String name, String when) {
    return '$name మీ $when బుకింగ్ ఖాయం చేశారు';
  }

  @override
  String nBookingDeclined(String name, String when) {
    return '$name $when న రాలేరు. వేరొకరిని బుక్ చేయండి.';
  }

  @override
  String nExtraDakshina(String price) {
    return 'ఒక కుటుంబం మీకు $price అదనపు దక్షిణ ఇచ్చారు';
  }

  @override
  String nChefRequestNew(String function, int plates, String when) {
    return 'కొత్త వంట అభ్యర్థన: $function, $plates ప్లేట్లు, $when';
  }

  @override
  String nQuoteReceived(String name, String function) {
    return '$function కి $name కొటేషన్ పంపారు';
  }

  @override
  String nDeadlineExtended(String function, String when) {
    return '$function కొటేషన్లు ఇప్పుడు $when కి ముగుస్తాయి';
  }

  @override
  String nChefSelected(String function, String when, String price) {
    return 'మీరు బుక్ అయ్యారు: $when న $function, మొత్తం $price';
  }

  @override
  String nChefNotSelected(String function) {
    return 'ఈసారి ఎంపిక కాలేదు: $function';
  }

  @override
  String nChefRequestCancelled(String function) {
    return 'కుటుంబం రద్దు చేసింది: $function';
  }

  @override
  String nEmergencyAccepted(String name, String price) {
    return '$name మీ అత్యవసర అభ్యర్థన అంగీకరించారు · $price';
  }

  @override
  String get msgChefsViaRequest => 'వంటవారిని వంట అభ్యర్థన ద్వారా బుక్ చేయాలి.';

  @override
  String get msgNoSuchPooja => 'ఈ పూజారి ఈ పూజ చేయరు.';

  @override
  String get msgPoojariUnavailable => 'ఈ తేదీన పూజారి అందుబాటులో లేరు.';

  @override
  String msgMinPlate(String price) {
    return 'ఈ ఆహార రకానికి ప్లేట్‌కు కనీసం $price. కనీసం అంత కొటేషన్ ఇవ్వండి.';
  }

  @override
  String get msgDeadlinePassed => 'కొటేషన్ గడువు ముగిసింది.';

  @override
  String get msgNotInvited => 'ఈ అభ్యర్థనకు మిమ్మల్ని అడగలేదు.';

  @override
  String get msgRequestClosed => 'ఈ అభ్యర్థన ముగిసింది.';

  @override
  String get msgOnlySatvik =>
      'శుద్ధ సాత్విక వంటవారు మాత్రమే ఈ అభ్యర్థనకు కొటేషన్ ఇవ్వగలరు.';

  @override
  String get msgExtendOnce => 'గడువు ఒక్కసారి మాత్రమే పొడిగించవచ్చు.';

  @override
  String get msgPastFunction => 'గడువు కార్యక్రమం దాటకూడదు.';

  @override
  String get msgPlates => 'ప్లేట్ల సంఖ్య ఇవ్వండి (10 నుండి 10,000).';

  @override
  String get msgFunctionType => 'కార్యక్రమం ఏమిటో ఇవ్వండి.';

  @override
  String get msgDeadlineBeforeFunction =>
      'కొటేషన్ గడువు కార్యక్రమానికి ముందే ముగియాలి. తక్కువ గడువు లేదా తర్వాతి తేదీ ఎంచుకోండి.';

  @override
  String get msgSelectItem => 'కనీసం ఒక వంటకం ఎంచుకోండి.';

  @override
  String get msgItemsFood => 'కొన్ని వంటకాలు ఈ ఆహార రకానికి సరిపోవు.';

  @override
  String get msgSelectChef => 'కనీసం ఒక వంటవారిని ఎంచుకోండి.';

  @override
  String get msgUpTo20 => '20 మంది వరకు ఎంచుకోండి.';

  @override
  String get msgChefsNotFree =>
      'ఎంచుకున్న కొందరు వంటవారు ఈ అభ్యర్థనకు అందుబాటులో లేరు.';

  @override
  String get msgChefNoLongerFree =>
      'ఈ వంటవారు ఆ తేదీన ఇప్పుడు ఖాళీగా లేరు. వేరే కొటేషన్ ఎంచుకోండి.';

  @override
  String get msgFiveRequests =>
      'మీకు ఇప్పటికే 5 వంట అభ్యర్థనలు తెరిచి ఉన్నాయి.';

  @override
  String get msgRateAfter => 'కార్యక్రమం తర్వాత రేటింగ్ ఇవ్వవచ్చు.';

  @override
  String get msgTwelvePhotos => '12 ఫోటోల వరకు చేర్చవచ్చు.';

  @override
  String get msgAmountMax => '₹1,00,000 వరకు మొత్తం ఇవ్వండి.';

  @override
  String get msgMuhurthamLow =>
      'ముహూర్తం దక్షిణ సాధారణ దక్షిణ కంటే తక్కువ కాకూడదు.';

  @override
  String get msgMorePlates => 'ఇది మీ గరిష్ట ప్లేట్ల కంటే ఎక్కువ.';

  @override
  String get msgSetRate => 'ముందుగా అత్యవసర ధర ప్లేట్‌కు పెట్టండి.';

  @override
  String get msgYouDeclined => 'మీరు ఈ అభ్యర్థన నిరాకరించారు.';

  @override
  String get msgBiddingEnded =>
      'వేలం ముగిసింది. స్థిర దక్షిణతో బుక్ చేయండి, లేదా వంటవారిని కొటేషన్ అడగండి.';

  @override
  String get callShubhakaryam => 'శుభకార్యంకు కాల్ చేయండి';

  @override
  String get poojariCallNote =>
      'మేము మిమ్మల్ని పూజారితో కలుపుతాం. ఆయన స్పందించకపోతే మాకు కాల్ చేయండి, ఆయన నంబర్ ఇస్తాం.';

  @override
  String get chefCallNote =>
      'వంట గురించి ఏదైనా ఉంటే మాకు కాల్ చేయండి. మీ తరఫున మేము వంటవారితో మాట్లాడతాం.';

  @override
  String get markFunctionDone => 'కార్యక్రమం పూర్తయింది';

  @override
  String get functionDoneThanks => 'పూర్తయినట్లు గుర్తించాం. ధన్యవాదాలు!';

  @override
  String get chefSideCallNote =>
      'చిరునామా, కుటుంబం అవసరాలు శుభకార్యం మీకు తెలుపుతుంది. ఏదైనా ఉంటే మాకు కాల్ చేయండి.';

  @override
  String commissionLine(int percent, String amount, String payout) {
    return 'మా కమీషన్: ప్రతి 100 ప్లేట్లకు $percent ప్లేట్లు ($amount). మీకు $payout వస్తుంది.';
  }

  @override
  String get noContactHelp =>
      'ఫోన్ నంబర్లు, ఈమెయిల్, లింకులు వద్దు. శుభకార్యం మిమ్మల్ని కలుపుతుంది.';

  @override
  String get confirmedChef => 'ఖాయమైంది. వివరాలు శుభకార్యం మీకు తెలుపుతుంది.';

  @override
  String get noEmergencyDakshina => 'అత్యవసర దక్షిణ ఇంకా పెట్టలేదు.';

  @override
  String emergencyDakshinaLine(String price) {
    return 'మీ అత్యవసర దక్షిణ: $price';
  }

  @override
  String get setEmergencyDakshinaFirst =>
      'అత్యవసర అభ్యర్థనలు అంగీకరించడానికి \"నా దక్షిణ\" లో అత్యవసర దక్షిణ పెట్టండి.';

  @override
  String get askInboxTitle => 'పూజారి కోసం అడుగుతున్న కుటుంబాలు';

  @override
  String get noAskInbox => 'ఇప్పుడు కుటుంబాల నుండి అభ్యర్థనలు లేవు.';

  @override
  String repliesClose(String time) {
    return '$time లోపు జవాబివ్వండి';
  }

  @override
  String get prInvited => 'కొత్తది';

  @override
  String get prReplied => 'జవాబిచ్చారు';

  @override
  String get prDeclined => 'వద్దన్నారు';

  @override
  String get prSelected => 'బుక్ అయింది';

  @override
  String get prNotSelected => 'ఎంపిక కాలేదు';

  @override
  String get noContactMsg =>
      'ఇక్కడ ఫోన్ నంబర్లు, ఈమెయిల్, లింకులు అనుమతించం. శుభకార్యం మిమ్మల్ని కలుపుతుంది.';

  @override
  String get msgOwnDakshina => 'పూజారి తన దక్షిణ తానే పెడతారు.';

  @override
  String get msgNeedPooja => 'ఆమోదానికి కనీసం ఒక పూజ, దాని దక్షిణ ఉండాలి.';

  @override
  String get msgSetEmergencyDakshina => 'ముందుగా మీ అత్యవసర దక్షిణ పెట్టండి.';

  @override
  String get msgDoneAfter =>
      'ఖాయమైన బుకింగ్‌ను కార్యక్రమం తర్వాతే పూర్తయినట్లు గుర్తించవచ్చు.';

  @override
  String get msgUseEmergency => '12 గంటల్లోపు కార్యక్రమానికి అత్యవసరం వాడండి.';

  @override
  String get msgWithinYear => 'ఒక సంవత్సరం లోపు తేదీ ఎంచుకోండి.';

  @override
  String get msgNotes500 => 'గమనికలు 500 అక్షరాల వరకు.';

  @override
  String get msgThreeAsks =>
      'మీకు ఇప్పటికే పూజారులకు 3 అభ్యర్థనలు తెరిచి ఉన్నాయి.';

  @override
  String get msgNoPoojariFree =>
      'ఆ సమయానికి ఈ పూజకు ఏ పూజారీ ఖాళీగా లేరు. వేరే తేదీ చూడండి.';

  @override
  String get msgNotSentToYou => 'ఈ అభ్యర్థన మీకు పంపలేదు.';

  @override
  String get msgReplyEnded => 'జవాబిచ్చే సమయం ముగిసింది.';

  @override
  String get msgDakshinaOnePooja => 'కనీసం ఒక పూజకు దక్షిణ ఇవ్వండి.';

  @override
  String get msgEnterDakshina => 'దక్షిణ ఇవ్వండి.';

  @override
  String get msgPoojariNoLongerFree =>
      'ఈ పూజారి ఆ సమయానికి ఇప్పుడు ఖాళీగా లేరు. వేరే వారిని ఎంచుకోండి.';

  @override
  String nAskNew(String pooja, String time) {
    return 'ఒక కుటుంబం పూజారిని అడుగుతోంది: $pooja, $time. మీ దక్షిణతో జవాబివ్వండి.';
  }

  @override
  String nAskReply(String poojari, String pooja) {
    return '$pooja కి $poojari జవాబిచ్చారు.';
  }

  @override
  String nAskSelected(String pooja, String time, String dakshina) {
    return 'మీరు బుక్ అయ్యారు: $pooja, $time, దక్షిణ $dakshina.';
  }

  @override
  String nAskNotSelected(String pooja) {
    return 'ఈసారి $pooja కి కుటుంబం వేరే పూజారిని ఎంచుకుంది.';
  }

  @override
  String nAskCancelled(String pooja) {
    return '$pooja అభ్యర్థనను కుటుంబం రద్దు చేసింది.';
  }

  @override
  String get tabAsk => 'అడగండి';

  @override
  String get askTitle => 'పూజారులందరినీ అడగండి';

  @override
  String askIntro(int hours) {
    return 'ఎవరిని ఎంచుకోవాలో తెలియదా? పూజ, తేదీ చెప్పండి. ఆ పూజ చేసే ఖాళీగా ఉన్న ప్రతి పూజారి $hours గంటల్లో తన దక్షిణతో జవాబిస్తారు. జవాబులు మీకు మాత్రమే కనిపిస్తాయి. ఎంపిక మీదే.';
  }

  @override
  String get askNewRequest => 'కొత్త అభ్యర్థన';

  @override
  String get askMyRequests => 'నా అభ్యర్థనలు';

  @override
  String get askNoRequests => 'మీరు ఇంకా అడగలేదు.';

  @override
  String askReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count జవాబులు',
      one: '1 జవాబు',
      zero: 'ఇంకా జవాబులు లేవు',
    );
    return '$_temp0';
  }

  @override
  String get askNoMatch =>
      'ఆ సమయానికి ఈ పూజకు ఏ పూజారీ ఖాళీగా లేరు. వేరే తేదీ చూడండి.';

  @override
  String askWillReach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది పూజారులకు మీ అభ్యర్థన వెళ్తుంది.',
      one: '1 పూజారికి మీ అభ్యర్థన వెళ్తుంది.',
    );
    return '$_temp0';
  }

  @override
  String get askSend => 'పూజారులకు పంపండి';

  @override
  String askSent(int count, int hours) {
    return '$count మంది పూజారులకు పంపాం. $hours గంటల్లో జవాబులు వస్తాయి.';
  }

  @override
  String get askNotFound => 'ఈ అభ్యర్థన ఇప్పుడు అందుబాటులో లేదు.';

  @override
  String askRepliesTitle(int count) {
    return 'జవాబులు ($count)';
  }

  @override
  String get askSortDakshina => 'దక్షిణ';

  @override
  String get askSortRating => 'రేటింగ్';

  @override
  String get askOnlyYouSee =>
      'ఈ జవాబులు మీకు మాత్రమే కనిపిస్తాయి. ఒక పూజారి జవాబు మరొకరికి కనిపించదు.';

  @override
  String get askWaiting =>
      'జవాబుల కోసం చూస్తున్నాం. వచ్చినప్పుడు తెలియజేస్తాం.';

  @override
  String get askNoReplies => 'ఈసారి ఏ పూజారీ జవాబివ్వలేదు.';

  @override
  String get askCancelQ => 'పూజారులకు ఈ అభ్యర్థన రద్దు చేయాలా?';

  @override
  String askChooseQ(String name, String dakshina) {
    return '$dakshina కి $name ని బుక్ చేయాలా?';
  }

  @override
  String get askChooseBody =>
      'మిగతా పూజారులకు ఈసారి ఎంపిక కాలేదని తెలియజేస్తాం.';

  @override
  String askBookedMsg(String name) {
    return 'బుక్ అయింది. $name కి తెలియజేశాం.';
  }

  @override
  String get askChooseBtn => 'పూజారిని బుక్ చేయండి';

  @override
  String askSentTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది పూజారులకు పంపాం',
      one: '1 పూజారికి పంపాం',
    );
    return '$_temp0';
  }

  @override
  String askRepliesBy(String time) {
    return '$time లోపు జవాబులు';
  }

  @override
  String get askReplyTimeOver => 'జవాబిచ్చే సమయం ముగిసింది.';

  @override
  String askYouAreBooked(String dakshina) {
    return 'కుటుంబం మిమ్మల్ని బుక్ చేసింది. దక్షిణ $dakshina.';
  }

  @override
  String get askNotSelectedBox => 'ఈసారి కుటుంబం వేరే పూజారిని ఎంచుకుంది.';

  @override
  String get askYouDeclined => 'మీరు ఈ అభ్యర్థన వద్దన్నారు.';

  @override
  String get askFamilyCancelled => 'కుటుంబం ఈ అభ్యర్థన రద్దు చేసింది.';

  @override
  String get askPrivateReply =>
      'మీ దక్షిణతో జవాబివ్వండి. అది కుటుంబానికి మాత్రమే కనిపిస్తుంది; ఇతర పూజారులకు కనిపించదు.';

  @override
  String get askReplySent => 'జవాబు కుటుంబానికి పంపాం.';

  @override
  String get askSendReply => 'జవాబు పంపండి';

  @override
  String get askUpdateReply => 'జవాబు మార్చండి';

  @override
  String get myMuhurthamDays => 'నా ముహూర్తం రోజులు';

  @override
  String get myMuhurthamDaysNote =>
      'మీరు ఇక్కడ గుర్తించిన రోజుల్లో మీ ముహూర్తం దక్షిణ వర్తిస్తుంది.';

  @override
  String get poojariOwnDakshinaNote =>
      'పూజారి తన దక్షిణ, ముహూర్తం రోజులు తానే పెడతారు.';

  @override
  String get emergencyDakshinaTitle => 'అత్యవసర దక్షిణ';

  @override
  String get emergencyDakshinaHelp =>
      '12 గంటల్లోపు అత్యవసర అభ్యర్థనలకు. తీసుకోకపోతే ఖాళీగా ఉంచండి.';

  @override
  String get yourDakshinaTitle => 'ప్రతి పూజకు మీ దక్షిణ';

  @override
  String get theirDakshinaTitle => 'ప్రతి పూజకు వారి దక్షిణ';

  @override
  String get dakshinaRegisterHelp =>
      'చేసే పూజలకు మాత్రమే నింపండి. కుటుంబాలకు ఇదే కనిపిస్తుంది. శుభకార్యం దీన్ని ఎప్పుడూ మార్చదు, కమీషన్ తీసుకోదు.';

  @override
  String get changeDakshinaLater =>
      'మీ దక్షిణ, అత్యవసర దక్షిణ, ముహూర్తం రోజులు నా పని ట్యాబ్ నుండి మార్చండి.';

  @override
  String get rEmergencyChef => 'వంటవారి అత్యవసర బుకింగ్‌లపై కమీషన్';

  @override
  String get rEmergencyChefHelp =>
      'అత్యవసర వంట బుకింగ్‌లకు, ప్రతి 100 ప్లేట్లకు.';

  @override
  String get unitPlatesPer100 => 'ప్లేట్లు / 100';

  @override
  String get poojariNoCommission =>
      'పూజారులు: కమీషన్ లేదు. కుటుంబం పూజారి స్వంత దక్షిణ చెల్లిస్తుంది.';

  @override
  String sampleChefEmergency(String total, String mine, String theirs) {
    return '$total అత్యవసర వంట బుకింగ్ → మీకు $mine, వంటవారికి $theirs.';
  }

  @override
  String get confirmDoneTitle => 'కార్యక్రమం పూర్తయిందా? (రిఫరల్ బహుమతి కోసం)';

  @override
  String get confirmDoneHelp =>
      'కార్యక్రమం పూర్తయిన తర్వాతే రిఫరల్ బహుమతి వస్తుంది. కుటుంబం గుర్తించకపోతే వారికి కాల్ చేసి ఖాయం చేయండి.';

  @override
  String overBudgetDakshinaNote(String price, String budget) {
    return 'మీ అత్యవసర దక్షిణ $price వారి బడ్జెట్ $budget కంటే ఎక్కువ.';
  }

  @override
  String get askOpen => 'జవాబుల కోసం';

  @override
  String get termsTitle => 'నిబంధనలు, షరతులు';

  @override
  String get privacyTitle => 'గోప్యతా విధానం';

  @override
  String get legalInEnglish =>
      'ఈ చట్టపరమైన పాఠం ఆంగ్లంలో ఉంది. తెలుగులో వివరణ కావాలంటే మాకు కాల్ చేయండి.';

  @override
  String get termsGateTitle => 'మొదలుపెట్టే ముందు';

  @override
  String get termsChangedTitle => 'మా నిబంధనలు మారాయి';

  @override
  String get termsGateBody =>
      'దయచేసి మా నిబంధనలు, గోప్యతా విధానం చదవండి. బుకింగ్‌లు ఎలా పనిచేస్తాయి, మీ వివరాలు ఎవరికి కనిపిస్తాయి, ఖాతా ఎలా తొలగించాలి అనేవి అందులో ఉన్నాయి.';

  @override
  String get termsAgreeLabel =>
      'నా వయసు 18 లేదా అంతకంటే ఎక్కువ. నిబంధనలు, షరతులు మరియు గోప్యతా విధానానికి నేను అంగీకరిస్తున్నాను.';

  @override
  String get termsAgreeBtn => 'అంగీకరించి కొనసాగండి';

  @override
  String get loginAgreePrefix => 'కొనసాగడం ద్వారా మీరు మా';

  @override
  String get andWord => 'మరియు';

  @override
  String get deleteAccount => 'నా ఖాతా తొలగించండి';

  @override
  String get deleteAccountQ => 'మీ ఖాతా తొలగించాలా?';

  @override
  String get deleteAccountBody =>
      'ఇది మీ ప్రొఫైల్, బుకింగ్‌లు, అభ్యర్థనలు, సమీక్షలు, నోటిఫికేషన్లను శాశ్వతంగా తొలగిస్తుంది. రాబోయే బుకింగ్‌లు రద్దవుతాయి, అవతలి వారికి తెలియజేస్తాం. ఇంకా చెల్లించని రిఫరల్ బహుమతులు పోతాయి.';

  @override
  String get deleteAccountProvider =>
      'మీ జాబితా, ఫోటో, గుర్తింపు పత్రం, లొకేషన్ కూడా తొలగిస్తాం. రాబోయే బుకింగ్‌లు ఉన్న కుటుంబాలకు తెలియజేస్తాం.';

  @override
  String get deleteAccountBtn => 'తొలగించండి';

  @override
  String get deleteAccountTypeTitle =>
      'నిర్ధారించడానికి DELETE అని టైప్ చేయండి';

  @override
  String get deleteAccountTypeLabel => 'DELETE అని టైప్ చేయండి';

  @override
  String get accountDeleted => 'మీ ఖాతా తొలగించబడింది.';

  @override
  String get providerTermsLabel =>
      'వంట బుకింగ్‌లపై కమీషన్‌తో సహా పూజారులు, వంటవారి నిబంధనలకు నేను అంగీకరిస్తున్నాను.';

  @override
  String get providerTermsRequired =>
      'మిమ్మల్ని జాబితాలో చేర్చడానికి నిబంధనలకు అంగీకరించండి.';

  @override
  String nBookingCancelled(String time) {
    return '$time బుకింగ్‌ను ఒక కుటుంబం రద్దు చేసింది.';
  }

  @override
  String nProviderLeft(String provider, String time) {
    return '$provider శుభకార్యం నుండి వెళ్లిపోయారు. $time మీ బుకింగ్ రద్దయింది. మళ్లీ బుక్ చేయండి లేదా మాకు కాల్ చేయండి.';
  }

  @override
  String get msgOnlySuperDelete =>
      'ఏకైక సూపర్ అడ్మిన్ తమ ఖాతా తొలగించలేరు. ముందుగా వేరొకరిని సూపర్ అడ్మిన్ చేయండి.';

  @override
  String get msgDemoDelete =>
      'డెమో: ఏదీ తొలగించబడదు. అసలు యాప్‌లో మీ ఖాతా, వివరాలు తొలగిస్తాం.';
}
