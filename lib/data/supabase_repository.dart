import 'dart:async';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/auction_rules.dart';
import '../models/models.dart';
import 'booking_repository.dart';

/// Live data from Supabase. All rules are enforced by the database
/// (supabase/migrations); the app only shows their answers.
class SupabaseBookingRepository extends BookingRepository {
  SupabaseBookingRepository(this._db) {
    _channel = _db.channel('live');
    for (final table in ['auctions', 'emergency_requests', 'booking_requests']) {
      _channel.onPostgresChanges(
        event: PostgresChangeEvent.all, schema: 'public', table: table,
        callback: (_) => _debouncedRefresh(),
      );
    }
    _channel.subscribe();
    refresh();
  }

  final SupabaseClient _db;
  late final RealtimeChannel _channel;
  Timer? _debounce;

  @override
  AuctionRules rules = const AuctionRules();
  @override
  Profile? me;
  @override
  List<ServiceProvider> providers = [];
  @override
  List<ServiceProvider> allProviders = [];
  @override
  List<Auction> auctions = [];
  @override
  List<BookingRequest> myBookings = [];
  @override
  List<BookingRequest> incomingRequests = [];
  @override
  List<EmergencyRequest> myEmergencies = [];
  @override
  List<EmergencyRequest> openEmergencies = [];
  @override
  List<EmergencyRequest> myEmergencyJobs = [];
  @override
  Map<ProviderType, ({int ready, int fromPrice})> emergencyReady = {};
  @override
  ServiceProvider? myListing;
  @override
  List<Profile> users = [];
  @override
  List<EarningEntry> earnings = [];
  @override
  bool loading = true;
  @override
  String? loadError;

  String? get _uid => _db.auth.currentUser?.id;

  void _debouncedRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), refresh);
  }

  // ---------------------------------------------------------------- loading
  @override
  Future<void> refresh() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final r = await Future.wait<dynamic>([
        _db.from('app_rules').select().single(),
        _db.from('profiles').select().eq('id', uid).single(),
        _db.from('providers').select().order('display_name'),
        _db.from('auction_overview').select().eq('status', 'open'),
        _db.from('booking_view').select().order('slot_start'),
        _db.from('emergency_view').select().order('needed_at'),
        _db.rpc('emergency_ready_counts'),
      ]);
      rules = _rules(r[0] as Map<String, dynamic>);
      me = _profile(r[1] as Map<String, dynamic>);
      language = (r[1] as Map<String, dynamic>)['language'] as String?;

      // RLS returns verified listings, plus my own and (for admins) everyone's.
      allProviders = [for (final row in (r[2] as List).cast<Map<String, dynamic>>()) _provider(row)];
      providers = allProviders.where((p) => p.verified).toList();
      myListing = allProviders.where((p) => p.id == uid).firstOrNull;
      final byId = {for (final p in allProviders) p.id: p};

      final openRows = (r[3] as List).cast<Map<String, dynamic>>();
      final ids = openRows.map((a) => a['id'] as String).toList();
      final bidRows = ids.isEmpty
          ? const <Map<String, dynamic>>[]
          : (await _db.from('auction_bids').select().inFilter('auction_id', ids).order('amount', ascending: false))
              .cast<Map<String, dynamic>>();
      auctions = [
        for (final a in openRows)
          if (byId[a['provider_id']] case final p?)
            Auction(
              id: a['id'] as String,
              provider: p,
              slot: DateTime.parse(a['slot_start'] as String).toLocal(),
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

      final bookings = [for (final row in (r[4] as List).cast<Map<String, dynamic>>()) _booking(row)];
      myBookings = bookings.where((b) => b.iAmCustomer).toList();
      incomingRequests = bookings.where((b) => b.providerId == uid).toList();

      final ems = [for (final row in (r[5] as List).cast<Map<String, dynamic>>()) (row, _emergency(row))];
      myEmergencies = [for (final (_, e) in ems) if (e.iAmCustomer) e];
      openEmergencies = [
        for (final (row, e) in ems)
          if (!e.iAmCustomer && e.status == EmergencyStatus.open && row['provider_id'] == null) e
      ];
      myEmergencyJobs = [for (final (row, e) in ems) if (row['provider_id'] == uid) e];

      emergencyReady = {
        for (final row in (r[6] as List).cast<Map<String, dynamic>>())
          ProviderTypeLabel.parse(row['type']): (ready: row['ready'] as int, fromPrice: row['from_price'] as int),
      };

      if (me!.role.isAdmin) {
        final res = await Future.wait<dynamic>([
          _db.rpc('admin_earnings'),
          _db.from('profiles').select().order('created_at', ascending: false).limit(500),
        ]);
        earnings = [
          for (final e in (res[0] as List).cast<Map<String, dynamic>>())
            EarningEntry(
              source: EarningSource.values.byName(e['source'] as String),
              providerName: e['provider_name'] as String,
              baseFee: e['base_fee'] as int,
              total: e['total'] as int,
              platformCommission: e['platform_commission'] as int,
              providerPayout: e['provider_payout'] as int,
            ),
        ];
        users = [for (final u in (res[1] as List).cast<Map<String, dynamic>>()) _profile(u)];
      }
      loadError = null;
    } catch (e) {
      loadError = 'Could not load. Check your internet connection and pull to refresh.';
    }
    loading = false;
    notifyListeners();
  }

  AuctionRules _rules(Map<String, dynamic> r) => AuctionRules(
        demandThreshold: r['demand_threshold'] as int,
        minRaise: r['min_raise'] as int,
        maxMultipleOfCurrent: r['max_multiple'] as int,
        holdDepositPercent: r['hold_deposit_percent'] as int,
        platformSharePercent: ((r['platform_share'] as num) * 100).round(),
        emergencySurchargePercent: r['emergency_surcharge_percent'] as int,
        emergencyWindowHours: _hours(r['emergency_window'] as String),
        standardCommissionPercent: r['standard_commission_percent'] as int,
      );

  /// Postgres interval text such as "48:00:00" or "2 days".
  static int _hours(String v) {
    final days = RegExp(r'(\d+) days?').firstMatch(v);
    final hms = RegExp(r'(\d+):\d\d:\d\d').firstMatch(v);
    return (days == null ? 0 : int.parse(days[1]!) * 24) + (hms == null ? 0 : int.parse(hms[1]!));
  }

  Profile _profile(Map<String, dynamic> r) => Profile(
        id: r['id'] as String,
        name: (r['full_name'] as String?) ?? '',
        phone: r['phone'] as String?,
        locality: r['locality'] as String?,
        role: UserRoleX.parse(r['role']),
      );

  ServiceProvider _provider(Map<String, dynamic> r) => ServiceProvider(
        id: r['id'] as String,
        type: ProviderTypeLabel.parse(r['type']),
        name: r['display_name'] as String,
        specialities: r['specialities'] as String,
        languages: r['languages'] as String,
        city: r['city'] as String,
        baseFee: r['base_fee'] as int,
        expectedFee: r['expected_fee'] as int?,
        rating: (r['rating'] as num?)?.toDouble(),
        completedBookings: r['completed_bookings'] as int,
        availableDays: {...(r['available_days'] as List).cast<String>()},
        verified: r['verified'] as bool,
        emergencyAvailable: r['emergency_available'] as bool,
        idProofPath: r['id_proof_path'] as String?,
        photoUrl: r['photo_path'] == null
            ? null
            : _db.storage.from('provider-photos').getPublicUrl(r['photo_path'] as String),
      );

  BookingRequest _booking(Map<String, dynamic> r) => BookingRequest(
        id: r['id'] as String,
        providerId: r['provider_id'] as String,
        providerName: r['provider_name'] as String,
        providerType: ProviderTypeLabel.parse(r['provider_type']),
        customerName: (r['customer_name'] as String?) ?? '',
        customerLocality: r['customer_locality'] as String?,
        slot: DateTime.parse(r['slot_start'] as String).toLocal(),
        status: BookingStatusX.parse(r['status']),
        price: (r['price'] as int?) ?? 0,
        providerPhone: r['provider_phone'] as String?,
        customerPhone: r['customer_phone'] as String?,
        providerPayout: r['provider_payout'] as int?,
        iAmCustomer: r['i_am_customer'] as bool,
      );

  EmergencyRequest _emergency(Map<String, dynamic> r) => EmergencyRequest(
        id: r['id'] as String,
        type: ProviderTypeLabel.parse(r['type']),
        occasion: r['occasion'] as String,
        neededAt: DateTime.parse(r['needed_at'] as String).toLocal(),
        locality: r['locality'] as String,
        status: EmergencyStatusX.parse(r['status']),
        customerName: (r['customer_name'] as String?) ?? '',
        guests: r['guests'] as int?,
        maxBudget: r['max_budget'] as int?,
        notes: (r['notes'] as String?) ?? '',
        providerId: r['provider_id'] as String?,
        providerName: r['provider_name'] as String?,
        providerPhone: r['provider_phone'] as String?,
        customerPhone: r['customer_phone'] as String?,
        price: r['price'] as int?,
        providerPayout: r['provider_payout'] as int?,
        myPrice: r['my_price'] as int?,
        iAmCustomer: r['i_am_customer'] as bool,
      );

  // ---------------------------------------------------------------- actions
  /// Runs a change, refreshes, and turns errors into a message.
  Future<String?> _act(Future<void> Function() job) async {
    try {
      await job();
      await refresh();
      return null;
    } on PostgrestException catch (e) {
      return e.message;
    } on StorageException catch (e) {
      return e.message;
    } catch (_) {
      return 'Something went wrong. Check your connection and try again.';
    }
  }

  @override
  Future<String?> placeBid(String auctionId, int amount) =>
      _act(() => _db.rpc('place_bid', params: {'p_auction': auctionId, 'p_amount': amount}));

  @override
  Future<String> requestBooking(String providerId, DateTime when) async {
    Map? res;
    final err = await _act(() async {
      res = await _db.rpc('request_booking',
          params: {'p_provider': providerId, 'p_slot': when.toUtc().toIso8601String()}) as Map;
    });
    if (err != null) return err;
    if (res?['status'] == 'in_auction') {
      return 'This slot is in high demand, so it is now open for bidding. '
          'Open the provider again to place your bid.';
    }
    return 'Request sent. The provider confirms within 2 hours; you pay '
        '${rules.holdDepositPercent}% to hold the slot.';
  }

  @override
  Future<String?> cancelBooking(String requestId) =>
      _act(() => _db.rpc('cancel_request', params: {'p_request': requestId}));

  @override
  Future<String?> createEmergency(EmergencyDraft d) => _act(() => _db.rpc('create_emergency', params: {
        'p_type': d.type.dbName,
        'p_occasion': d.occasion,
        'p_needed_at': d.neededAt.toUtc().toIso8601String(),
        'p_locality': d.locality,
        'p_guests': d.guests,
        'p_max_budget': d.maxBudget,
        'p_notes': d.notes,
      }));

  @override
  Future<String?> cancelEmergency(String id) => _act(() => _db.rpc('cancel_emergency', params: {'p_request': id}));

  @override
  Future<String?> registerProvider(ServiceProvider p) async {
    final uid = _uid;
    if (uid == null) return 'Sign in first.';
    return _act(() => _db.from('providers').upsert({
          'id': uid,
          'type': p.type.dbName,
          'display_name': p.name,
          'specialities': p.specialities,
          'languages': p.languages,
          'city': p.city,
          // The super admin sets the real price; this records what was asked.
          'base_fee': myListing?.baseFee ?? p.expectedFee ?? p.baseFee,
          'expected_fee': p.expectedFee ?? p.baseFee,
          'available_days': p.availableDays.toList(),
          if ((p.idProofPath ?? _pendingIdProof) != null) 'id_proof_path': p.idProofPath ?? _pendingIdProof,
          if (_pendingPhotoPath != null) 'photo_path': _pendingPhotoPath,
        }));
  }

  @override
  Future<String?> respondToRequest(String requestId, bool accept) =>
      _act(() => _db.rpc('respond_to_request', params: {'p_request': requestId, 'p_accept': accept}));

  @override
  Future<String?> setEmergencyAvailable(bool on) =>
      _act(() => _db.from('providers').update({'emergency_available': on}).eq('id', _uid!));

  @override
  Future<String?> acceptEmergency(String id) => _act(() => _db.rpc('accept_emergency', params: {'p_request': id}));

  @override
  Future<String?> uploadIdProof(Uint8List bytes, String fileName) async {
    final uid = _uid;
    if (uid == null) return 'Sign in first.';
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : 'jpg';
    final path = '$uid/id-proof-${DateTime.now().millisecondsSinceEpoch}.$ext';
    return _act(() async {
      await _db.storage.from('id-proofs').uploadBinary(path, bytes);
      if (myListing != null) {
        await _db.from('providers').update({'id_proof_path': path}).eq('id', uid);
      }
      _pendingIdProof = path;
    });
  }

  /// Set by [uploadIdProof] / [uploadPhoto] before the listing exists; sent with registration.
  String? _pendingIdProof;
  String? _pendingPhotoPath;
  @override
  Uint8List? pendingPhoto;
  @override
  bool get hasPendingIdProof => _pendingIdProof != null;

  @override
  Future<String?> uploadPhoto(Uint8List bytes, String fileName) async {
    final uid = _uid;
    if (uid == null) return 'Sign in first.';
    final ext = fileName.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final path = '$uid/photo-${DateTime.now().millisecondsSinceEpoch}.$ext';
    return _act(() async {
      await _db.storage.from('provider-photos').uploadBinary(path, bytes,
          fileOptions: FileOptions(contentType: ext == 'png' ? 'image/png' : 'image/jpeg'));
      if (myListing != null) {
        await _db.from('providers').update({'photo_path': path}).eq('id', uid);
      }
      _pendingPhotoPath = path;
      pendingPhoto = bytes;
    });
  }

  @override
  Future<String?> setVerified(String providerId, bool verified) =>
      _act(() => _db.from('providers').update({'verified': verified}).eq('id', providerId));

  @override
  Future<String?> setBaseFee(String providerId, int fee) =>
      _act(() => _db.from('providers').update({'base_fee': fee}).eq('id', providerId));

  @override
  Future<String?> updateRules(AuctionRules r) {
    final problem = r.problem();
    if (problem != null) return Future.value(problem);
    return _act(() => _db.from('app_rules').update({
          'demand_threshold': r.demandThreshold,
          'min_raise': r.minRaise,
          'max_multiple': r.maxMultipleOfCurrent,
          'hold_deposit_percent': r.holdDepositPercent,
          'platform_share': r.platformSharePercent / 100,
          'emergency_surcharge_percent': r.emergencySurchargePercent,
          'emergency_window': '${r.emergencyWindowHours} hours',
          'standard_commission_percent': r.standardCommissionPercent,
        }).eq('id', true));
  }

  @override
  Future<String?> setRole(String userId, UserRole role) =>
      _act(() => _db.from('profiles').update({'role': role.dbName}).eq('id', userId));

  @override
  Future<String?> idProofLink(String providerId) async {
    final path = allProviders.where((p) => p.id == providerId).firstOrNull?.idProofPath;
    if (path == null) return null;
    try {
      return await _db.storage.from('id-proofs').createSignedUrl(path, 600);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> signOut() => _db.auth.signOut();

  /// Language saved on the profile at first registration.
  String? language;

  @override
  void dispose() {
    _debounce?.cancel();
    _db.removeChannel(_channel);
    super.dispose();
  }
}
