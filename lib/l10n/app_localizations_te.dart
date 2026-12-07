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
  String bidPrivacy(String label) {
    return 'మీరు బిడ్ వేసినప్పుడు ఇతరులకు \"$label\" అని మాత్రమే కనిపిస్తుంది, మీ పేరు కాదు.';
  }

  @override
  String get continueBtn => 'కొనసాగించండి';

  @override
  String get invalidPhone => 'సరైన 10 అంకెల మొబైల్ నంబర్ ఇవ్వండి.';

  @override
  String get enterName => 'మీ పేరు ఇవ్వండి.';

  @override
  String get noProviders => 'ఇంకా ఎవరూ లేరు.';

  @override
  String get topBid => 'పై బిడ్';

  @override
  String get base => 'ధర';

  @override
  String get highDemandChip => 'ఎక్కువ డిమాండ్ · వేలం';

  @override
  String ratingLine(String rating, int count) {
    return '★ $rating · $count బుకింగ్‌లు';
  }

  @override
  String get newNotRated => 'కొత్తవారు · ఇంకా రేటింగ్ లేదు';

  @override
  String detailIntro(String spec, int count, String price) {
    return '$spec. $count బుకింగ్‌లు పూర్తి. ధర $price.';
  }

  @override
  String get notInDemand => 'ఎక్కువ డిమాండ్ లేదు: ఇప్పుడే ఈ ధరకు బుక్ చేయండి.';

  @override
  String bookAt(String price) {
    return '$price కు బుక్ చేయండి';
  }

  @override
  String get sending => 'పంపుతున్నాం…';

  @override
  String get muhurthamTime => 'ముహూర్తం సమయం';

  @override
  String get noBidsYet => 'ఇంకా బిడ్‌లు లేవు · ధర నుండి మొదలు';

  @override
  String topBidBy(String name) {
    return 'పై బిడ్ · $name';
  }

  @override
  String familiesBids(int families, int bids) {
    return '$families కుటుంబాలు\n$bids బిడ్‌లు';
  }

  @override
  String get biddingClosed => 'వేలం ముగిసింది';

  @override
  String get onlyRequestersShort =>
      'ఈ సమయం అడిగిన కుటుంబాలు మాత్రమే బిడ్ వేయగలరు';

  @override
  String get youAreTop => 'మీదే పై బిడ్';

  @override
  String get outbidRaise => 'మీ బిడ్ దాటిపోయింది. పెంచి పోటీలో ఉండండి';

  @override
  String minNextBid(String price) {
    return 'తదుపరి కనీస బిడ్ $price';
  }

  @override
  String get orEnterBid => 'లేదా మీ బిడ్ ఇవ్వండి';

  @override
  String get bid => 'బిడ్';

  @override
  String get enterAmount => 'మొత్తం ఇవ్వండి.';

  @override
  String ifWins(String payout, String base, String extra, String deposit) {
    return 'ఈ బిడ్ గెలిస్తే సేవాదారుకి $payout (ధర $base + అదనపు $extra లో సగం). సమయం ఖాయం చేసుకోవడానికి ఇప్పుడు $deposit చెల్లించాలి.';
  }

  @override
  String get bidHistory => 'బిడ్‌ల చరిత్ర';

  @override
  String requestSent(int percent) {
    return 'అభ్యర్థన పంపాం. సేవాదారు 2 గంటల్లో నిర్ధారిస్తారు; సమయం ఖాయం చేసుకోవడానికి $percent% చెల్లించాలి.';
  }

  @override
  String get slotNowAuction =>
      'ఈ సమయానికి ఎక్కువ డిమాండ్ ఉంది, అందుకే వేలం మొదలైంది. బిడ్ వేయడానికి సేవాదారుని మళ్ళీ తెరవండి.';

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
  String emergencyPriceNote(int percent) {
    return 'అత్యవసర ధర = సేవాదారు ధర + $percent%. మీరు గరిష్ట బడ్జెట్ పెట్టవచ్చు.';
  }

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
    return '$count మంది అతిథులు';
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
  String get guestsLabel => 'అతిథుల సంఖ్య';

  @override
  String get guestsRequired => 'అతిథుల సంఖ్య ఇవ్వండి.';

  @override
  String get maxBudgetLabel => 'గరిష్ట బడ్జెట్ (ఐచ్ఛికం)';

  @override
  String get budgetInvalid => 'మొత్తం ఇవ్వండి లేదా ఖాళీగా వదలండి.';

  @override
  String get notesLabel => 'గమనికలు (ఐచ్ఛికం)';

  @override
  String emergencyFormNote(int percent) {
    return 'ధర = సేవాదారు ధర + $percent% అత్యవసర రుసుము. మీ బడ్జెట్‌లో ఉన్నవారు మాత్రమే అంగీకరించగలరు.';
  }

  @override
  String get sendEmergency => 'అత్యవసర అభ్యర్థన పంపండి';

  @override
  String get emergencySent => 'అందుబాటులో ఉన్నవారికి అభ్యర్థన పంపాం.';

  @override
  String get myBookings => 'నా బుకింగ్‌లు';

  @override
  String get bidding => 'వేలం';

  @override
  String get noBids =>
      'బిడ్‌లు లేవు. హోమ్‌లో \"ఎక్కువ డిమాండ్\" అని ఉన్నవారికి వేలం జరుగుతోంది.';

  @override
  String winningSlot(String slot) {
    return 'గెలుస్తున్నారు · $slot';
  }

  @override
  String outbidSlot(String slot) {
    return 'దాటిపోయింది · $slot';
  }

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
  String get stInAuction => 'వేలంలో ఉంది';

  @override
  String get stWon => 'గెలిచారు';

  @override
  String get stLost => 'దాటిపోయింది';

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
    return 'మీ ధర: $price';
  }

  @override
  String youAsked(String price) {
    return 'మీరు $price అడిగారు. ధరలు శుభకార్యం నిర్ణయిస్తుంది.';
  }

  @override
  String biddingShare(String base, int percent) {
    return 'వేలంలో మీకు $base + దానికి మించిన ప్రతి రూపాయిలో $percent%.';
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
  String get confirmedCanCall => 'ఖాయమైంది. కుటుంబం ఇప్పుడు మీకు కాల్ చేయగలరు.';

  @override
  String get confirmedBookings => 'ఖాయమైన బుకింగ్‌లు';

  @override
  String get noConfirmed => 'ఇంకా ఖాయమైన బుకింగ్‌లు లేవు.';

  @override
  String get wonInBidding => 'వేలంలో గెలిచారు';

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
  String get acceptedCall =>
      'అంగీకరించారు. వివరాల కోసం కుటుంబానికి కాల్ చేయండి.';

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
    return 'ధర $price';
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
  String get setPrice => 'ధర పెట్టండి';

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
      'ఆమోదించే ముందు ధర సూపర్ అడ్మిన్‌తో ఖాయం చేసుకోండి.';

  @override
  String get checkPhotoId => 'ఫోటో, గుర్తింపు పత్రం సరిపోతున్నాయో చూడండి.';

  @override
  String priceFor(String name) {
    return '$name ధర';
  }

  @override
  String theyAsked(String price) {
    return 'వారు $price అడిగారు.';
  }

  @override
  String get pricePer50 => '50 మందికి ధర';

  @override
  String get priceLabel => 'ధర';

  @override
  String priceSet(String price) {
    return 'ధర $price గా పెట్టాం.';
  }

  @override
  String get onlySuperRates => 'వీటిని సూపర్ అడ్మిన్ మాత్రమే మార్చగలరు.';

  @override
  String get rShare => 'ధరకు మించిన అదనంలో మీ వాటా';

  @override
  String get rShareHelp => 'బిడ్‌లు, అత్యవసర రుసుము. 50 = సగం.';

  @override
  String get rStandard => 'సాధారణ బుకింగ్‌లపై కమీషన్';

  @override
  String get rStandardHelp => '0 = సాధారణ బుకింగ్‌లు ఉచితం.';

  @override
  String get rSurcharge => 'అత్యవసర రుసుము';

  @override
  String get rSurchargeHelp => 'అత్యవసర బుకింగ్‌లకు సేవాదారు ధరపై అదనం.';

  @override
  String get rWindow => 'అత్యవసర గడువు';

  @override
  String get rWindowHelp => 'ఎంత త్వరలో అయితే అత్యవసరంగా లెక్క.';

  @override
  String get rThreshold => 'వేలం మొదలయ్యే అభ్యర్థనలు';

  @override
  String get rThresholdHelp => 'ఒకే సేవాదారు, తేదీ, సమయానికి.';

  @override
  String get rMinRaise => 'కనీస బిడ్ పెంపు';

  @override
  String get rMaxMultiple => 'దీని కంటే ఎక్కువ బిడ్ తిరస్కరణ';

  @override
  String get rMaxMultipleHelp => 'ఎక్కువ సున్నా వంటి పొరపాట్లు ఆపుతుంది.';

  @override
  String get rDeposit => 'సమయం ఖాయానికి ముందస్తు';

  @override
  String get unitHours => 'గంటలు';

  @override
  String get unitRequests => 'అభ్యర్థనలు';

  @override
  String get unitTimesCurrent => '× ప్రస్తుత';

  @override
  String get undoChanges => 'మార్పులు వెనక్కి';

  @override
  String get saveRates => 'ధరలు సేవ్ చేయండి';

  @override
  String get ratesSaved => 'ధరలు సేవ్ అయ్యాయి. ఇప్పటినుండి అమలు.';

  @override
  String get whatTheseMean => 'ఇవి ఇప్పుడు ఎలా పనిచేస్తాయి';

  @override
  String sampleBidding(String base, String total, String mine, String theirs) {
    return 'వేలం: ధర $base, $total కు గెలుపు → మీకు $mine, సేవాదారుకి $theirs.';
  }

  @override
  String sampleEmergency(
    String base,
    String total,
    String mine,
    String theirs,
  ) {
    return 'అత్యవసరం: ధర $base → కుటుంబం $total, మీకు $mine, సేవాదారుకి $theirs.';
  }

  @override
  String sampleNormal(String price, String mine) {
    return '$price సాధారణ బుకింగ్ → మీకు $mine.';
  }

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
  String get fromBidding => 'వేలం నుండి';

  @override
  String get fromEmergencies => 'అత్యవసరాల నుండి';

  @override
  String get fromNormal => 'సాధారణ బుకింగ్‌ల నుండి';

  @override
  String get bookingsHeading => 'బుకింగ్‌లు';

  @override
  String get noEarnings => 'ఇంకా ఆదాయం లేదు.';

  @override
  String get srcBidding => 'వేలం';

  @override
  String get srcEmergency => 'అత్యవసరం';

  @override
  String get srcNormal => 'సాధారణం';

  @override
  String earningLine(String source, String base, String paid, String provider) {
    return '$source · ధర $base · చెల్లింపు $paid · సేవాదారు $provider';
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
      'కడపలో బుకింగ్‌లు పొందండి. ధరలు శుభకార్యంతో కలిసి నిర్ణయం.';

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
  String get specHintChef => 'రాయలసీమ భోజనం, టిఫిన్లు';

  @override
  String get languagesLabel => 'భాషలు';

  @override
  String get languagesHint => 'తెలుగు, సంస్కృతం';

  @override
  String get expectedFee => 'మీరు ఆశించే ధర';

  @override
  String get expectedFeePer50 => '50 మందికి మీరు ఆశించే ధర';

  @override
  String get feeRequired => 'మీరు ఆశించే ధర ఇవ్వండి.';

  @override
  String currentPriceNote(String price) {
    return 'మీ ప్రస్తుత ధర $price, శుభకార్యం నిర్ణయించింది. ఆశించే ధర మారిస్తే మళ్ళీ పరిశీలిస్తాం.';
  }

  @override
  String newPriceNote(int percent) {
    return 'చివరి ధర శుభకార్యం మీతో మాట్లాడి ఖాయం చేస్తుంది. ఎక్కువ డిమాండ్ ఉంటే వేలం జరుగుతుంది, ధరకు మించిన బిడ్‌లో $percent% మీకు వస్తుంది.';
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
  String get msgBiddingClosed => 'ఈ సమయానికి వేలం ముగిసింది.';

  @override
  String get msgOnlyRequesters =>
      'ఈ సమయం అడిగిన కుటుంబాలు మాత్రమే బిడ్ వేయగలరు.';

  @override
  String get msgAlreadyTop => 'ఇప్పటికే మీదే పై బిడ్.';

  @override
  String msgBidAtLeast(String price) {
    return 'కనీసం $price బిడ్ వేయండి.';
  }

  @override
  String msgTypo(String times) {
    return 'ఇది ప్రస్తుత బిడ్‌కు $times రెట్లు మించింది. మొత్తం చూసుకోండి.';
  }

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
    return 'మీ అత్యవసర ధర $price ఈ కుటుంబం బడ్జెట్ $budget కంటే ఎక్కువ.';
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
    return 'మీకు తెలిసిన పూజారి లేదా వంటవారు ఉన్నారా? వారి ఫోటో, గుర్తింపు, లొకేషన్‌తో నమోదు చేయండి. వారి మొదటి బుకింగ్ తర్వాత మీకు $amount వస్తుంది.';
  }

  @override
  String get referPitchNoReward =>
      'వారి ఫోటో, గుర్తింపు, లొకేషన్‌తో నమోదు చేయండి.';

  @override
  String get referScreenTitle => 'పూజారి లేదా వంటవారి నమోదు';

  @override
  String referBanner(String amount) {
    return 'వారి మొదటి బుకింగ్ తర్వాత మీకు $amount వస్తుంది. జాబితాలో చేర్చే ముందు మేము వారికి కాల్ చేస్తాం.';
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
    return 'ధన్యవాదాలు! నిర్ధారణ కోసం $name కు కాల్ చేస్తాం. వారి మొదటి బుకింగ్ తర్వాత మీకు $amount వస్తుంది.';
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
  String get waitingCount => 'మొదటి బుకింగ్ కోసం వేచి';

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
  String get rRewardHelp => 'వారి మొదటి బుకింగ్ తర్వాత. 0 = ఆపివేయి.';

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
}
