import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../logic/auction_rules.dart';
import '../logic/commission.dart';
import '../logic/location.dart';
import '../models/models.dart';

/// Everything the app reads and changes. Two implementations: sample data
/// in memory (demo mode) and Supabase (live). Methods that change something
/// return an error message to show, or null on success.
abstract class BookingRepository extends ChangeNotifier {
  AuctionRules get rules;
  Profile? get me;
  UserRole get role => me?.role ?? UserRole.customer;
  bool get isAdmin => role.isAdmin;
  bool get isSuperAdmin => role.isSuperAdmin;

  /// True while the first load is running.
  bool get loading => false;

  /// Last load error to show, if any.
  String? get loadError => null;

  /// Demo mode lets you switch role to try every screen.
  bool get isDemo => false;
  void switchDemoRole(UserRole role) {}

  Future<void> refresh() async {}
  Future<void> signOut() async {}

  // ---- browsing and bidding
  List<ServiceProvider> get providers;           // verified, bookable
  List<Auction> get auctions;
  Auction? auctionFor(String providerId) {
    for (final a in auctions) {
      if (a.provider.id == providerId) return a;
    }
    return null;
  }

  Future<String?> placeBid(String auctionId, int amount);

  /// Returns a message for the user. With enough requests for one slot it
  /// turns into an auction.
  Future<String> requestBooking(String providerId, DateTime when);

  // ---- the family's bookings
  List<BookingRequest> get myBookings;
  Future<String?> cancelBooking(String requestId);

  // ---- emergency
  /// Providers available for emergencies right now: type -> (count, lowest price).
  Map<ProviderType, ({int ready, int fromPrice})> get emergencyReady;
  List<EmergencyRequest> get myEmergencies;
  Future<String?> createEmergency(EmergencyDraft draft);
  Future<String?> cancelEmergency(String id);

  // ---- provider side
  ServiceProvider? get myListing;
  List<BookingRequest> get incomingRequests;
  List<EmergencyRequest> get openEmergencies;     // ones I could accept
  List<EmergencyRequest> get myEmergencyJobs;     // ones I accepted
  Future<String?> registerProvider(ServiceProvider p);
  Future<String?> respondToRequest(String requestId, bool accept);
  Future<String?> setEmergencyAvailable(bool on);
  Future<String?> acceptEmergency(String id);
  Future<String?> uploadIdProof(Uint8List bytes, String fileName);

  /// Face photo shown to families. On an approved listing a new photo
  /// sends it back for review.
  Future<String?> uploadPhoto(Uint8List bytes, String fileName);

  /// Photo picked before the listing exists (shown in the form).
  Uint8List? get pendingPhoto;
  bool get hasPendingIdProof;

  /// Every listing needs its location. Taken before the listing exists, it
  /// is kept here and saved on registration. On an approved listing a new
  /// location sends it back for review.
  GeoPoint? get pendingLocation;
  Future<String?> setMyLocation(GeoPoint point);

  // ---- referrals: anyone can register a poojari or chef they know
  /// Phone and location, for listings I may see them for (admins: all).
  Map<String, ProviderPrivate> get privateInfo;
  List<ServiceProvider> get myReferredProviders;
  List<ReferralReward> get myRewards;
  Future<String?> referProvider(ReferralDraft draft);
  Future<String?> setUpiId(String upiId);

  // ---- admin and super admin
  List<ServiceProvider> get allProviders;         // includes unverified
  List<Profile> get users;
  List<EarningEntry> get earnings;
  Future<String?> setVerified(String providerId, bool verified);
  Future<String?> setBaseFee(String providerId, int fee);        // super admin
  Future<String?> updateRules(AuctionRules rules);               // super admin
  Future<String?> setRole(String userId, UserRole role);         // super admin
  Future<String?> idProofLink(String providerId);

  /// Pending requests for providers who have no app yet; admins answer them.
  List<BookingRequest> get requestsForProvidersWithoutApp;
  List<ReferralReward> get allRewards;
  Future<String?> confirmProviderCall(String providerId);           // admin
  Future<String?> markReferralPaid(String rewardId, String note);   // super admin
  Future<String?> cancelReferral(String rewardId, String note);     // super admin
}

/// Mirrors the database rule: null when a listing may be approved.
String? listingProblem(ServiceProvider p, ProviderPrivate? info) {
  if (!p.hasPhoto) return 'Approval needs a photo.';
  if (p.idProofPath == null) return 'Approval needs an ID proof.';
  if (info?.location == null) return 'Approval needs the location.';
  if (p.addedBy != null && !(info?.callConfirmed ?? false)) return 'Call the provider to confirm before approving.';
  return null;
}

final _upiPattern = RegExp(r'^[A-Za-z0-9._-]{2,64}@[A-Za-z0-9.-]{2,64}$');
bool isValidUpi(String v) => _upiPattern.hasMatch(v.trim());

class MockBookingRepository extends BookingRepository {
  MockBookingRepository({bool simulateRivals = true, DateTime Function()? clock})
      : _now = clock ?? DateTime.now {
    _seed();
    if (simulateRivals) {
      _rivalTimer = Timer.periodic(const Duration(seconds: 9), (_) => _rivalBid());
    }
  }

  final DateTime Function() _now;
  final _rand = Random();
  Timer? _rivalTimer;
  var _seq = 100;
  String _id() => 'x${_seq++}';

  @override
  bool get isDemo => true;
  @override
  AuctionRules rules = const AuctionRules();

  // Demo people
  static const _customer = Profile(id: 'u1', name: 'Lakshmi Devi', phone: '+91 98480 12345', locality: 'Ravindra Nagar');
  static const _providerUser = Profile(id: 'p1', name: 'Raghavendra Sharma', phone: '+91 90000 11111',
      locality: 'Nagarajupet', role: UserRole.provider);
  static const _admin = Profile(id: 'u9', name: 'Platform staff', phone: '+91 90000 99999', role: UserRole.admin);
  static const _super = Profile(id: 'u0', name: 'Owner', phone: '+91 90000 00000', role: UserRole.superAdmin);
  Profile _me = _customer;
  final Map<String, String> _upi = {};
  @override
  Profile get me => _me.copyWith(upiId: _upi[_me.id]);

  @override
  void switchDemoRole(UserRole role) {
    _me = switch (role) {
      UserRole.customer => _customer,
      UserRole.provider => _providerUser,
      UserRole.admin => _admin,
      UserRole.superAdmin => _super,
    };
    notifyListeners();
  }

  @override
  List<Profile> users = [];
  @override
  List<ServiceProvider> allProviders = [];
  @override
  List<ServiceProvider> get providers => allProviders.where((p) => p.verified).toList();
  @override
  final List<Auction> auctions = [];
  final List<BookingRequest> _bookings = [];
  final List<EmergencyRequest> _emergencies = [];
  final Map<String, String> _emergencyOwner = {};   // request id -> user id
  final List<({String providerId, DateTime when})> bookingRequests = [];
  final List<EarningEntry> _pastEarnings = [];
  final Map<String, ProviderPrivate> _private = {};
  final List<ReferralReward> _rewards = [];

  static const _rivals = ['Family in Ravindra Nagar', 'Family in Nagarajupet', 'Family in Maruthi Nagar', 'Family in Yerramukkapalli'];

  void _seed() {
    ServiceProvider p(String id, ProviderType t, String n, String sp, String lang, int base, double? r, int bk,
            {bool verified = true, bool emergency = false, int? expected, bool app = true, String? addedBy}) =>
        ServiceProvider(
          id: id, type: t, name: n, specialities: sp, languages: lang, city: 'Kadapa',
          baseFee: base, expectedFee: expected ?? base, rating: r, completedBookings: bk,
          availableDays: const {'Sat', 'Sun'}, verified: verified, emergencyAvailable: emergency,
          idProofPath: verified ? 'id-proofs/$id/aadhaar.jpg' : 'id-proofs/$id/pan.pdf',
          photoUrl: 'asset:assets/demo/$id.png',
          userId: app ? id : null, addedBy: addedBy,
        );
    allProviders.addAll([
      p('p1', ProviderType.poojari, 'Pt. Raghavendra Sharma', 'Vedic homam, Satyanarayan vratam', 'Telugu, Sanskrit', 5100, 4.9, 312, emergency: true),
      p('p2', ProviderType.poojari, 'Pt. Venkatesh Iyer', 'Griha pravesh, Ganapati homam', 'Telugu, Tamil, Sanskrit', 3500, 4.7, 188, emergency: true),
      p('p3', ProviderType.poojari, 'Acharya Mohan Joshi', 'Weddings, upanayanam', 'Telugu, Sanskrit', 11000, 4.8, 241),
      p('c1', ProviderType.chef, 'Chef Lakshmi Narayanan', 'Satvik South Indian, banana-leaf meals', 'Per 50 guests', 18000, 4.9, 156, emergency: true),
      p('c2', ProviderType.chef, 'Chef Arjun Rao', 'Andhra wedding feasts, pulihora, bobbatlu', 'Per 50 guests', 25000, 4.6, 97),
      // Registered by the demo family (referral) and has no app: admins answer for him.
      p('c3', ProviderType.chef, 'Chef Ramana Reddy', 'Rayalaseema meals, ragi sangati', 'Per 50 guests', 15000, 4.8, 130,
          app: false, addedBy: 'u1'),
      p('p4', ProviderType.poojari, 'Pt. Srinivasa Charyulu', 'Vratams, nakshatra shanti', 'Telugu, Sanskrit', 4500, null, 0,
          verified: false, expected: 4500, app: false, addedBy: 'u1'),
      p('c4', ProviderType.chef, 'Chef Padmavathi', 'Tiffins and small functions', 'Per 50 guests', 12000, null, 0, verified: false, expected: 12000),
    ]);
    // Phones and locations around Kadapa. c4 shows the fake-GPS warning.
    void priv(String id, String phone, double lat, double lng, {bool mocked = false, bool called = true}) =>
        _private[id] = ProviderPrivate(providerId: id, phone: phone,
            location: GeoPoint(lat, lng, accuracyM: 12, mocked: mocked), callConfirmed: called);
    priv('p1', '+91 90000 11111', 14.4702, 78.8231);
    priv('p2', '+91 90000 22222', 14.4815, 78.8170);
    priv('p3', '+91 90000 33333', 14.4589, 78.8402);
    priv('c1', '+91 90000 44444', 14.4651, 78.8105);
    priv('c2', '+91 90000 55555', 14.4930, 78.8311);
    priv('c3', '+91 97000 66666', 14.4522, 78.8290);
    priv('p4', '+91 97000 12345', 14.4760, 78.8015, called: false);
    priv('c4', '+91 90000 77777', 14.4761, 78.8016, mocked: true);
    final ago = _now();
    _rewards.addAll([
      ReferralReward(id: 'rw1', providerId: 'c3', referrerId: 'u1', amount: 100, status: ReferralStatus.earned,
          createdAt: ago.subtract(const Duration(days: 40))),
      ReferralReward(id: 'rw2', providerId: 'p4', referrerId: 'u1', amount: 100, status: ReferralStatus.pending,
          createdAt: ago.subtract(const Duration(days: 1))),
    ]);

    users = [_customer, _providerUser, _admin, _super,
      const Profile(id: 'u2', name: 'Ramesh Kumar', phone: '+91 98665 22222', locality: 'Maruthi Nagar'),
      const Profile(id: 'u3', name: 'Sujatha', phone: '+91 94400 33333', locality: 'Prakash Nagar')];

    final now = _now();
    Auction a(String id, String pid, DateTime slot, int requests, int top, int mins) => Auction(
          id: id, provider: allProviders.firstWhere((x) => x.id == pid), slot: slot,
          requestCount: requests, closesAt: now.add(Duration(minutes: mins)),
          bids: [
            for (var i = 0; i < 3; i++)
              Bid(bidder: _rivals[i], amount: top - 500 * i, placedAt: now.subtract(Duration(minutes: 10 * (i + 1)))),
          ],
        );
    DateTime day(int d, int h, [int m = 0]) => DateTime(now.year, now.month, now.day + d, h, m);
    auctions.addAll([
      a('a1', 'p1', day(13, 7, 30), 7, 7600, 38),
      a('a2', 'p3', day(21, 10, 15), 4, 13500, 52),
      a('a3', 'c1', day(13, 12), 5, 22500, 59),
    ]);

    BookingRequest b(String id, String pid, Profile c, DateTime slot, BookingStatus st) {
      final pr = allProviders.firstWhere((x) => x.id == pid);
      final booked = st.isBooked;
      return BookingRequest(
        id: id, providerId: pid, providerName: pr.name, providerType: pr.type,
        customerName: c.name, customerLocality: c.locality, slot: slot, status: st, price: pr.baseFee,
        providerPhone: booked ? '+91 90000 11111' : null, customerPhone: booked ? c.phone : null,
        providerPayout: booked ? pr.baseFee : null, iAmCustomer: c.id == _customer.id, providerHasApp: pr.hasApp,
      );
    }
    _bookings.addAll([
      b('r1', 'p2', _customer, day(9, 9), BookingStatus.confirmed),
      b('r2', 'c3', _customer, day(21, 12), BookingStatus.pending),
      b('r3', 'p1', users[4], day(5, 8), BookingStatus.pending),
      b('r4', 'p1', users[5], day(12, 18), BookingStatus.confirmed),
    ]);

    _emergencyOwner.addAll({'e1': 'u2', 'e2': 'u3'});
    _emergencies.addAll([
      EmergencyRequest(
        id: 'e1', type: ProviderType.poojari, occasion: 'Shanti puja after a death in the family',
        neededAt: now.add(const Duration(hours: 5)), locality: 'Maruthi Nagar', status: EmergencyStatus.open,
        customerName: 'Ramesh Kumar', notes: 'Telugu-speaking poojari please', iAmCustomer: false),
      EmergencyRequest(
        id: 'e2', type: ProviderType.chef, occasion: 'Caterer cancelled for engagement lunch',
        neededAt: now.add(const Duration(hours: 20)), locality: 'Prakash Nagar', status: EmergencyStatus.open,
        customerName: 'Sujatha', guests: 120, maxBudget: 30000, iAmCustomer: false),
    ]);

    _pastEarnings.addAll(const [
      EarningEntry(source: EarningSource.auction, providerName: 'Pt. Raghavendra Sharma', baseFee: 5100, total: 8350, platformCommission: 1625, providerPayout: 6725),
      EarningEntry(source: EarningSource.auction, providerName: 'Chef Lakshmi Narayanan', baseFee: 18000, total: 24000, platformCommission: 3000, providerPayout: 21000),
      EarningEntry(source: EarningSource.emergency, providerName: 'Pt. Venkatesh Iyer', baseFee: 3500, total: 4550, platformCommission: 525, providerPayout: 4025),
      EarningEntry(source: EarningSource.auction, providerName: 'Chef Arjun Rao', baseFee: 25000, total: 31500, platformCommission: 3250, providerPayout: 28250),
    ]);
  }

  // ---------------------------------------------------------------- bidding
  @override
  Future<String?> placeBid(String auctionId, int amount) async {
    final a = auctions.firstWhere((x) => x.id == auctionId);
    final now = _now();
    final error = rules.validate(a, amount, now);
    if (error != null) return error;
    a.closesAt = rules.closeTimeAfterBid(a, now);
    a.bids.insert(0, Bid(bidder: Bid.me, amount: amount, placedAt: now));
    notifyListeners();
    if (_rivalTimer != null) {
      Timer(Duration(seconds: 6 + _rand.nextInt(5)), () {
        if (a.iAmWinning && _rand.nextDouble() < 0.6) _outbid(a);
      });
    }
    return null;
  }

  void _rivalBid() {
    final open = auctions.where((a) => !a.isClosed(_now()) && !a.iAmWinning).toList();
    if (open.isEmpty || _rand.nextDouble() > 0.35) return;
    _outbid(open[_rand.nextInt(open.length)]);
  }

  void _outbid(Auction a) {
    if (a.isClosed(_now())) return;
    a.bids.insert(0, Bid(
      bidder: _rivals[_rand.nextInt(_rivals.length)],
      amount: a.currentPrice + rules.minRaise * (1 + _rand.nextInt(2)),
      placedAt: _now(),
    ));
    notifyListeners();
  }

  @override
  Future<String> requestBooking(String providerId, DateTime when) async {
    final p = allProviders.firstWhere((x) => x.id == providerId);
    bookingRequests.add((providerId: providerId, when: when));
    _bookings.insert(0, BookingRequest(
      id: _id(), providerId: p.id, providerName: p.name, providerType: p.type, customerName: me.name,
      customerLocality: me.locality, slot: when, status: BookingStatus.pending, price: p.baseFee,
      providerHasApp: p.hasApp));
    notifyListeners();
    return 'Request sent. The provider confirms within 2 hours; you pay '
        '${rules.holdDepositPercent}% to hold the slot.';
  }

  // ---------------------------------------------------------------- family
  @override
  List<BookingRequest> get myBookings => _bookings.where((b) => b.iAmCustomer).toList();

  @override
  Future<String?> cancelBooking(String requestId) async {
    final b = _bookings.firstWhere((x) => x.id == requestId);
    if (b.status != BookingStatus.pending && b.status != BookingStatus.confirmed) {
      return 'This booking cannot be cancelled here.';
    }
    b.status = BookingStatus.cancelled;
    notifyListeners();
    return null;
  }

  // ---------------------------------------------------------------- emergency
  @override
  Map<ProviderType, ({int ready, int fromPrice})> get emergencyReady {
    final out = <ProviderType, ({int ready, int fromPrice})>{};
    for (final t in ProviderType.values) {
      final ready = providers.where((p) => p.type == t && p.emergencyAvailable).toList();
      if (ready.isEmpty) continue;
      out[t] = (ready: ready.length, fromPrice: ready.map((p) => rules.emergencyPrice(p.baseFee)).reduce(min));
    }
    return out;
  }

  @override
  List<EmergencyRequest> get myEmergencies => _emergencies.where((e) => _emergencyOwner[e.id] == me.id).toList();

  @override
  Future<String?> createEmergency(EmergencyDraft d) async {
    final now = _now();
    if (!d.neededAt.isAfter(now)) return 'Pick a time in the future.';
    if (d.neededAt.isAfter(now.add(Duration(hours: rules.emergencyWindowHours)))) {
      return 'Emergency requests are for the next ${rules.emergencyWindowHours} hours. For later dates, book normally.';
    }
    if (myEmergencies.where((e) => e.status == EmergencyStatus.open).length >= 3) {
      return 'You already have 3 open emergency requests.';
    }
    final e = EmergencyRequest(
      id: _id(), type: d.type, occasion: d.occasion, neededAt: d.neededAt, locality: d.locality,
      status: EmergencyStatus.open, customerName: me.name, guests: d.guests, maxBudget: d.maxBudget, notes: d.notes);
    _emergencies.insert(0, e);
    _emergencyOwner[e.id] = me.id;
    notifyListeners();
    // Demo: an available provider accepts after a few seconds.
    if (_rivalTimer != null) {
      Timer(const Duration(seconds: 8), () {
        final cands = providers.where((p) => p.type == d.type && p.emergencyAvailable && p.id != 'p1'
            && (d.maxBudget == null || rules.emergencyPrice(p.baseFee) <= d.maxBudget!));
        if (e.status != EmergencyStatus.open || cands.isEmpty) return;
        _accept(e, cands.first);
      });
    }
    return null;
  }

  void _accept(EmergencyRequest e, ServiceProvider p) {
    final s = CommissionSplit.emergency(baseFee: p.baseFee, surchargePercent: rules.emergencySurchargePercent,
        platformShare: rules.platformSharePercent / 100);
    e
      ..status = EmergencyStatus.accepted
      ..providerId = p.id
      ..providerName = p.name
      ..providerPhone = '+91 90000 22222'
      ..customerPhone = users.where((u) => u.id == _emergencyOwner[e.id]).firstOrNull?.phone
      ..price = s.total
      ..providerPayout = s.providerPayout;
    _pastEarnings.insert(0, EarningEntry(source: EarningSource.emergency, providerName: p.name, baseFee: p.baseFee,
        total: s.total, platformCommission: s.platformCommission, providerPayout: s.providerPayout));
    notifyListeners();
  }

  @override
  Future<String?> cancelEmergency(String id) async {
    final e = _emergencies.firstWhere((x) => x.id == id);
    if (e.status != EmergencyStatus.open) return 'Only open requests can be cancelled here. Call support for accepted ones.';
    e.status = EmergencyStatus.cancelled;
    notifyListeners();
    return null;
  }

  // ---------------------------------------------------------------- provider
  @override
  ServiceProvider? get myListing {
    for (final p in allProviders) {
      if (p.userId == me.id) return p;
    }
    return null;
  }

  @override
  List<BookingRequest> get incomingRequests => _bookings.where((b) => b.providerId == myListing?.id).toList();

  @override
  List<EmergencyRequest> get openEmergencies {
    final l = myListing;
    if (l == null || !l.verified || !l.emergencyAvailable) return [];
    return _emergencies
        .where((e) => e.status == EmergencyStatus.open && e.type == l.type && _emergencyOwner[e.id] != me.id)
        .toList();
  }

  @override
  List<EmergencyRequest> get myEmergencyJobs =>
      _emergencies.where((e) => e.status == EmergencyStatus.accepted && e.providerId == myListing?.id).toList();

  @override
  Future<String?> registerProvider(ServiceProvider p) async {
    final listing = ServiceProvider(
      id: myListing?.id ?? me.id, userId: me.id, type: p.type, name: p.name, specialities: p.specialities,
      languages: p.languages, city: p.city, baseFee: myListing?.baseFee ?? p.expectedFee ?? p.baseFee,
      expectedFee: p.expectedFee ?? p.baseFee,
      availableDays: p.availableDays, idProofPath: p.idProofPath ?? _pendingIdProof ?? myListing?.idProofPath,
      verified: myListing?.verified ?? false, emergencyAvailable: myListing?.emergencyAvailable ?? false,
      photoUrl: myListing?.photoUrl, photoBytes: pendingPhoto ?? myListing?.photoBytes);
    allProviders.removeWhere((x) => x.id == listing.id);
    allProviders.add(listing);
    final loc = pendingLocation;
    if (loc != null || _private[listing.id] == null) {
      _private[listing.id] = ProviderPrivate(providerId: listing.id, phone: _private[listing.id]?.phone ?? me.phone,
          location: loc ?? _private[listing.id]?.location);
    }
    notifyListeners();
    return null;
  }

  void _replace(ServiceProvider p) {
    final i = allProviders.indexWhere((x) => x.id == p.id);
    allProviders[i] = p;
    for (var k = 0; k < auctions.length; k++) {
      if (auctions[k].provider.id == p.id) {
        final a = auctions[k];
        auctions[k] = Auction(id: a.id, provider: p, slot: a.slot, requestCount: a.requestCount,
            closesAt: a.closesAt, canBid: a.canBid, bids: a.bids);
      }
    }
    notifyListeners();
  }

  @override
  Future<String?> respondToRequest(String requestId, bool accept) async {
    final b = _bookings.firstWhere((x) => x.id == requestId);
    final provider = allProviders.where((p) => p.id == b.providerId).firstOrNull;
    final allowed = b.providerId == myListing?.id || (isAdmin && provider != null && !provider.hasApp);
    if (b.status != BookingStatus.pending || !allowed) return 'Request not found or already answered.';
    b.status = accept ? BookingStatus.confirmed : BookingStatus.declined;
    if (accept) {
      final s = CommissionSplit.standard(price: b.price, commissionPercent: rules.standardCommissionPercent);
      b.providerPayout = s.providerPayout;
      if (s.platformCommission > 0) {
        _pastEarnings.insert(0, EarningEntry(source: EarningSource.standard, providerName: b.providerName,
            baseFee: b.price, total: b.price, platformCommission: s.platformCommission, providerPayout: s.providerPayout));
      }
    }
    notifyListeners();
    return null;
  }

  @override
  Future<String?> setEmergencyAvailable(bool on) async {
    final l = myListing;
    if (l == null) return 'Register as a provider first.';
    _replace(l.copyWith(emergencyAvailable: on));
    return null;
  }

  @override
  Future<String?> acceptEmergency(String id) async {
    final l = myListing;
    final e = _emergencies.firstWhere((x) => x.id == id);
    if (l == null || !l.verified) return 'Only verified providers can accept.';
    if (!l.emergencyAvailable) return 'Turn on emergency availability first.';
    if (e.status != EmergencyStatus.open) return 'This request has already been taken or has expired.';
    final price = rules.emergencyPrice(l.baseFee);
    if (e.maxBudget != null && price > e.maxBudget!) {
      return 'Your emergency price ${formatInr(price)} is above this family\'s budget of ${formatInr(e.maxBudget!)}.';
    }
    _accept(e, l);
    return null;
  }

  String? _pendingIdProof;
  @override
  Uint8List? pendingPhoto;
  @override
  bool get hasPendingIdProof => _pendingIdProof != null;

  @override
  Future<String?> uploadIdProof(Uint8List bytes, String fileName) async {
    _pendingIdProof = 'id-proofs/${me.id}/$fileName';
    final l = myListing;
    if (l != null) _replace(_backToReview(l.copyWith(idProofPath: _pendingIdProof)));
    return null;
  }

  @override
  Future<String?> uploadPhoto(Uint8List bytes, String fileName) async {
    pendingPhoto = bytes;
    final l = myListing;
    if (l != null) _replace(_backToReview(l.copyWith(photoBytes: bytes)));
    notifyListeners();
    return null;
  }

  /// Same rule as the database: approved listings go back for review.
  ServiceProvider _backToReview(ServiceProvider p) =>
      isAdmin ? p : p.copyWith(verified: false, emergencyAvailable: false);

  // ---------------------------------------------------------------- admin
  @override
  List<EarningEntry> get earnings => isAdmin ? _pastEarnings : const [];

  @override
  Future<String?> setVerified(String providerId, bool verified) async {
    if (!isAdmin) return 'Admins only.';
    final p = allProviders.firstWhere((x) => x.id == providerId);
    if (verified && !p.verified) {
      final problem = listingProblem(p, _private[providerId]);
      if (problem != null) return problem;
    }
    _replace(allProviders.firstWhere((x) => x.id == providerId).copyWith(verified: verified));
    return null;
  }

  @override
  Future<String?> setBaseFee(String providerId, int fee) async {
    if (!isSuperAdmin) return 'Only the super admin can set prices.';
    if (fee <= 0) return 'Enter a price above ₹0.';
    _replace(allProviders.firstWhere((x) => x.id == providerId).copyWith(baseFee: fee));
    return null;
  }

  @override
  Future<String?> updateRules(AuctionRules r) async {
    if (!isSuperAdmin) return 'Only the super admin can change rates.';
    final problem = r.problem();
    if (problem != null) return problem;
    rules = r;
    notifyListeners();
    return null;
  }

  @override
  Future<String?> setRole(String userId, UserRole role) async {
    if (!isSuperAdmin) return 'Only the super admin can change roles.';
    if (userId == me.id) return 'You cannot change your own role.';
    final i = users.indexWhere((u) => u.id == userId);
    users[i] = users[i].copyWith(role: role);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> idProofLink(String providerId) async => null;

  // ---------------------------------------------------------------- location and referrals
  @override
  GeoPoint? pendingLocation;

  @override
  Future<String?> setMyLocation(GeoPoint point) async {
    if (!point.inIndia) return 'Location must be in India. Turn on location and try again.';
    pendingLocation = point;
    final l = myListing;
    if (l != null) {
      final old = _private[l.id];
      _private[l.id] = ProviderPrivate(providerId: l.id, phone: old?.phone ?? me.phone, location: point,
          callConfirmed: old?.callConfirmed ?? false);
      _replace(_backToReview(l));
    }
    notifyListeners();
    return null;
  }

  @override
  Map<String, ProviderPrivate> get privateInfo {
    if (isAdmin) return _private;
    final mine = {
      for (final p in allProviders)
        if (p.userId == me.id || p.addedBy == me.id) p.id,
    };
    return {for (final e in _private.entries) if (mine.contains(e.key)) e.key: e.value};
  }

  @override
  List<ServiceProvider> get myReferredProviders => allProviders.where((p) => p.addedBy == me.id).toList();

  @override
  List<ReferralReward> get myRewards => _rewards.where((r) => r.referrerId == me.id).toList();

  @override
  List<ReferralReward> get allRewards => isAdmin ? _rewards : const [];

  @override
  Future<String?> referProvider(ReferralDraft d) async {
    final ph = digits10(d.phone);
    if (!isValidMobile(ph)) return 'Enter a valid 10-digit mobile number.';
    if (ph == digits10(me.phone)) {
      return 'This is your own number. To list yourself, use "Register as a poojari or chef".';
    }
    if (_private.values.any((v) => digits10(v.phone) == ph)) return 'This number is already registered.';
    if (d.name.trim().isEmpty) return 'Enter the name.';
    if (d.expectedFee <= 0) return 'Enter the expected fee.';
    if (!d.location.inIndia) return 'Location must be in India. Turn on location and try again.';
    final today = _rewards.where((r) => r.referrerId == me.id && _now().difference(r.createdAt).inHours < 24);
    if (today.length >= 10) return 'You can register up to 10 people a day.';

    final id = _id();
    allProviders.add(ServiceProvider(
      id: id, type: d.type, name: d.name.trim(), specialities: d.specialities, languages: d.languages,
      city: 'Kadapa', baseFee: d.expectedFee, expectedFee: d.expectedFee, availableDays: d.availableDays,
      idProofPath: 'id-proofs/${me.id}/${d.idProofName}', photoBytes: d.photo, addedBy: me.id));
    _private[id] = ProviderPrivate(providerId: id, phone: '+91 $ph', location: d.location);
    final amount = rules.referralReward(d.type);
    if (amount > 0) {
      _rewards.insert(0, ReferralReward(id: _id(), providerId: id, referrerId: me.id, amount: amount,
          status: ReferralStatus.pending, createdAt: _now()));
    }
    notifyListeners();
    return null;
  }

  @override
  Future<String?> setUpiId(String upiId) async {
    if (!isValidUpi(upiId)) return 'Enter a UPI ID like name@okaxis.';
    _upi[me.id] = upiId.trim();
    notifyListeners();
    return null;
  }

  @override
  List<BookingRequest> get requestsForProvidersWithoutApp {
    if (!isAdmin) return const [];
    final noApp = {for (final p in allProviders) if (!p.hasApp) p.id};
    return _bookings.where((b) => b.status == BookingStatus.pending && noApp.contains(b.providerId)).toList();
  }

  @override
  Future<String?> confirmProviderCall(String providerId) async {
    if (!isAdmin) return 'Admins only.';
    final v = _private[providerId];
    if (v == null) return 'Not found.';
    _private[providerId] = v.copyWith(callConfirmed: true);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> markReferralPaid(String rewardId, String note) async {
    if (!isSuperAdmin) return 'Only the super admin can do this.';
    final r = _rewards.firstWhere((x) => x.id == rewardId);
    if (r.status != ReferralStatus.earned) return 'Only earned rewards can be marked paid.';
    r
      ..status = ReferralStatus.paid
      ..note = note;
    notifyListeners();
    return null;
  }

  @override
  Future<String?> cancelReferral(String rewardId, String note) async {
    if (!isSuperAdmin) return 'Only the super admin can do this.';
    final r = _rewards.firstWhere((x) => x.id == rewardId);
    if (r.status != ReferralStatus.pending && r.status != ReferralStatus.earned) return 'This reward cannot be cancelled.';
    r
      ..status = ReferralStatus.cancelled
      ..note = note;
    notifyListeners();
    return null;
  }

  @override
  void dispose() {
    _rivalTimer?.cancel();
    super.dispose();
  }
}
