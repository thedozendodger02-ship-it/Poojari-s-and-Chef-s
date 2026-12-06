import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/auction_rules.dart';
import '../models/models.dart';
import 'booking_repository.dart';

/// Live data from Supabase. All rules are enforced by the database
/// (supabase/migrations); the app only shows their answers.
class SupabaseBookingRepository extends BookingRepository {
  SupabaseBookingRepository(this._db) {
    _channel = _db
        .channel('auctions')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'auctions',
          callback: (_) => _debouncedRefresh(),
        )
        .subscribe();
    refresh();
  }

  final SupabaseClient _db;
  late final RealtimeChannel _channel;
  Timer? _debounce;

  @override
  AuctionRules rules = const AuctionRules();
  @override
  List<ServiceProvider> providers = [];
  @override
  List<Auction> auctions = [];
  @override
  List<ClosedAuction> closedAuctions = [];
  @override
  bool isAdmin = false;
  @override
  bool loading = true;
  @override
  String? loadError;

  void _debouncedRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), refresh);
  }

  @override
  Future<void> refresh() async {
    try {
      final uid = _db.auth.currentUser?.id;
      final results = await Future.wait<dynamic>([
        _db.from('app_rules').select().single(),
        _db.from('providers').select().eq('verified', true).order('display_name'),
        _db.from('auction_overview').select().eq('status', 'open'),
        uid == null
            ? Future<Map<String, dynamic>?>.value(null)
            : _db.from('profiles').select('role').eq('id', uid).maybeSingle(),
      ]);
      final r = results[0] as Map<String, dynamic>;
      rules = AuctionRules(
        demandThreshold: r['demand_threshold'] as int,
        minRaise: r['min_raise'] as int,
        maxMultipleOfCurrent: r['max_multiple'] as int,
        holdDepositPercent: r['hold_deposit_percent'] as int,
      );
      providers = [for (final row in results[1] as List) _provider(row as Map<String, dynamic>)];
      final byId = {for (final p in providers) p.id: p};

      final openRows = (results[2] as List).cast<Map<String, dynamic>>();
      final ids = openRows.map((a) => a['id'] as String).toList();
      final bidRows = ids.isEmpty
          ? const <Map<String, dynamic>>[]
          : (await _db.from('auction_bids').select().inFilter('auction_id', ids)
                  .order('amount', ascending: false))
              .cast<Map<String, dynamic>>();

      auctions = [
        for (final a in openRows)
          if (byId[a['provider_id']] != null)
            Auction(
              id: a['id'] as String,
              provider: byId[a['provider_id']]!,
              slotLabel: formatSlot(DateTime.parse(a['slot_start'] as String)),
              requestCount: a['request_count'] as int,
              closesAt: DateTime.parse(a['closes_at'] as String).toLocal(),
              canBid: a['i_can_bid'] as bool,
              bids: [
                for (final b in bidRows.where((b) => b['auction_id'] == a['id']))
                  Bid(
                    bidder: b['bidder_label'] as String,
                    amount: b['amount'] as int,
                    placedAt: DateTime.parse(b['created_at'] as String),
                    isMine: b['is_mine'] as bool,
                  ),
              ],
            ),
      ];

      isAdmin = (results[3] as Map<String, dynamic>?)?['role'] == 'admin';
      if (isAdmin) {
        final rows = (await _db.rpc('admin_earnings') as List).cast<Map<String, dynamic>>();
        closedAuctions = [
          for (final e in rows)
            ClosedAuction(
              providerName: e['provider_name'] as String,
              baseFee: e['base_fee'] as int,
              winningBid: e['winning_bid'] as int,
            ),
        ];
      }
      loadError = null;
    } catch (e) {
      loadError = 'Could not load. Check your internet connection and pull to refresh.';
    }
    loading = false;
    notifyListeners();
  }

  ServiceProvider _provider(Map<String, dynamic> r) => ServiceProvider(
        id: r['id'] as String,
        type: r['type'] == 'chef' ? ProviderType.chef : ProviderType.poojari,
        name: r['display_name'] as String,
        specialities: r['specialities'] as String,
        languages: r['languages'] as String,
        city: r['city'] as String,
        baseFee: r['base_fee'] as int,
        rating: (r['rating'] as num?)?.toDouble(),
        completedBookings: r['completed_bookings'] as int,
        availableDays: {...(r['available_days'] as List).cast<String>()},
        verified: r['verified'] as bool,
      );

  @override
  Auction? auctionFor(String providerId) {
    for (final a in auctions) {
      if (a.provider.id == providerId) return a;
    }
    return null;
  }

  @override
  Future<String?> placeBid(String auctionId, int amount) async {
    try {
      await _db.rpc('place_bid', params: {'p_auction': auctionId, 'p_amount': amount});
      await refresh();
      return null;
    } on PostgrestException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not place the bid. Check your connection and try again.';
    }
  }

  @override
  Future<String> requestBooking(String providerId, DateTime when) async {
    try {
      final res = await _db.rpc('request_booking',
          params: {'p_provider': providerId, 'p_slot': when.toUtc().toIso8601String()}) as Map;
      await refresh();
      if (res['status'] == 'in_auction') {
        return 'This slot is in high demand, so it is now open for bidding. '
            'Open the provider again to place your bid.';
      }
      return 'Request sent. The provider confirms within 2 hours; you pay '
          '${rules.holdDepositPercent}% to hold the slot.';
    } on PostgrestException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not send the request. Check your connection and try again.';
    }
  }

  @override
  Future<String?> registerProvider(ServiceProvider p) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return 'Sign in first.';
    try {
      await _db.from('providers').upsert({
        'id': uid,
        'type': p.type == ProviderType.chef ? 'chef' : 'poojari',
        'display_name': p.name,
        'specialities': p.specialities,
        'languages': p.languages,
        'city': p.city,
        'base_fee': p.baseFee,
        'available_days': p.availableDays.toList(),
      });
      return null;
    } on PostgrestException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not register. Check your connection and try again.';
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _db.removeChannel(_channel);
    super.dispose();
  }
}
