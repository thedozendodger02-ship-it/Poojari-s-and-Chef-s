import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../config.dart';
import '../logic/commission.dart';
import '../logic/location.dart';
import '../logic/rules.dart';
import '../models/models.dart';
import 'booking_repository.dart';
import 'catalogue_seed.dart';

/// Sample data in memory, with the same rules as the database. Demo mode
/// lets you switch between a family, a poojari, two chefs and the admins.
class MockBookingRepository extends BookingRepository {
  MockBookingRepository({bool simulateOthers = true, DateTime Function()? clock})
      : _now = clock ?? DateTime.now,
        _simulate = simulateOthers {
    _seed();
  }

  final DateTime Function() _now;
  final bool _simulate;
  final List<Timer> _timers = [];
  var _seq = 100;
  String _id() => 'x${_seq++}';

  @override
  bool get isDemo => true;
  @override
  AppRules rules = const AppRules();

  // Demo people
  static const _customer = Profile(id: 'u1', name: 'Lakshmi Devi', phone: '+91 98480 12345', locality: 'Ravindra Nagar');
  static const _poojariUser = Profile(id: 'p1', name: 'Raghavendra Sharma', phone: '+91 90000 11111',
      locality: 'Nagarajupet', role: UserRole.provider);
  static const _chefUser = Profile(id: 'c1', name: 'Lakshmi Narayanan', phone: '+91 90000 44444',
      locality: 'Maruthi Nagar', role: UserRole.provider);
  static const _chef2User = Profile(id: 'c2', name: 'Arjun Rao', phone: '+91 90000 55555',
      locality: 'Prakash Nagar', role: UserRole.provider);
  static const _admin = Profile(id: 'u9', name: 'Platform staff', phone: '+91 90000 99999', role: UserRole.admin);
  static const _super = Profile(id: 'u0', name: 'Owner', phone: '+91 90000 00000', role: UserRole.superAdmin);
  static const _personas = {
    'customer': _customer, 'poojari': _poojariUser, 'chef': _chefUser, 'chef2': _chef2User,
    'admin': _admin, 'super': _super,
  };
  String _persona = 'customer';
  Profile _me = _customer;
  final Map<String, String> _upi = {};
  @override
  Profile get me => _me.copyWith(upiId: _upi[_me.id]).withTerms(_terms.containsKey(_me.id) ? _terms[_me.id] : termsVersion);

  @override
  String get demoPersona => _persona;

  @override
  void switchDemoPersona(String key) {
    _persona = _personas.containsKey(key) ? key : 'customer';
    _me = _personas[_persona]!;
    notifyListeners();
  }

  @override
  void switchDemoRole(UserRole role) => switchDemoPersona(switch (role) {
        UserRole.customer => 'customer',
        UserRole.provider => 'poojari',
        UserRole.admin => 'admin',
        UserRole.superAdmin => 'super',
      });

  @override
  List<Profile> users = [];
  @override
  List<ServiceProvider> allProviders = [];
  @override
  List<ServiceProvider> get providers => allProviders.where((p) => p.verified).toList();
  final List<BookingRequest> _bookings = [];
  final Map<String, String> _bookingOwner = {};      // booking id -> family user id
  final List<EmergencyRequest> _emergencies = [];
  final Map<String, String> _emergencyOwner = {};   // request id -> user id
  final List<EarningEntry> _pastEarnings = [];
  final Map<String, ProviderPrivate> _private = {};
  final List<ReferralReward> _rewards = [];

  @override
  final List<PoojaType> poojaTypes = [...seedPoojaTypes];
  @override
  final List<MenuCategory> menuCategories = [...seedMenuCategories];
  @override
  final List<MenuItem> menuItems = [...seedMenuItems];
  final Map<String, Set<String>> _muhurtham = {};
  @override
  Set<String> muhurthamDays(String providerId) => _muhurtham[providerId] ?? const {};
  final Map<String, Map<String, PoojaDakshina>> _dakshina = {};
  final Map<String, Set<String>> _unavailable = {};
  final Map<String, Set<String>> _menus = {};
  final List<WorkPhoto> _photos = [];
  final List<Review> _reviews = [];
  final List<ChefRequest> _requests = [];
  final List<ChefInvite> _invites = [];
  final List<ChefQuote> _quotes = [];
  final List<(String, AppNotification)> _notes = [];   // (user id, notification)
  final List<PoojariRequest> _pRequests = [];
  final List<PoojariInvite> _pInvites = [];
  final List<PoojariReply> _pReplies = [];

  void _notify(String? userId, String kind, Map<String, dynamic> params, [String? ref]) {
    if (userId == null) return;
    _notes.insert(0, (userId, AppNotification(id: _id(), kind: kind, params: params, refId: ref, createdAt: _now())));
  }

  void _seed() {
    ServiceProvider p(String id, ProviderType t, String n, String sp, String lang, int base, double? r, int bk,
            {bool verified = true, bool emergency = false, int? expected, bool app = true, String? addedBy,
            int? years, int? maxPlates, bool veg = true, bool nonveg = false, bool satvik = false, int? rate,
            int reviews = 0, int? emergencyDakshina}) =>
        ServiceProvider(
          id: id, type: t, name: n, specialities: sp, languages: lang, city: 'Kadapa',
          baseFee: base, expectedFee: expected ?? base, rating: r, completedBookings: bk,
          availableDays: const {'Sat', 'Sun'}, verified: verified, emergencyAvailable: emergency,
          idProofPath: verified ? 'id-proofs/$id/aadhaar.jpg' : 'id-proofs/$id/pan.pdf',
          photoUrl: 'asset:assets/demo/$id.png',
          userId: app ? id : null, addedBy: addedBy, experienceYears: years, maxPlates: maxPlates,
          servesVeg: veg, servesNonveg: nonveg, pureSatvik: satvik, emergencyPlateRate: rate, reviewCount: reviews,
          emergencyDakshina: emergencyDakshina,
        );
    allProviders.addAll([
      p('p1', ProviderType.poojari, 'Pt. Raghavendra Sharma', 'Vedic homam, Satyanarayana vratham', 'Telugu, Sanskrit',
          3100, 4.9, 312, emergency: true, years: 28, reviews: 86, emergencyDakshina: 7100),
      p('p2', ProviderType.poojari, 'Pt. Venkatesh Iyer', 'Griha pravesam, Ganapathi homam', 'Telugu, Tamil, Sanskrit',
          2500, 4.7, 188, emergency: true, years: 12, reviews: 41, emergencyDakshina: 4600),
      p('p3', ProviderType.poojari, 'Acharya Mohan Joshi', 'Weddings, upanayanam', 'Telugu, Sanskrit, Hindi',
          7000, 4.8, 241, years: 22, reviews: 63),
      p('c1', ProviderType.chef, 'Chef Lakshmi Narayanan', 'Satvik South Indian, banana-leaf meals', 'Telugu, Tamil',
          220, 4.9, 156, emergency: true, years: 18, maxPlates: 600, satvik: true, rate: 260, reviews: 48),
      p('c2', ProviderType.chef, 'Chef Arjun Rao', 'Andhra wedding feasts, pulihora, bobbatlu', 'Telugu',
          250, 4.6, 97, years: 9, maxPlates: 1000, nonveg: true, satvik: true, rate: 300, reviews: 22),
      // Registered by the demo family (referral) and has no app: admins answer for him.
      p('c3', ProviderType.chef, 'Chef Ramana Reddy', 'Rayalaseema meals, ragi sangati', 'Telugu',
          200, 4.8, 130, app: false, addedBy: 'u1', years: 20, maxPlates: 400, nonveg: true, reviews: 30),
      p('p4', ProviderType.poojari, 'Pt. Srinivasa Charyulu', 'Vratams, nakshatra shanti', 'Telugu, Sanskrit', 4500, null, 0,
          verified: false, expected: 4500, app: false, addedBy: 'u1', years: 15),
      p('c4', ProviderType.chef, 'Chef Padmavathi', 'Tiffins and small functions', 'Telugu', 180, null, 0,
          verified: false, expected: 180, years: 6, maxPlates: 150),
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
    final now = _now();
    _rewards.addAll([
      ReferralReward(id: 'rw1', providerId: 'c3', referrerId: 'u1', amount: 100, status: ReferralStatus.pending,
          createdAt: now.subtract(const Duration(days: 40))),
      ReferralReward(id: 'rw2', providerId: 'p4', referrerId: 'u1', amount: 100, status: ReferralStatus.pending,
          createdAt: now.subtract(const Duration(days: 1))),
    ]);

    users = [_customer, _poojariUser, _chefUser, _chef2User, _admin, _super,
      const Profile(id: 'u2', name: 'Ramesh Kumar', phone: '+91 98665 22222', locality: 'Maruthi Nagar'),
      const Profile(id: 'u3', name: 'Sujatha', phone: '+91 94400 33333', locality: 'Prakash Nagar')];

    // Dakshina per pooja (muhurtham-day dakshina where the poojari set one).
    void dk(String pid, String type, int d, [int? m]) =>
        (_dakshina[pid] ??= {})[type] = PoojaDakshina(providerId: pid, poojaType: type, dakshina: d, muhurthamDakshina: m);
    dk('p1', 'griha_pravesam', 5100, 7100);
    dk('p1', 'satyanarayana_vratham', 3100);
    dk('p1', 'ganapathi_homam', 4100, 5100);
    dk('p1', 'navagraha_shanti', 3600);
    dk('p2', 'griha_pravesam', 3500, 4500);
    dk('p2', 'satyanarayana_vratham', 2500);
    dk('p2', 'vastu_puja', 3000);
    dk('p3', 'vivaham', 11000, 15000);
    dk('p3', 'upanayanam', 7000);
    dk('p3', 'shashtipoorthi', 9000);
    dk('p4', 'satyanarayana_vratham', 4500);
    DateTime day(int d, [int h = 0, int m = 0]) => DateTime(now.year, now.month, now.day + d, h, m);
    // Each poojari marks his own muhurtham days.
    for (final pid in ['p1', 'p2', 'p3']) {
      _muhurtham[pid] = {dayKey(day(13)), dayKey(day(21)), dayKey(day(27))};
    }
    _unavailable['p2'] = {dayKey(day(10))};
    _unavailable['c1'] = {dayKey(day(30))};

    // Chef menus: c1 and c2 cook every Satvik and veg item; c2 and c3 also non-veg.
    final satvik = {for (final i in menuItems) if (i.diet == FoodType.satvik) i.id};
    final veg = {for (final i in menuItems) if (i.diet == FoodType.veg) i.id};
    final nonveg = {for (final i in menuItems) if (i.diet == FoodType.nonveg) i.id};
    _menus['c1'] = {...satvik, ...veg};
    _menus['c2'] = {...satvik, ...veg, ...nonveg};
    _menus['c3'] = {...satvik.take(30), ...veg, ...nonveg};
    _menus['c4'] = {...satvik.take(20)};

    _reviews.addAll([
      Review(providerId: 'p1', stars: 5, comment: 'Explained every step of the griha pravesam in Telugu.',
          createdAt: day(-12)),
      Review(providerId: 'p1', stars: 5, comment: 'On time for the muhurtham.', createdAt: day(-40)),
      Review(providerId: 'c1', stars: 5, comment: 'Pulihora and chakkera pongali tasted like temple prasadam.',
          createdAt: day(-20)),
      Review(providerId: 'c2', stars: 4, comment: 'Good food for 400 people, served quickly.', createdAt: day(-9)),
    ]);

    BookingRequest b(String id, String pid, Profile c, DateTime slot, BookingStatus st, {String? pooja, int? price}) {
      final pr = allProviders.firstWhere((x) => x.id == pid);
      final booked = st.isBooked;
      final amount = price ?? (pooja == null ? pr.baseFee : _dakshina[pid]![pooja]!.priceOn(muhurtham: isMuhurtham(pid, slot)));
      _bookingOwner[id] = c.id;
      return BookingRequest(
        id: id, providerId: pid, providerName: pr.name, providerType: pr.type,
        customerName: c.name, customerLocality: c.locality, slot: slot, status: st, price: amount,
        // Families never see a provider's number; a poojari sees the family's once booked.
        customerPhone: booked && pr.type == ProviderType.poojari ? c.phone : null,
        providerPayout: booked ? amount : null, iAmCustomer: c.id == _customer.id, providerHasApp: pr.hasApp,
        poojaType: pooja,
      );
    }
    _bookings.addAll([
      b('r1', 'p2', _customer, day(9, 9), BookingStatus.confirmed, pooja: 'griha_pravesam'),
      // An old request from before chefs moved to quotes; the admin answers for Chef Ramana (no app).
      b('r2', 'c3', _customer, day(21, 12), BookingStatus.pending),
      b('r3', 'p1', users[6], day(5, 8), BookingStatus.pending, pooja: 'satyanarayana_vratham'),
      b('r4', 'p1', users[7], day(12, 18), BookingStatus.confirmed, pooja: 'ganapathi_homam'),
      // Finished, not yet rated.
      b('r5', 'p1', _customer, day(-6, 7, 30), BookingStatus.confirmed, pooja: 'satyanarayana_vratham'),
      // Chef Ramana (registered by the demo family) cooked last week; nobody marked it done yet.
      b('r6', 'c3', users[6], day(-5, 12), BookingStatus.confirmed, price: 48000),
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
        customerName: 'Sujatha', guests: 120, maxBudget: 36000, iAmCustomer: false),
    ]);

    // A cooking request with two quotes, so the comparison screen has something to show.
    final items = [for (final i in menuItems) if (i.diet == FoodType.satvik) i.id].take(10).toList();
    final req = ChefRequest(
      id: 'cr1', customerId: 'u1', customerName: _customer.name, foodType: FoodType.satvik, plates: 150,
      functionType: 'Satyanarayana Vratham', eventAt: day(16, 12), locality: 'Ravindra Nagar',
      notes: 'Lunch after the vratham. Banana leaves please.', madi: true, naivedyamFirst: true, deadlineHours: 48,
      quoteDeadline: now.add(const Duration(hours: 30)), createdAt: now.subtract(const Duration(hours: 18)),
      items: [for (final i in items) RequestItem(itemId: i), const RequestItem(customName: 'Pesarattu')]);
    _requests.add(req);
    _invites.addAll([
      ChefInvite(requestId: 'cr1', providerId: 'c1', status: InviteStatus.quoted),
      ChefInvite(requestId: 'cr1', providerId: 'c2', status: InviteStatus.quoted),
    ]);
    _quotes.addAll([
      ChefQuote(id: 'q1', requestId: 'cr1', providerId: 'c1', perPlate: 220, total: 220 * 150,
          includes: const QuoteIncludes(groceries: true, vessels: true, servingStaff: true, leavesPlates: true),
          note: 'Cooking in madi by our own team. Naivedyam first.', updatedAt: now.subtract(const Duration(hours: 10))),
      ChefQuote(id: 'q2', requestId: 'cr1', providerId: 'c2', perPlate: 195, total: 195 * 150,
          includes: const QuoteIncludes(groceries: true, vessels: true), updatedAt: now.subtract(const Duration(hours: 4))),
    ]);
    _notify('u1', 'quote_received', {'chef': 'Chef Lakshmi Narayanan', 'function': req.functionType}, 'cr1');
    _notify('u1', 'quote_received', {'chef': 'Chef Arjun Rao', 'function': req.functionType}, 'cr1');
    for (final c in ['c1', 'c2']) {
      _notify(c, 'chef_request_new',
          {'function': req.functionType, 'plates': req.plates, 'slot': req.eventAt.toIso8601String()}, 'cr1');
    }

    // A family asked all poojaris; Pt. Venkatesh has replied, Pt. Raghavendra (p1) has not yet.
    final pr = PoojariRequest(
      id: 'pr1', customerId: 'u2', customerName: 'Ramesh Kumar', poojaType: 'satyanarayana_vratham',
      eventAt: day(18, 10), locality: 'Maruthi Nagar', notes: 'Vratham at home, about 40 people.',
      replyDeadline: now.add(const Duration(hours: 9)), createdAt: now.subtract(const Duration(hours: 3)));
    _pRequests.add(pr);
    _pInvites.addAll([
      PoojariInvite(requestId: 'pr1', providerId: 'p1', status: InviteStatus.invited),
      PoojariInvite(requestId: 'pr1', providerId: 'p2', status: InviteStatus.quoted),
    ]);
    _pReplies.add(PoojariReply(id: 'pq1', requestId: 'pr1', providerId: 'p2', dakshina: 2500,
        note: 'I will bring the vratham book.', updatedAt: now.subtract(const Duration(hours: 1))));
    _notify('p1', 'poojari_request_new', {'pooja': pr.poojaType, 'slot': pr.eventAt.toIso8601String()}, 'pr1');

    _pastEarnings.addAll(const [
      EarningEntry(source: EarningSource.emergency, providerName: 'Pt. Venkatesh Iyer', baseFee: 4550, total: 4550,
          platformCommission: 0, providerPayout: 4550),
      EarningEntry(source: EarningSource.chef, providerName: 'Chef Arjun Rao', baseFee: 62000, total: 62000,
          platformCommission: 0, providerPayout: 62000),
    ]);
  }

  ServiceProvider? _p(String id) => allProviders.where((x) => x.id == id).firstOrNull;

  // ---------------------------------------------------------------- poojaris
  @override
  List<PoojaDakshina> dakshinaFor(String providerId) {
    final list = [...?_dakshina[providerId]?.values];
    int sort(String k) => poojaType(k)?.sort ?? 999;
    list.sort((a, b) => sort(a.poojaType).compareTo(sort(b.poojaType)));
    return list;
  }

  @override
  Set<String> unavailableDays(String providerId) => _unavailable[providerId] ?? const {};

  bool _timeTaken(String providerId, DateTime when, String customerId) => _bookings.any((b) =>
      b.providerId == providerId && _bookingOwner[b.id] != customerId &&
      (b.status == BookingStatus.pending || b.status.isBooked) &&
      b.slot.difference(when).inMinutes.abs() < 180);

  @override
  Future<List<DateTime>> takenTimes(String providerId) async => [
        for (final b in _bookings)
          if (b.providerId == providerId && _bookingOwner[b.id] != me.id && b.slot.isAfter(_now())
              && (b.status == BookingStatus.pending || b.status.isBooked)) b.slot
      ];

  @override
  Future<String?> bookPoojari(String providerId, DateTime when, String poojaType) async {
    final p = providers.where((x) => x.id == providerId).firstOrNull;
    if (p == null) return 'This provider is not available.';
    if (p.type == ProviderType.chef) return 'Chefs are booked through a cooking request.';
    if (!when.isAfter(_now())) return 'Pick a future date and time.';
    final d = _dakshina[p.id]?[poojaType];
    if (d == null) return 'This poojari does not perform this pooja.';
    if (unavailableDays(p.id).contains(dayKey(when))) return 'The poojari is not available on this date.';
    if (_timeTaken(p.id, when, me.id)) return 'This time is already booked. Please choose another time.';
    final id = _id();
    _bookingOwner[id] = me.id;
    _bookings.insert(0, BookingRequest(
      id: id, providerId: p.id, providerName: p.name, providerType: p.type, customerName: me.name,
      customerLocality: me.locality, slot: when, status: BookingStatus.pending,
      price: d.priceOn(muhurtham: isMuhurtham(p.id, when)), providerHasApp: p.hasApp, poojaType: poojaType));
    _notify(p.userId, 'booking_new', {'pooja': poojaType, 'slot': when.toIso8601String()}, id);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> giveExtraDakshina(String bookingId, int amount) async {
    final b = _bookings.where((x) => x.id == bookingId).firstOrNull;
    if (amount < 0 || amount > 100000) return 'Enter an amount up to ₹1,00,000.';
    if (b == null || _bookingOwner[b.id] != me.id || !b.status.isBooked || b.providerType != ProviderType.poojari) {
      return 'Extra dakshina can be offered on a confirmed poojari booking.';
    }
    b.extraDakshina = amount;
    if (amount > 0) {
      _notify(_p(b.providerId)?.userId, 'extra_dakshina', {'amount': amount, 'slot': b.slot.toIso8601String()}, b.id);
    }
    notifyListeners();
    return null;
  }

  // ---------------------------------------------------------------- ask all poojaris
  List<({String providerId, int dakshina})> _matchPoojaris(String pooja, DateTime at, String customerId) {
    final out = <({String providerId, int dakshina})>[];
    final list = providers.where((p) => p.type == ProviderType.poojari && p.hasApp).toList()
      ..sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    for (final p in list) {
      final d = _dakshina[p.id]?[pooja];
      if (d == null || unavailableDays(p.id).contains(dayKey(at)) || _timeTaken(p.id, at, customerId)) continue;
      out.add((providerId: p.id, dakshina: d.priceOn(muhurtham: isMuhurtham(p.id, at))));
    }
    return out;
  }

  @override
  Future<List<({String providerId, int dakshina})>> matchingPoojaris(String poojaType, DateTime at) async =>
      _matchPoojaris(poojaType, at, me.id);

  @override
  Future<String?> createPoojariRequest(PoojariRequestDraft d) async {
    final now = _now();
    final problem = poojariRequestProblem(d, now);
    if (problem != null) return problem;
    if (poojaType(d.poojaType) == null) return 'Choose the pooja.';
    if (myPoojariRequests.where((r) => r.status == ChefRequestStatus.open).length >= 3) {
      return 'You already have 3 open requests to poojaris.';
    }
    final matches = _matchPoojaris(d.poojaType, d.eventAt, me.id);
    if (matches.isEmpty) return 'No poojari is free for this pooja at that time. Try another date.';
    final r = PoojariRequest(
      id: _id(), customerId: me.id, customerName: me.name, poojaType: d.poojaType, eventAt: d.eventAt,
      locality: d.locality, notes: d.notes.trim(), replyDeadline: now.add(const Duration(hours: poojariReplyHours)),
      createdAt: now, invitedCount: matches.length);
    _pRequests.insert(0, r);
    for (final m in matches) {
      _pInvites.add(PoojariInvite(requestId: r.id, providerId: m.providerId, status: InviteStatus.invited));
      _notify(_p(m.providerId)?.userId, 'poojari_request_new',
          {'pooja': r.poojaType, 'slot': r.eventAt.toIso8601String()}, r.id);
    }
    notifyListeners();
    if (_simulate) _simulateReplies(r, {for (final m in matches) m.providerId: m.dakshina});
    return null;
  }

  /// Demo: the other poojaris reply a few seconds later with their own dakshina.
  void _simulateReplies(PoojariRequest r, Map<String, int> listed) {
    var delay = 3;
    for (final inv in _pInvites.where((i) => i.requestId == r.id && i.providerId != 'p1').toList()) {
      delay += 3;
      _timers.add(Timer(Duration(seconds: delay), () {
        if (!r.takesReplies(_now()) || inv.status != InviteStatus.invited) return;
        _putReply(r, inv.providerId, listed[inv.providerId] ?? 2100, '');
        notifyListeners();
      }));
    }
  }

  void _putReply(PoojariRequest r, String pid, int dakshina, String note) {
    _pReplies.removeWhere((q) => q.requestId == r.id && q.providerId == pid);
    _pReplies.add(PoojariReply(id: _id(), requestId: r.id, providerId: pid, dakshina: dakshina, note: note.trim(),
        updatedAt: _now()));
    _pInvites.firstWhere((i) => i.requestId == r.id && i.providerId == pid).status = InviteStatus.quoted;
    _notify(r.customerId, 'poojari_reply', {'poojari': _p(pid)?.name ?? '', 'pooja': r.poojaType}, r.id);
  }

  @override
  List<PoojariRequest> get myPoojariRequests => _pRequests.where((r) => r.customerId == me.id).toList();

  @override
  List<PoojariRequest> get poojariInbox {
    final mine = myListing?.id;
    if (mine == null) return const [];
    final ids = {for (final i in _pInvites) if (i.providerId == mine) i.requestId};
    return _pRequests.where((r) => ids.contains(r.id)).toList();
  }

  bool _ownsPoojariRequest(String id) => isAdmin || _pRequests.any((r) => r.id == id && r.customerId == me.id);

  @override
  PoojariRequest? poojariRequest(String id) {
    final r = _pRequests.where((x) => x.id == id).firstOrNull;
    if (r == null) return null;
    if (_ownsPoojariRequest(id)) {
      r.invitedCount = _pInvites.where((i) => i.requestId == id).length;
      return r;
    }
    return myPoojariInviteStatus(id) == null ? null : r;
  }

  @override
  List<PoojariReply> repliesFor(String requestId) {
    final all = _pReplies.where((q) => q.requestId == requestId);
    if (_ownsPoojariRequest(requestId)) return all.toList();
    return all.where((q) => q.providerId == myListing?.id).toList();   // sealed
  }

  @override
  InviteStatus? myPoojariInviteStatus(String requestId) =>
      _pInvites.where((i) => i.requestId == requestId && i.providerId == myListing?.id).firstOrNull?.status;

  @override
  Future<String?> replyPoojariRequest(String requestId, int dakshina, String note) async {
    final mine = myListing?.id;
    final r = _pRequests.where((x) => x.id == requestId).firstOrNull;
    final inv = _pInvites.where((i) => i.requestId == requestId && i.providerId == mine).firstOrNull;
    if (mine == null || r == null || inv == null) return 'This request was not sent to you.';
    if (r.status != ChefRequestStatus.open) return 'This request is closed.';
    if (inv.status != InviteStatus.invited && inv.status != InviteStatus.quoted) return 'You have declined this request.';
    if (!_now().isBefore(r.replyDeadline)) return 'The reply time has ended.';
    if (dakshina < 1 || dakshina > 1000000) return 'Enter your dakshina.';
    if (hasContactInfo(note)) return contactInfoMessage;
    _putReply(r, mine, dakshina, note);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> declinePoojariRequest(String requestId) async {
    final r = _pRequests.where((x) => x.id == requestId).firstOrNull;
    if (r == null || r.status != ChefRequestStatus.open) return 'This request is closed.';
    final inv = _pInvites.where((i) => i.requestId == requestId && i.providerId == myListing?.id
        && (i.status == InviteStatus.invited || i.status == InviteStatus.quoted)).firstOrNull;
    if (inv == null) return 'This request was not sent to you.';
    inv.status = InviteStatus.declined;
    _pReplies.removeWhere((q) => q.requestId == requestId && q.providerId == inv.providerId);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> selectPoojariReply(String replyId) async {
    final q = _pReplies.where((x) => x.id == replyId).firstOrNull;
    final r = q == null ? null : _pRequests.where((x) => x.id == q.requestId && x.customerId == me.id).firstOrNull;
    if (q == null || r == null) return 'Reply not found.';
    if (r.status != ChefRequestStatus.open || !r.eventAt.isAfter(_now())) return 'This request is closed.';
    if (unavailableDays(q.providerId).contains(dayKey(r.eventAt)) || _timeTaken(q.providerId, r.eventAt, me.id)) {
      return 'This poojari is no longer free at that time. Please choose another.';
    }
    final p = _p(q.providerId)!;
    final id = _id();
    _bookingOwner[id] = me.id;
    _bookings.insert(0, BookingRequest(
      id: id, providerId: p.id, providerName: p.name, providerType: ProviderType.poojari, customerName: me.name,
      customerLocality: me.locality, slot: r.eventAt, status: BookingStatus.confirmed, price: q.dakshina,
      providerPayout: q.dakshina, customerPhone: me.phone, providerHasApp: p.hasApp, poojaType: r.poojaType,
      poojariRequestId: r.id));
    _pastEarnings.insert(0, EarningEntry(source: EarningSource.standard, providerName: p.name, baseFee: q.dakshina,
        total: q.dakshina, platformCommission: 0, providerPayout: q.dakshina));
    r
      ..status = ChefRequestStatus.booked
      ..selectedReplyId = q.id
      ..bookingId = id;
    for (final i in _pInvites.where((i) => i.requestId == r.id)) {
      final user = _p(i.providerId)?.userId;
      if (i.providerId == q.providerId) {
        i.status = InviteStatus.selected;
        _notify(user, 'poojari_selected',
            {'pooja': r.poojaType, 'slot': r.eventAt.toIso8601String(), 'dakshina': q.dakshina}, id);
      } else if (i.status == InviteStatus.invited || i.status == InviteStatus.quoted) {
        i.status = InviteStatus.notSelected;
        _notify(user, 'poojari_not_selected', {'pooja': r.poojaType}, r.id);
      }
    }
    notifyListeners();
    return null;
  }

  @override
  Future<String?> cancelPoojariRequest(String requestId) async {
    final r = _pRequests.where((x) => x.id == requestId && x.customerId == me.id).firstOrNull;
    if (r == null || r.status != ChefRequestStatus.open) return 'This request is closed.';
    r.status = ChefRequestStatus.cancelled;
    for (final i in _pInvites.where((i) => i.requestId == r.id
        && (i.status == InviteStatus.invited || i.status == InviteStatus.quoted))) {
      _notify(_p(i.providerId)?.userId, 'poojari_request_cancelled', {'pooja': r.poojaType}, r.id);
    }
    notifyListeners();
    return null;
  }

  // ---------------------------------------------------------------- family
  @override
  List<BookingRequest> get myBookings => _bookings.where((b) => _bookingOwner[b.id] == me.id).toList();

  @override
  Future<String?> cancelBooking(String requestId) async {
    final b = _bookings.firstWhere((x) => x.id == requestId);
    if (_bookingOwner[b.id] != me.id || (b.status != BookingStatus.pending && b.status != BookingStatus.confirmed)) {
      return 'This booking cannot be cancelled here.';
    }
    b.status = BookingStatus.cancelled;
    notifyListeners();
    return null;
  }

  @override
  List<Review> reviewsFor(String providerId) =>
      _reviews.where((r) => r.providerId == providerId).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<String?> addReview(String bookingId, int stars, String comment) async {
    final b = _bookings.where((x) => x.id == bookingId).firstOrNull;
    if (b == null || _bookingOwner[b.id] != me.id || !b.status.isBooked) {
      return 'You can rate only your own confirmed bookings.';
    }
    if (b.slot.isAfter(_now())) return 'You can rate after the function.';
    if (stars < 1 || stars > 5) return 'Choose 1 to 5 stars.';
    b.reviewed = true;
    _reviews.add(Review(providerId: b.providerId, stars: stars, comment: comment.trim(), createdAt: _now()));
    final all = reviewsFor(b.providerId);
    final avg = all.fold(0, (s, r) => s + r.stars) / all.length;
    final p = _p(b.providerId);
    if (p != null) {
      _replace(p.copyWith(rating: (avg * 10).round() / 10, reviewCount: p.reviewCount + 1));
    }
    notifyListeners();
    return null;
  }

  @override
  Future<String?> markFunctionDone(String id) async {
    final now = _now();
    const notYet = 'This can be marked done after the function, on a confirmed booking.';
    final b = _bookings.where((x) => x.id == id).firstOrNull;
    if (b != null) {
      if ((_bookingOwner[b.id] != me.id && !isAdmin) || !b.status.isBooked || !b.slot.isBefore(now) || b.doneAt != null) {
        return notYet;
      }
      b.doneAt = now;
    } else {
      final e = _emergencies.where((x) => x.id == id).firstOrNull;
      if (e == null || (_emergencyOwner[e.id] != me.id && !isAdmin) || e.status != EmergencyStatus.accepted
          || !e.neededAt.isBefore(now) || e.doneAt != null) {
        return notYet;
      }
      e.doneAt = now;
    }
    _awardReferrals();
    notifyListeners();
    return null;
  }

  /// Same as the database: a reward is earned once a booking of that
  /// (approved) provider is marked done.
  void _awardReferrals() {
    for (final r in _rewards.where((r) => r.status == ReferralStatus.pending)) {
      final p = _p(r.providerId);
      if (p == null || !p.verified) continue;
      final done = _bookings.any((b) => b.providerId == p.id && b.status.isBooked && b.doneAt != null)
          || _emergencies.any((e) => e.providerId == p.id && e.status == EmergencyStatus.accepted && e.doneAt != null);
      if (done) r.status = ReferralStatus.earned;
    }
  }

  @override
  List<BookingRequest> get bookingsToConfirmDone {
    if (!isAdmin) return const [];
    final pending = {for (final r in _rewards) if (r.status == ReferralStatus.pending) r.providerId};
    return _bookings.where((b) => pending.contains(b.providerId) && b.status.isBooked
        && b.slot.isBefore(_now()) && b.doneAt == null).toList();
  }

  // ---------------------------------------------------------------- chefs
  @override
  Set<String> chefMenu(String providerId) => _menus[providerId] ?? const {};

  @override
  List<WorkPhoto> workPhotos(String providerId) => _photos.where((x) => x.providerId == providerId).toList();

  bool _chefBusy(String providerId, DateTime at) => _bookings.any((b) => b.providerId == providerId &&
      (b.status == BookingStatus.pending || b.status.isBooked) && dayKey(b.slot) == dayKey(at));

  List<ChefMatch> _match(FoodType food, int plates, DateTime at, List<String> items) {
    final out = <(ChefMatch, ServiceProvider)>[];
    for (final p in providers) {
      if (p.type != ProviderType.chef || (p.maxPlates ?? 0) < plates || !p.cooks(food)) continue;
      if (unavailableDays(p.id).contains(dayKey(at)) || _chefBusy(p.id, at)) continue;
      final menu = chefMenu(p.id);
      final missing = [for (final i in items) if (!menu.contains(i)) i];
      out.add((ChefMatch(providerId: p.id, matched: items.length - missing.length, total: items.length, missing: missing), p));
    }
    out.sort((a, b) {
      final m = b.$1.matched.compareTo(a.$1.matched);
      if (m != 0) return m;
      return (b.$2.rating ?? 0).compareTo(a.$2.rating ?? 0);
    });
    return [for (final x in out) x.$1];
  }

  @override
  Future<List<ChefMatch>> matchingChefs(FoodType food, int plates, DateTime at, List<String> itemIds) async =>
      _match(food, plates, at, itemIds);

  @override
  Future<String?> createChefRequest(ChefRequestDraft d) async {
    final now = _now();
    final problem = chefRequestProblem(d, now, menuItems);
    if (problem != null) return problem;
    final ok = {for (final m in _match(d.foodType, d.plates, d.eventAt, d.itemIds)) m.providerId};
    if (d.chefIds.any((c) => !ok.contains(c))) return 'Some selected chefs are not available for this request.';
    if (myChefRequests.where((r) => r.status == ChefRequestStatus.open).length >= 5) {
      return 'You already have 5 open cooking requests.';
    }
    final satvik = d.foodType == FoodType.satvik;
    final r = ChefRequest(
      id: _id(), customerId: me.id, customerName: me.name, foodType: d.foodType, plates: d.plates,
      functionType: d.functionType.trim(), eventAt: d.eventAt, locality: d.locality, notes: d.notes,
      madi: satvik && d.madi, naivedyamFirst: satvik && d.naivedyamFirst, deadlineHours: d.deadlineHours,
      quoteDeadline: now.add(Duration(hours: d.deadlineHours)), createdAt: now,
      fromBookingId: myBookings.any((b) => b.id == d.fromBookingId) ? d.fromBookingId : null,
      items: [
        for (final i in d.itemIds) RequestItem(itemId: i),
        for (final c in d.customItems) RequestItem(customName: c.trim()),
      ],
    );
    _requests.insert(0, r);
    for (final c in d.chefIds.toSet()) {
      _invites.add(ChefInvite(requestId: r.id, providerId: c, status: InviteStatus.invited));
      _notify(_p(c)?.userId, 'chef_request_new',
          {'function': r.functionType, 'plates': r.plates, 'slot': r.eventAt.toIso8601String()}, r.id);
    }
    notifyListeners();
    if (_simulate) _simulateQuotes(r);
    return null;
  }

  /// Demo: the invited chefs quote a few seconds later.
  void _simulateQuotes(ChefRequest r) {
    final rand = Random();
    var delay = 4;
    for (final inv in _invites.where((i) => i.requestId == r.id).toList()) {
      delay += 3 + rand.nextInt(4);
      _timers.add(Timer(Duration(seconds: delay), () {
        if (!r.takesQuotes(_now()) || inv.status != InviteStatus.invited) return;
        final per = rules.minPerPlate(r.foodType) + 20 + rand.nextInt(16) * 5;
        _putQuote(r, inv.providerId, per,
            QuoteIncludes(groceries: true, vessels: rand.nextBool(), servingStaff: rand.nextBool(), leavesPlates: true), '');
        notifyListeners();
      }));
    }
  }

  @override
  List<ChefRequest> get myChefRequests => _requests.where((r) => r.customerId == me.id).toList();

  @override
  List<ChefRequest> get chefInbox {
    final mine = myListing?.id;
    if (mine == null) return const [];
    final ids = {for (final i in _invites) if (i.providerId == mine) i.requestId};
    return _requests.where((r) => ids.contains(r.id)).toList();
  }

  @override
  ChefRequest? chefRequest(String id) {
    final r = _requests.where((x) => x.id == id).firstOrNull;
    if (r == null) return null;
    final visible = r.customerId == me.id || isAdmin || invitesFor(id).isNotEmpty;
    return visible ? r : null;
  }

  bool _isFamilyOrAdmin(String requestId) =>
      isAdmin || _requests.any((r) => r.id == requestId && r.customerId == me.id);

  @override
  List<ChefQuote> quotesFor(String requestId) {
    final all = _quotes.where((q) => q.requestId == requestId);
    if (_isFamilyOrAdmin(requestId)) return all.toList();
    // Sealed: a chef sees only their own quote.
    return all.where((q) => q.providerId == myListing?.id).toList();
  }

  @override
  List<ChefInvite> invitesFor(String requestId) {
    final all = _invites.where((i) => i.requestId == requestId);
    if (_isFamilyOrAdmin(requestId)) return all.toList();
    return all.where((i) => i.providerId == myListing?.id).toList();
  }

  /// The listing that acts: my own, or (admins) a chef who has no app yet.
  String? _actingChef(String? providerId) {
    if (providerId == null || providerId == myListing?.id) return myListing?.id;
    final p = _p(providerId);
    return isAdmin && p != null && !p.hasApp ? providerId : null;
  }

  void _putQuote(ChefRequest r, String chef, int perPlate, QuoteIncludes inc, String note) {
    _quotes.removeWhere((q) => q.requestId == r.id && q.providerId == chef);
    _quotes.add(ChefQuote(id: _id(), requestId: r.id, providerId: chef, perPlate: perPlate, total: perPlate * r.plates,
        includes: inc, note: note.trim(), updatedAt: _now()));
    _invites.firstWhere((i) => i.requestId == r.id && i.providerId == chef).status = InviteStatus.quoted;
    _notify(r.customerId, 'quote_received', {'chef': _p(chef)?.name ?? '', 'function': r.functionType}, r.id);
  }

  @override
  Future<String?> submitQuote(String requestId, int perPlate, QuoteIncludes includes, String note,
      {String? providerId}) async {
    final chef = _actingChef(providerId);
    if (chef == null) return 'Not allowed.';
    final r = _requests.where((x) => x.id == requestId).firstOrNull;
    final inv = _invites.where((i) => i.requestId == requestId && i.providerId == chef).firstOrNull;
    if (r == null || inv == null) return 'You were not asked to quote on this request.';
    if (r.status != ChefRequestStatus.open) return 'This request is closed.';
    if (inv.status != InviteStatus.invited && inv.status != InviteStatus.quoted) return 'You have declined this request.';
    if (!_now().isBefore(r.quoteDeadline)) return 'The quote deadline has passed.';
    if (r.foodType == FoodType.satvik && !(_p(chef)?.pureSatvik ?? false)) {
      return 'Only Pure Satvik chefs can quote on this request.';
    }
    final min = rules.minPerPlate(r.foodType);
    if (perPlate < min) return 'The minimum is ${formatInr(min)} per plate for this food type. Please quote at least that.';
    if (hasContactInfo(note)) return contactInfoMessage;
    _putQuote(r, chef, perPlate, includes, note);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> declineChefRequest(String requestId, {String? providerId}) async {
    final chef = _actingChef(providerId);
    if (chef == null) return 'Not allowed.';
    final r = _requests.where((x) => x.id == requestId).firstOrNull;
    if (r == null || r.status != ChefRequestStatus.open) return 'This request is closed.';
    final inv = _invites.where((i) => i.requestId == requestId && i.providerId == chef
        && (i.status == InviteStatus.invited || i.status == InviteStatus.quoted)).firstOrNull;
    if (inv == null) return 'You were not asked to quote on this request.';
    inv.status = InviteStatus.declined;
    _quotes.removeWhere((q) => q.requestId == requestId && q.providerId == chef);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> extendDeadline(String requestId) async {
    final r = _requests.where((x) => x.id == requestId && x.customerId == me.id).firstOrNull;
    if (r == null || r.status != ChefRequestStatus.open) return 'This request is closed.';
    if (r.extended) return 'The deadline can be extended only once.';
    final now = _now();
    final next = (r.quoteDeadline.isAfter(now) ? r.quoteDeadline : now).add(Duration(hours: r.deadlineHours));
    if (!next.isBefore(r.eventAt)) return 'The deadline cannot go past the function.';
    r
      ..quoteDeadline = next
      ..extended = true;
    for (final i in _invites.where((i) => i.requestId == r.id
        && (i.status == InviteStatus.invited || i.status == InviteStatus.quoted))) {
      _notify(_p(i.providerId)?.userId, 'deadline_extended',
          {'function': r.functionType, 'deadline': next.toIso8601String()}, r.id);
    }
    notifyListeners();
    return null;
  }

  @override
  Future<String?> selectQuote(String quoteId) async {
    final q = _quotes.where((x) => x.id == quoteId).firstOrNull;
    final r = q == null ? null : _requests.where((x) => x.id == q.requestId && x.customerId == me.id).firstOrNull;
    if (q == null || r == null) return 'Quote not found.';
    if (r.status != ChefRequestStatus.open) return 'This request is closed.';
    if (_chefBusy(q.providerId, r.eventAt)) return 'This chef is no longer free on that date. Please choose another quote.';
    final chef = _p(q.providerId)!;
    final split = CommissionSplit.of(price: q.total, commissionPercent: rules.standardCommissionPercent);
    final id = _id();
    _bookingOwner[id] = me.id;
    _bookings.insert(0, BookingRequest(
      id: id, providerId: chef.id, providerName: chef.name, providerType: ProviderType.chef, customerName: me.name,
      customerLocality: me.locality, slot: r.eventAt, status: BookingStatus.confirmed, price: q.total,
      // No numbers either way: Shubhakaryam connects the family and the chef.
      providerPayout: split.providerPayout, providerHasApp: chef.hasApp, chefRequestId: r.id));
    _pastEarnings.insert(0, EarningEntry(source: EarningSource.chef, providerName: chef.name, baseFee: q.total,
        total: q.total, platformCommission: split.platformCommission, providerPayout: split.providerPayout));
    r
      ..status = ChefRequestStatus.booked
      ..selectedQuoteId = q.id
      ..bookingId = id;
    for (final i in _invites.where((i) => i.requestId == r.id)) {
      final user = _p(i.providerId)?.userId;
      if (i.providerId == q.providerId) {
        i.status = InviteStatus.selected;
        _notify(user, 'chef_selected',
            {'function': r.functionType, 'slot': r.eventAt.toIso8601String(), 'total': q.total}, r.id);
      } else if (i.status == InviteStatus.invited || i.status == InviteStatus.quoted) {
        i.status = InviteStatus.notSelected;
        _notify(user, 'chef_not_selected', {'function': r.functionType}, r.id);
      }
    }
    notifyListeners();
    return null;
  }

  @override
  Future<String?> cancelChefRequest(String requestId) async {
    final r = _requests.where((x) => x.id == requestId && x.customerId == me.id).firstOrNull;
    if (r == null || r.status != ChefRequestStatus.open) return 'This request is closed.';
    r.status = ChefRequestStatus.cancelled;
    for (final i in _invites.where((i) => i.requestId == r.id
        && (i.status == InviteStatus.invited || i.status == InviteStatus.quoted))) {
      _notify(_p(i.providerId)?.userId, 'chef_request_cancelled', {'function': r.functionType}, r.id);
    }
    notifyListeners();
    return null;
  }

  // ---------------------------------------------------------------- notifications
  @override
  List<AppNotification> get notifications => [for (final (u, n) in _notes) if (u == me.id) n];

  @override
  Future<void> markNotificationsRead() async {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------- emergency
  @override
  Map<ProviderType, ({int ready, int fromPrice})> get emergencyReady {
    final out = <ProviderType, ({int ready, int fromPrice})>{};
    for (final t in ProviderType.values) {
      final ready = providers.where((p) => p.type == t && p.emergencyAvailable
          && (t == ProviderType.poojari ? p.emergencyDakshina : p.emergencyPlateRate) != null).toList();
      if (ready.isEmpty) continue;
      out[t] = (
        ready: ready.length,
        fromPrice: ready.map((p) => (t == ProviderType.chef ? p.emergencyPlateRate : p.emergencyDakshina)!).reduce(min),
      );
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
    if (d.type == ProviderType.chef && (d.guests ?? 0) <= 0) return 'Enter the number of guests.';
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
    if (_simulate) {
      _timers.add(Timer(const Duration(seconds: 8), () {
        final cands = providers.where((p) {
          final price = rules.emergencyPriceFor(p, guests: d.guests);
          return p.type == d.type && p.emergencyAvailable && p.id != 'p1' && p.id != 'c1' && price != null
              && (d.maxBudget == null || price <= d.maxBudget!);
        });
        if (e.status != EmergencyStatus.open || cands.isEmpty) return;
        _accept(e, cands.first);
      }));
    }
    return null;
  }

  void _accept(EmergencyRequest e, ServiceProvider p) {
    final price = rules.emergencyPriceFor(p, guests: e.guests)!;
    final s = CommissionSplit.of(price: price, commissionPercent: rules.emergencyCommissionPercent(p.type));
    e
      ..status = EmergencyStatus.accepted
      ..providerId = p.id
      ..providerName = p.name
      // A poojari sees the family's number; chefs never (Shubhakaryam connects them).
      ..customerPhone = p.type == ProviderType.poojari
          ? users.where((u) => u.id == _emergencyOwner[e.id]).firstOrNull?.phone
          : null
      ..price = s.total
      ..providerPayout = s.providerPayout;
    _pastEarnings.insert(0, EarningEntry(source: EarningSource.emergency, providerName: p.name, baseFee: price,
        total: s.total, platformCommission: s.platformCommission, providerPayout: s.providerPayout));
    _notify(_emergencyOwner[e.id], 'emergency_accepted', {'provider': p.name, 'price': price}, e.id);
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
    if (p.type == ProviderType.chef && (hasContactInfo(p.name) || hasContactInfo(p.specialities))) {
      return contactInfoMessage;
    }
    final old = myListing;
    final listing = ServiceProvider(
      id: old?.id ?? me.id, userId: me.id, type: p.type, name: p.name, specialities: p.specialities,
      languages: p.languages, city: p.city, baseFee: old?.baseFee ?? p.expectedFee ?? p.baseFee,
      expectedFee: p.expectedFee ?? p.baseFee,
      availableDays: p.availableDays, idProofPath: p.idProofPath ?? _pendingIdProof ?? old?.idProofPath,
      verified: old?.verified ?? false,
      emergencyAvailable: old?.emergencyAvailable ?? false,
      photoUrl: old?.photoUrl, photoBytes: pendingPhoto ?? old?.photoBytes,
      rating: old?.rating, completedBookings: old?.completedBookings ?? 0, reviewCount: old?.reviewCount ?? 0,
      addedBy: old?.addedBy, experienceYears: p.experienceYears, maxPlates: old?.maxPlates,
      servesVeg: old?.servesVeg ?? true, servesNonveg: old?.servesNonveg ?? false, pureSatvik: old?.pureSatvik ?? false,
      emergencyPlateRate: old?.emergencyPlateRate, emergencyDakshina: old?.emergencyDakshina);
    allProviders.removeWhere((x) => x.id == listing.id);
    allProviders.add(listing);
    final loc = pendingLocation;
    if (loc != null || _private[listing.id] == null) {
      _private[listing.id] = ProviderPrivate(providerId: listing.id, phone: _private[listing.id]?.phone ?? me.phone,
          location: loc ?? _private[listing.id]?.location, callConfirmed: _private[listing.id]?.callConfirmed ?? false);
    }
    notifyListeners();
    return null;
  }

  void _replace(ServiceProvider p) {
    final i = allProviders.indexWhere((x) => x.id == p.id);
    allProviders[i] = p;
    notifyListeners();
  }

  bool _mayEdit(String providerId) => isAdmin || providerId == myListing?.id;

  @override
  Future<String?> setDakshina(String providerId, String poojaType, int? dakshina, int? muhurthamDakshina) async {
    final p = _p(providerId);
    if (p == null || !maySetDakshina(p)) return 'The poojari sets his own dakshina.';
    if (dakshina == null) {
      _dakshina[providerId]?.remove(poojaType);
    } else {
      if (dakshina <= 0) return 'Enter the dakshina.';
      if (muhurthamDakshina != null && muhurthamDakshina < dakshina) {
        return 'Muhurtham day dakshina must be at least the normal dakshina.';
      }
      (_dakshina[providerId] ??= {})[poojaType] = PoojaDakshina(providerId: providerId, poojaType: poojaType,
          dakshina: dakshina, muhurthamDakshina: muhurthamDakshina);
    }
    // The list shows "dakshina from": the lowest.
    final low = lowestDakshina(providerId);
    if (low != null) _replace(_p(providerId)!.copyWith(baseFee: low));
    notifyListeners();
    return null;
  }

  @override
  Future<String?> setMuhurthamDay(String providerId, DateTime day, bool on) async {
    final p = _p(providerId);
    if (p == null || !maySetDakshina(p)) return 'The poojari sets his own dakshina.';
    final days = _muhurtham[providerId] ??= {};
    on ? days.add(dayKey(day)) : days.remove(dayKey(day));
    notifyListeners();
    return null;
  }

  @override
  Future<String?> setEmergencyDakshina(int? amount) async {
    final l = myListing;
    if (l == null || l.type != ProviderType.poojari) return 'The poojari sets his own dakshina.';
    if (amount != null && (amount < 1 || amount > 1000000)) return 'Enter your dakshina.';
    _replace(l.copyWith(emergencyDakshina: amount, clearEmergencyDakshina: amount == null));
    return null;
  }

  @override
  Future<String?> setUnavailable(String providerId, DateTime day, bool unavailable) async {
    if (!_mayEdit(providerId)) return 'Not allowed.';
    final days = _unavailable[providerId] ??= {};
    unavailable ? days.add(dayKey(day)) : days.remove(dayKey(day));
    notifyListeners();
    return null;
  }

  @override
  Future<String?> setChefMenu(String providerId, Set<String> itemIds) async {
    final p = _p(providerId);
    if (p == null || !_mayEdit(providerId) || p.type != ProviderType.chef) return 'Not allowed.';
    _menus[providerId] = {...itemIds};
    notifyListeners();
    return null;
  }

  @override
  Future<String?> setChefDetails(String providerId,
      {required int? maxPlates, required bool veg, required bool nonveg, required bool satvik,
      required int? emergencyPlateRate}) async {
    final p = _p(providerId);
    if (p == null || !_mayEdit(providerId) || p.type != ProviderType.chef) return 'Not allowed.';
    if (maxPlates != null && (maxPlates < 10 || maxPlates > 10000)) return 'Enter the number of plates (10 to 10,000).';
    // Pure Satvik is a promise to families: a new claim is checked again.
    final recheck = satvik && !p.pureSatvik && p.verified && !isAdmin;
    _replace(p.copyWith(maxPlates: maxPlates, clearMaxPlates: maxPlates == null, servesVeg: veg, servesNonveg: nonveg,
        pureSatvik: satvik, emergencyPlateRate: emergencyPlateRate, clearEmergencyRate: emergencyPlateRate == null,
        verified: recheck ? false : null));
    return null;
  }

  @override
  Future<String?> addWorkPhoto(String providerId, Uint8List bytes, String fileName) async {
    if (!_mayEdit(providerId)) return 'Not allowed.';
    if (workPhotos(providerId).length >= 12) return 'You can add up to 12 photos.';
    _photos.add(WorkPhoto(id: _id(), providerId: providerId, bytes: bytes));
    notifyListeners();
    return null;
  }

  @override
  Future<String?> removeWorkPhoto(WorkPhoto photo) async {
    if (!_mayEdit(photo.providerId)) return 'Not allowed.';
    _photos.removeWhere((x) => x.id == photo.id);
    notifyListeners();
    return null;
  }

  @override
  Future<String?> respondToRequest(String requestId, bool accept) async {
    final b = _bookings.firstWhere((x) => x.id == requestId);
    final provider = _p(b.providerId);
    final allowed = b.providerId == myListing?.id || (isAdmin && provider != null && !provider.hasApp);
    if (b.status != BookingStatus.pending || !allowed) return 'Request not found or already answered.';
    b.status = accept ? BookingStatus.confirmed : BookingStatus.declined;
    if (accept) {
      final s = CommissionSplit.of(price: b.price, commissionPercent: rules.commissionPercent(b.providerType));
      b.providerPayout = s.providerPayout;
      if (b.providerType == ProviderType.poojari) {
        b.customerPhone = users.where((u) => u.id == _bookingOwner[b.id]).firstOrNull?.phone;
      }
      _pastEarnings.insert(0, EarningEntry(source: EarningSource.standard, providerName: b.providerName,
          baseFee: b.price, total: b.price, platformCommission: s.platformCommission, providerPayout: s.providerPayout));
    }
    _notify(_bookingOwner[b.id], accept ? 'booking_confirmed' : 'booking_declined',
        {'provider': b.providerName, 'slot': b.slot.toIso8601String()}, b.id);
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
    final price = rules.emergencyPriceFor(l, guests: e.guests);
    if (price == null) {
      return l.type == ProviderType.chef ? 'Set your emergency rate per plate first.' : 'Set your emergency dakshina first.';
    }
    if (l.type == ProviderType.chef && l.maxPlates != null && (e.guests ?? 0) > l.maxPlates!) {
      return 'This is more plates than your maximum.';
    }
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
      final problem = listingProblem(p, _private[providerId], hasDakshina: dakshinaFor(providerId).isNotEmpty);
      if (problem != null) return problem;
    }
    _replace(p.copyWith(verified: verified));
    return null;
  }

  @override
  Future<String?> setBaseFee(String providerId, int fee) async {
    if (_p(providerId)?.type == ProviderType.poojari) return 'The poojari sets his own dakshina.';
    if (!isSuperAdmin) return 'Only the super admin can set prices.';
    if (fee <= 0) return 'Enter a price above ₹0.';
    _replace(allProviders.firstWhere((x) => x.id == providerId).copyWith(baseFee: fee));
    return null;
  }

  @override
  Future<String?> updateRules(AppRules r) async {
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

  @override
  Future<String?> saveMenuCategory(MenuCategory c) async {
    if (!isAdmin) return 'Admins only.';
    if (c.nameEn.trim().isEmpty) return 'Enter the name.';
    final i = menuCategories.indexWhere((x) => x.id == c.id);
    if (i < 0 || c.id.isEmpty) {
      menuCategories.add(MenuCategory(id: _id(), nameEn: c.nameEn.trim(), nameTe: c.nameTe.trim(),
          sort: menuCategories.length + 1));
    } else {
      menuCategories[i] = c;
    }
    notifyListeners();
    return null;
  }

  @override
  Future<String?> saveMenuItem(MenuItem it) async {
    if (!isAdmin) return 'Admins only.';
    if (it.nameEn.trim().isEmpty) return 'Enter the name.';
    final i = menuItems.indexWhere((x) => x.id == it.id);
    if (i < 0 || it.id.isEmpty) {
      menuItems.add(MenuItem(id: _id(), categoryId: it.categoryId, nameEn: it.nameEn.trim(), nameTe: it.nameTe.trim(),
          diet: it.diet, sort: 100 + menuItems.length));
    } else {
      menuItems[i] = it;
    }
    notifyListeners();
    return null;
  }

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
    if (d.type == ProviderType.poojari && d.dakshina.isEmpty) return 'Enter the dakshina for at least one pooja.';
    if (d.type == ProviderType.chef && d.expectedFee <= 0) return 'Enter the expected fee.';
    if (d.dakshina.values.any((v) => v < 1 || v > 1000000)) return 'Enter the dakshina.';
    if (!d.location.inIndia) return 'Location must be in India. Turn on location and try again.';
    final today = _rewards.where((r) => r.referrerId == me.id && _now().difference(r.createdAt).inHours < 24);
    if (today.length >= 10) return 'You can register up to 10 people a day.';

    final id = _id();
    allProviders.add(ServiceProvider(
      id: id, type: d.type, name: d.name.trim(), specialities: d.specialities, languages: d.languages,
      city: 'Kadapa', baseFee: d.expectedFee, expectedFee: d.expectedFee, availableDays: d.availableDays,
      idProofPath: 'id-proofs/${me.id}/${d.idProofName}', photoBytes: d.photo, addedBy: me.id));
    _private[id] = ProviderPrivate(providerId: id, phone: '+91 $ph', location: d.location);
    for (final e in d.dakshina.entries) {
      (_dakshina[id] ??= {})[e.key] = PoojaDakshina(providerId: id, poojaType: e.key, dakshina: e.value);
    }
    final low = lowestDakshina(id);
    if (low != null) _replace(_p(id)!.copyWith(baseFee: low));
    final amount = rules.referralReward(d.type);
    if (amount > 0) {
      _rewards.insert(0, ReferralReward(id: _id(), providerId: id, referrerId: me.id, amount: amount,
          status: ReferralStatus.pending, createdAt: _now()));
    }
    notifyListeners();
    return null;
  }

  // Demo: everyone has agreed to the current terms, unless a test resets it.
  final Map<String, String?> _terms = {};

  @override
  Future<String?> acceptTerms({bool provider = false}) async {
    _terms[me.id] = termsVersion;
    notifyListeners();
    return null;
  }

  /// Demo/tests: as if this person had not agreed yet.
  void forgetTerms() {
    _terms[me.id] = null;
    notifyListeners();
  }

  @override
  Future<String?> deleteMyAccount() async => 'Demo mode: nothing is deleted. In the real app your account and data are removed.';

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
  List<ChefInvite> get chefInvitesWithoutApp {
    if (!isAdmin) return const [];
    final noApp = {for (final p in allProviders) if (!p.hasApp) p.id};
    final open = {for (final r in _requests) if (r.status == ChefRequestStatus.open) r.id};
    return _invites.where((i) => noApp.contains(i.providerId) && open.contains(i.requestId)
        && (i.status == InviteStatus.invited || i.status == InviteStatus.quoted)).toList();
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
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }
}
