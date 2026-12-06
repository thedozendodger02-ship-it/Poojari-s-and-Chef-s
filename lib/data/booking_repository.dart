import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../logic/auction_rules.dart';
import '../models/models.dart';

/// The app talks to this. Today it is backed by sample data in memory;
/// swap in a Supabase/Firebase implementation with the same methods later.
abstract class BookingRepository extends ChangeNotifier {
  AuctionRules get rules;
  List<ServiceProvider> get providers;
  List<Auction> get auctions;
  List<ClosedAuction> get closedAuctions;

  /// Admins see the Earnings tab.
  bool get isAdmin;

  /// True while the first load is running.
  bool get loading => false;

  /// Last load error to show, if any.
  String? get loadError => null;

  Future<void> refresh() async {}

  Auction? auctionFor(String providerId);

  /// Returns an error message, or null when the bid was placed.
  Future<String?> placeBid(String auctionId, int amount);

  /// Returns an error message, or null when registered.
  Future<String?> registerProvider(ServiceProvider p);

  /// Ask for a provider at a time. Returns a message for the user. When
  /// enough families ask for the same slot it turns into an auction.
  Future<String> requestBooking(String providerId, DateTime when);
}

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

  @override
  final AuctionRules rules = const AuctionRules();
  @override
  final List<ServiceProvider> providers = [];
  @override
  final List<Auction> auctions = [];
  @override
  final List<ClosedAuction> closedAuctions = const [
    ClosedAuction(providerName: 'Pt. Raghavendra Sharma', baseFee: 5100, winningBid: 8350),
    ClosedAuction(providerName: 'Chef Lakshmi Narayanan', baseFee: 18000, winningBid: 24000),
    ClosedAuction(providerName: 'Acharya Mohan Joshi', baseFee: 11000, winningBid: 12750),
    ClosedAuction(providerName: 'Chef Arjun Rao', baseFee: 25000, winningBid: 31500),
  ];
  final List<({String providerId, DateTime when})> bookingRequests = [];

  static const _rivals = [
    'Family in Ravindra Nagar',
    'Family in Nagarajupet',
    'Family in Maruthi Nagar',
    'Family in Yerramukkapalli',
  ];

  void _seed() {
    ServiceProvider p(String id, ProviderType t, String n, String sp, String lang,
            int base, double r, int bk) =>
        ServiceProvider(
          id: id, type: t, name: n, specialities: sp, languages: lang,
          city: 'Kadapa', baseFee: base, rating: r, completedBookings: bk,
          availableDays: const {'Sat', 'Sun'}, verified: true,
        );
    providers.addAll([
      p('p1', ProviderType.poojari, 'Pt. Raghavendra Sharma', 'Vedic homam, Satyanarayan vratam', 'Telugu, Sanskrit', 5100, 4.9, 312),
      p('p2', ProviderType.poojari, 'Pt. Venkatesh Iyer', 'Griha pravesh, Ganapati homam', 'Telugu, Tamil, Sanskrit', 3500, 4.7, 188),
      p('p3', ProviderType.poojari, 'Acharya Mohan Joshi', 'Weddings, upanayanam', 'Telugu, Sanskrit', 11000, 4.8, 241),
      p('c1', ProviderType.chef, 'Chef Lakshmi Narayanan', 'Satvik South Indian, banana-leaf meals', 'Per 50 guests', 18000, 4.9, 156),
      p('c2', ProviderType.chef, 'Chef Arjun Rao', 'Andhra wedding feasts, pulihora, bobbatlu', 'Per 50 guests', 25000, 4.6, 97),
      p('c3', ProviderType.chef, 'Chef Ramana Reddy', 'Rayalaseema meals, ragi sangati', 'Per 50 guests', 15000, 4.8, 130),
    ]);
    final now = _now();
    Auction a(String id, String pid, String slot, int requests, int top, int mins) {
      final prov = providers.firstWhere((x) => x.id == pid);
      return Auction(
        id: id, provider: prov, slotLabel: slot, requestCount: requests,
        closesAt: now.add(Duration(minutes: mins)),
        bids: [
          for (var i = 0; i < 3; i++)
            Bid(bidder: _rivals[i], amount: top - 500 * i,
                placedAt: now.subtract(Duration(minutes: 10 * (i + 1)))),
        ],
      );
    }
    auctions.addAll([
      a('a1', 'p1', 'Sat 19 Dec, 7:30 AM muhurat', 7, 7600, 38),
      a('a2', 'p3', 'Sun 27 Dec, 10:15 AM muhurat', 4, 13500, 52),
      a('a3', 'c1', 'Sat 19 Dec, lunch for 80 guests', 5, 22500, 59),
    ]);
  }

  @override
  Auction? auctionFor(String providerId) {
    for (final a in auctions) {
      if (a.provider.id == providerId && rules.isHighDemand(a.requestCount)) return a;
    }
    return null;
  }

  @override
  final bool isAdmin = true; // demo: show the Earnings tab

  @override
  Future<String?> placeBid(String auctionId, int amount) async {
    final a = auctions.firstWhere((x) => x.id == auctionId);
    final now = _now();
    final error = rules.validate(a, amount, now);
    if (error != null) return error;
    a.closesAt = rules.closeTimeAfterBid(a, now);
    a.bids.insert(0, Bid(bidder: Bid.me, amount: amount, placedAt: now));
    notifyListeners();
    // A rival sometimes answers, so the demo feels live.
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
  Future<String?> registerProvider(ServiceProvider p) async {
    providers.add(p);
    notifyListeners();
    return null;
  }

  @override
  Future<String> requestBooking(String providerId, DateTime when) async {
    bookingRequests.add((providerId: providerId, when: when));
    notifyListeners();
    return 'Request sent. The provider confirms within 2 hours; you pay '
        '${rules.holdDepositPercent}% to hold the slot.';
  }

  @override
  void dispose() {
    _rivalTimer?.cancel();
    super.dispose();
  }
}
