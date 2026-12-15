import 'dart:async';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../logic/rules.dart';

import '../logic/location.dart';
import '../models/models.dart';
import 'booking_repository.dart';

/// Live data from Supabase. All rules are enforced by the database
/// (supabase/migrations); the app only shows their answers.
class SupabaseBookingRepository extends BookingRepository {
  SupabaseBookingRepository(this._db) {
    _channel = _db.channel('live');
    for (final table in ['emergency_requests', 'booking_requests', 'chef_requests', 'chef_request_invites',
        'chef_quotes', 'notifications', 'poojari_requests', 'poojari_request_invites', 'poojari_replies']) {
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
  AppRules rules = const AppRules();
  @override
  Profile? me;
  @override
  List<ServiceProvider> providers = [];
  @override
  List<ServiceProvider> allProviders = [];
  @override
  List<PoojaType> poojaTypes = [];
  @override
  List<MenuCategory> menuCategories = [];
  @override
  List<MenuItem> menuItems = [];
  Map<String, Set<String>> _muhurtham = {};
  @override
  Set<String> muhurthamDays(String providerId) => _muhurtham[providerId] ?? const {};
  Map<String, List<PoojaDakshina>> _dakshina = {};
  List<PoojariRequest> _pRequests = [];
  List<PoojariInvite> _pInvites = [];
  List<PoojariReply> _pReplies = [];
  @override
  List<BookingRequest> bookingsToConfirmDone = [];
  Map<String, Set<String>> _unavailable = {};
  Map<String, Set<String>> _menus = {};
  List<WorkPhoto> _photos = [];
  List<Review> _reviews = [];
  List<ChefRequest> _requests = [];
  List<ChefInvite> _invites = [];
  List<ChefQuote> _quotes = [];
  @override
  List<AppNotification> notifications = [];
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
  Map<String, ProviderPrivate> privateInfo = {};
  @override
  List<ServiceProvider> myReferredProviders = [];
  @override
  List<ReferralReward> myRewards = [];
  @override
  List<ReferralReward> allRewards = [];
  @override
  List<BookingRequest> requestsForProvidersWithoutApp = [];
  @override
  GeoPoint? pendingLocation;
  bool _claimTried = false;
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
      // A listing someone registered with my phone number becomes mine.
      if (!_claimTried) {
        _claimTried = true;
        await _db.rpc('claim_my_listing');
      }
      final r = await Future.wait<dynamic>([
        _db.from('app_rules').select().single(),
        _db.from('profiles').select().eq('id', uid).single(),
        _db.from('providers').select().order('display_name'),
        _db.from('pooja_types').select().order('sort'),
        _db.from('booking_view').select().order('slot_start'),
        _db.from('emergency_view').select().order('needed_at'),
        _db.rpc('emergency_ready_counts'),
        _db.from('provider_private').select(),      // RLS: admins, own, ones I registered
        _db.from('referral_rewards').select().order('created_at', ascending: false),
        _db.from('pooja_dakshina').select(),
        _db.from('provider_muhurtham_days').select().gte('day', _today()),
        _db.from('menu_categories').select().order('sort'),
        _db.from('menu_items').select().order('sort'),
        _db.from('chef_menu').select(),
        _db.from('provider_unavailable').select().gte('day', _today()),
        _db.from('provider_work_photos').select().order('created_at'),
        _db.from('reviews').select('provider_id, stars, comment, created_at').order('created_at', ascending: false).limit(1000),
        _db.from('chef_request_view').select().order('created_at', ascending: false).limit(200),
        _db.from('chef_request_items').select(),
        _db.from('chef_request_invites').select(),
        _db.from('chef_quotes').select(),
        _db.from('notifications').select().order('created_at', ascending: false).limit(100),
        _db.from('poojari_request_view').select().order('created_at', ascending: false).limit(200),
        _db.from('poojari_request_invites').select(),
        _db.from('poojari_replies').select(),
      ]);
      rules = _rules(r[0] as Map<String, dynamic>);
      me = _profile(r[1] as Map<String, dynamic>);
      language = (r[1] as Map<String, dynamic>)['language'] as String?;

      // RLS returns verified listings, plus my own and (for admins) everyone's.
      allProviders = [for (final row in (r[2] as List).cast<Map<String, dynamic>>()) _provider(row)];
      providers = allProviders.where((p) => p.verified).toList();
      myListing = allProviders.where((p) => p.userId == uid).firstOrNull;
      myReferredProviders = allProviders.where((p) => p.addedBy == uid).toList();
      privateInfo = {
        for (final v in (r[7] as List).cast<Map<String, dynamic>>()) v['provider_id'] as String: _private(v),
      };
      final rewards = [for (final row in (r[8] as List).cast<Map<String, dynamic>>()) _reward(row)];
      myRewards = rewards.where((x) => x.referrerId == uid).toList();
      allRewards = rewards;

      List<Map<String, dynamic>> rows(int i) => (r[i] as List).cast<Map<String, dynamic>>();
      poojaTypes = [
        for (final t in rows(3))
          PoojaType(key: t['key'] as String, nameEn: t['name_en'] as String, nameTe: t['name_te'] as String,
              sort: t['sort'] as int),
      ];
      _dakshina = {};
      for (final d in rows(9)) {
        (_dakshina[d['provider_id'] as String] ??= []).add(PoojaDakshina(providerId: d['provider_id'] as String,
            poojaType: d['pooja_type'] as String, dakshina: d['dakshina'] as int,
            muhurthamDakshina: d['muhurtham_dakshina'] as int?));
      }
      _muhurtham = {};
      for (final d in rows(10)) {
        (_muhurtham[d['provider_id'] as String] ??= {}).add(d['day'] as String);
      }
      _pRequests = [for (final x in rows(22)) _poojariRequest(x)];
      _pInvites = [
        for (final i in rows(23))
          PoojariInvite(requestId: i['request_id'] as String, providerId: i['provider_id'] as String,
              status: parsePoojariInvite(i['status'])!),
      ];
      _pReplies = [
        for (final q in rows(24))
          PoojariReply(id: q['id'] as String, requestId: q['request_id'] as String,
              providerId: q['provider_id'] as String, dakshina: q['dakshina'] as int, note: q['note'] as String,
              updatedAt: DateTime.parse(q['updated_at'] as String).toLocal()),
      ];
      menuCategories = [
        for (final c in rows(11))
          MenuCategory(id: c['id'] as String, nameEn: c['name_en'] as String, nameTe: c['name_te'] as String,
              sort: c['sort'] as int, active: c['active'] as bool),
      ];
      menuItems = [
        for (final i in rows(12))
          MenuItem(id: i['id'] as String, categoryId: i['category_id'] as String, nameEn: i['name_en'] as String,
              nameTe: i['name_te'] as String, diet: FoodTypeX.parse(i['diet']), sort: i['sort'] as int,
              active: i['active'] as bool),
      ];
      _menus = {};
      for (final m in rows(13)) {
        (_menus[m['provider_id'] as String] ??= {}).add(m['item_id'] as String);
      }
      _unavailable = {};
      for (final u in rows(14)) {
        (_unavailable[u['provider_id'] as String] ??= {}).add(u['day'] as String);
      }
      _photos = [
        for (final w in rows(15))
          WorkPhoto(id: w['id'] as String, providerId: w['provider_id'] as String,
              url: _db.storage.from('provider-photos').getPublicUrl(w['path'] as String)),
      ];
      _reviews = [
        for (final v in rows(16))
          Review(providerId: v['provider_id'] as String, stars: v['stars'] as int, comment: v['comment'] as String,
              createdAt: DateTime.parse(v['created_at'] as String).toLocal()),
      ];
      final itemsByRequest = <String, List<RequestItem>>{};
      for (final i in rows(18)) {
        (itemsByRequest[i['request_id'] as String] ??= [])
            .add(RequestItem(itemId: i['item_id'] as String?, customName: i['custom_name'] as String?));
      }
      _requests = [for (final c in rows(17)) _chefRequest(c, itemsByRequest[c['id']] ?? const [])];
      _invites = [
        for (final i in rows(19))
          ChefInvite(requestId: i['request_id'] as String, providerId: i['provider_id'] as String,
              status: InviteStatusX.parse(i['status'])!),
      ];
      _quotes = [for (final q in rows(20)) _quote(q)];
      notifications = [
        for (final n in rows(21))
          AppNotification(id: n['id'] as String, kind: n['kind'] as String,
              params: (n['params'] as Map).cast<String, dynamic>(), refId: n['ref_id'] as String?,
              read: n['read_at'] != null, createdAt: DateTime.parse(n['created_at'] as String).toLocal()),
      ];

      final bookings = [for (final row in (r[4] as List).cast<Map<String, dynamic>>()) _booking(row)];
      myBookings = bookings.where((b) => b.iAmCustomer).toList();
      incomingRequests = bookings.where((b) => b.providerId == myListing?.id).toList();
      requestsForProvidersWithoutApp = me!.role.isAdmin
          ? bookings.where((b) => !b.providerHasApp && b.status == BookingStatus.pending).toList()
          : [];
      final pendingRewards = {for (final x in rewards) if (x.status == ReferralStatus.pending) x.providerId};
      bookingsToConfirmDone = me!.role.isAdmin
          ? bookings.where((b) => pendingRewards.contains(b.providerId) && b.status.isBooked
              && b.slot.isBefore(DateTime.now()) && b.doneAt == null).toList()
          : [];

      final ems = [for (final row in (r[5] as List).cast<Map<String, dynamic>>()) (row, _emergency(row))];
      myEmergencies = [for (final (_, e) in ems) if (e.iAmCustomer) e];
      openEmergencies = [
        for (final (row, e) in ems)
          if (!e.iAmCustomer && e.status == EmergencyStatus.open && row['provider_id'] == null) e
      ];
      myEmergencyJobs = [for (final (row, e) in ems) if (myListing != null && row['provider_id'] == myListing!.id) e];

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

  static String _today() => dayKey(DateTime.now());

  AppRules _rules(Map<String, dynamic> r) => AppRules(
        holdDepositPercent: r['hold_deposit_percent'] as int,
        emergencyWindowHours: _hours(r['emergency_window'] as String),
        standardCommissionPercent: r['standard_commission_percent'] as int,
        emergencyChefCommissionPercent: r['emergency_chef_commission_percent'] as int,
        referralRewardPoojari: r['referral_reward_poojari'] as int,
        referralRewardChef: r['referral_reward_chef'] as int,
        minPlateVeg: r['min_plate_veg'] as int,
        minPlateNonveg: r['min_plate_nonveg'] as int,
        minPlateSatvik: r['min_plate_satvik'] as int,
      );

  ChefRequest _chefRequest(Map<String, dynamic> r, List<RequestItem> items) => ChefRequest(
        id: r['id'] as String,
        customerId: r['customer_id'] as String,
        customerName: (r['customer_name'] as String?) ?? '',
        foodType: FoodTypeX.parse(r['food_type']),
        plates: r['plates'] as int,
        functionType: r['function_type'] as String,
        eventAt: DateTime.parse(r['event_at'] as String).toLocal(),
        locality: r['locality'] as String,
        notes: r['notes'] as String,
        madi: r['madi'] as bool,
        naivedyamFirst: r['naivedyam_first'] as bool,
        deadlineHours: r['deadline_hours'] as int,
        quoteDeadline: DateTime.parse(r['quote_deadline'] as String).toLocal(),
        extended: r['extended'] as bool,
        status: ChefRequestStatus.values.byName(r['status'] as String),
        selectedQuoteId: r['selected_quote_id'] as String?,
        bookingId: r['booking_id'] as String?,
        fromBookingId: r['from_booking_id'] as String?,
        createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
        iAmCustomer: r['i_am_customer'] as bool,
        myInviteStatus: InviteStatusX.parse(r['my_invite_status']),
        items: items,
      );

  PoojariRequest _poojariRequest(Map<String, dynamic> r) => PoojariRequest(
        id: r['id'] as String,
        customerId: r['customer_id'] as String,
        customerName: (r['customer_name'] as String?) ?? '',
        poojaType: r['pooja_type'] as String,
        eventAt: DateTime.parse(r['event_at'] as String).toLocal(),
        locality: r['locality'] as String,
        notes: r['notes'] as String,
        replyDeadline: DateTime.parse(r['reply_deadline'] as String).toLocal(),
        createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
        status: ChefRequestStatus.values.byName(r['status'] as String),
        selectedReplyId: r['selected_reply_id'] as String?,
        bookingId: r['booking_id'] as String?,
        iAmCustomer: r['i_am_customer'] as bool,
        myInviteStatus: parsePoojariInvite(r['my_invite_status']),
        invitedCount: r['invited_count'] as int?,
      );

  ChefQuote _quote(Map<String, dynamic> q) => ChefQuote(
        id: q['id'] as String,
        requestId: q['request_id'] as String,
        providerId: q['provider_id'] as String,
        perPlate: q['per_plate'] as int,
        total: q['total'] as int,
        includes: QuoteIncludes(groceries: q['groceries'] as bool, vessels: q['vessels'] as bool,
            servingStaff: q['serving_staff'] as bool, cleaning: q['cleaning'] as bool,
            leavesPlates: q['leaves_plates'] as bool),
        note: q['note'] as String,
        updatedAt: DateTime.parse(q['updated_at'] as String).toLocal(),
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
        upiId: r['upi_id'] as String?,
        termsVersion: r['terms_version'] as String?,
      );

  ProviderPrivate _private(Map<String, dynamic> r) => ProviderPrivate(
        providerId: r['provider_id'] as String,
        phone: r['phone'] as String?,
        location: r['latitude'] == null
            ? null
            : GeoPoint((r['latitude'] as num).toDouble(), (r['longitude'] as num).toDouble(),
                accuracyM: r['location_accuracy_m'] as int?, mocked: r['location_mocked'] as bool),
        callConfirmed: r['call_confirmed_at'] != null,
      );

  ReferralReward _reward(Map<String, dynamic> r) => ReferralReward(
        id: r['id'] as String,
        providerId: r['provider_id'] as String,
        referrerId: r['referrer_id'] as String,
        amount: r['amount'] as int,
        status: ReferralStatusX.parse(r['status']),
        createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
        note: (r['note'] as String?) ?? '',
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
        userId: r['user_id'] as String?,
        addedBy: r['added_by'] as String?,
        experienceYears: r['experience_years'] as int?,
        maxPlates: r['max_plates'] as int?,
        servesVeg: r['serves_veg'] as bool,
        servesNonveg: r['serves_nonveg'] as bool,
        pureSatvik: r['pure_satvik'] as bool,
        emergencyPlateRate: r['emergency_plate_rate'] as int?,
        emergencyDakshina: r['emergency_dakshina'] as int?,
        reviewCount: r['review_count'] as int,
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
        providerHasApp: (r['provider_has_app'] as bool?) ?? true,
        poojaType: r['pooja_type'] as String?,
        extraDakshina: (r['extra_dakshina'] as int?) ?? 0,
        chefRequestId: r['chef_request_id'] as String?,
        poojariRequestId: r['poojari_request_id'] as String?,
        doneAt: r['done_at'] == null ? null : DateTime.parse(r['done_at'] as String).toLocal(),
        reviewed: (r['reviewed'] as bool?) ?? false,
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
        doneAt: r['done_at'] == null ? null : DateTime.parse(r['done_at'] as String).toLocal(),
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

  // ---- poojaris
  @override
  Future<String?> bookPoojari(String providerId, DateTime when, String poojaType) =>
      _act(() => _db.rpc('request_booking', params: {
            'p_provider': providerId,
            'p_slot': when.toUtc().toIso8601String(),
            'p_pooja_type': poojaType,
          }));

  @override
  Future<List<DateTime>> takenTimes(String providerId) async {
    try {
      final r = await _db.rpc('taken_times', params: {'p_provider': providerId}) as List;
      return [for (final t in r) DateTime.parse(t as String).toLocal()];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<String?> giveExtraDakshina(String bookingId, int amount) =>
      _act(() => _db.rpc('give_extra_dakshina', params: {'p_request': bookingId, 'p_amount': amount}));

  @override
  Future<String?> addReview(String bookingId, int stars, String comment) => _act(() =>
      _db.rpc('add_review', params: {'p_booking': bookingId, 'p_stars': stars, 'p_comment': comment}));

  @override
  Future<String?> markFunctionDone(String id) => _act(() => _db.rpc('mark_function_done', params: {'p_id': id}));

  // ---- ask all poojaris
  @override
  Future<List<({String providerId, int dakshina})>> matchingPoojaris(String poojaType, DateTime at) async {
    try {
      final r = await _db.rpc('matching_poojaris', params: {
        'p_pooja': poojaType,
        'p_event_at': at.toUtc().toIso8601String(),
      }) as List;
      return [
        for (final m in r.cast<Map<String, dynamic>>())
          (providerId: m['provider_id'] as String, dakshina: m['dakshina'] as int),
      ];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<String?> createPoojariRequest(PoojariRequestDraft d) {
    final problem = poojariRequestProblem(d, DateTime.now());
    if (problem != null) return Future.value(problem);
    return _act(() => _db.rpc('create_poojari_request', params: {
          'p_pooja': d.poojaType,
          'p_event_at': d.eventAt.toUtc().toIso8601String(),
          'p_locality': d.locality,
          'p_notes': d.notes.trim(),
        }));
  }

  @override
  List<PoojariRequest> get myPoojariRequests => [for (final r in _pRequests) if (r.iAmCustomer) r];

  @override
  List<PoojariRequest> get poojariInbox => [for (final r in _pRequests) if (r.myInviteStatus != null) r];

  @override
  PoojariRequest? poojariRequest(String id) => _pRequests.where((r) => r.id == id).firstOrNull;

  @override
  List<PoojariReply> repliesFor(String requestId) => [for (final q in _pReplies) if (q.requestId == requestId) q];

  @override
  InviteStatus? myPoojariInviteStatus(String requestId) =>
      _pInvites.where((i) => i.requestId == requestId && i.providerId == myListing?.id).firstOrNull?.status;

  @override
  Future<String?> replyPoojariRequest(String requestId, int dakshina, String note) => _act(() => _db.rpc(
      'reply_poojari_request', params: {'p_request': requestId, 'p_dakshina': dakshina, 'p_note': note.trim()}));

  @override
  Future<String?> declinePoojariRequest(String requestId) =>
      _act(() => _db.rpc('decline_poojari_request', params: {'p_request': requestId}));

  @override
  Future<String?> selectPoojariReply(String replyId) =>
      _act(() => _db.rpc('select_poojari_reply', params: {'p_reply': replyId}));

  @override
  Future<String?> cancelPoojariRequest(String requestId) =>
      _act(() => _db.rpc('cancel_poojari_request', params: {'p_request': requestId}));

  @override
  List<PoojaDakshina> dakshinaFor(String providerId) {
    final list = [...?_dakshina[providerId]];
    list.sort((a, b) => (poojaType(a.poojaType)?.sort ?? 0).compareTo(poojaType(b.poojaType)?.sort ?? 0));
    return list;
  }

  @override
  Set<String> unavailableDays(String providerId) => _unavailable[providerId] ?? const {};

  @override
  Set<String> chefMenu(String providerId) => _menus[providerId] ?? const {};

  @override
  List<WorkPhoto> workPhotos(String providerId) => [for (final w in _photos) if (w.providerId == providerId) w];

  @override
  List<Review> reviewsFor(String providerId) => [for (final v in _reviews) if (v.providerId == providerId) v];

  // ---- chef requests
  @override
  Future<List<ChefMatch>> matchingChefs(FoodType food, int plates, DateTime at, List<String> itemIds) async {
    try {
      final r = await _db.rpc('matching_chefs', params: {
        'p_food_type': food.name,
        'p_plates': plates,
        'p_event_at': at.toUtc().toIso8601String(),
        'p_items': itemIds,
      }) as List;
      final list = [
        for (final m in r.cast<Map<String, dynamic>>())
          ChefMatch(
            providerId: m['provider_id'] as String,
            matched: m['matched'] as int,
            total: m['total'] as int,
            missing: [for (final x in (m['missing'] as List? ?? const [])) x as String],
          ),
      ];
      list.sort((a, b) => b.matched.compareTo(a.matched));
      return list;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<String?> createChefRequest(ChefRequestDraft d) {
    final problem = chefRequestProblem(d, DateTime.now(), menuItems);
    if (problem != null) return Future.value(problem);
    return _act(() => _db.rpc('create_chef_request', params: {
          'p_food_type': d.foodType.name,
          'p_plates': d.plates,
          'p_function_type': d.functionType.trim(),
          'p_event_at': d.eventAt.toUtc().toIso8601String(),
          'p_locality': d.locality,
          'p_notes': d.notes.trim(),
          'p_madi': d.madi,
          'p_naivedyam_first': d.naivedyamFirst,
          'p_deadline_hours': d.deadlineHours,
          'p_items': d.itemIds,
          'p_custom_items': d.customItems,
          'p_chefs': d.chefIds,
          'p_from_booking': d.fromBookingId,
        }));
  }

  @override
  List<ChefRequest> get myChefRequests => [for (final r in _requests) if (r.iAmCustomer) r];

  @override
  List<ChefRequest> get chefInbox => [for (final r in _requests) if (r.myInviteStatus != null) r];

  @override
  ChefRequest? chefRequest(String id) => _requests.where((r) => r.id == id).firstOrNull;

  @override
  List<ChefQuote> quotesFor(String requestId) => [for (final q in _quotes) if (q.requestId == requestId) q];

  @override
  List<ChefInvite> invitesFor(String requestId) => [for (final i in _invites) if (i.requestId == requestId) i];

  @override
  Future<String?> submitQuote(String requestId, int perPlate, QuoteIncludes inc, String note, {String? providerId}) =>
      _act(() => _db.rpc('submit_quote', params: {
            'p_request': requestId,
            'p_per_plate': perPlate,
            'p_groceries': inc.groceries,
            'p_vessels': inc.vessels,
            'p_serving_staff': inc.servingStaff,
            'p_cleaning': inc.cleaning,
            'p_leaves_plates': inc.leavesPlates,
            'p_note': note.trim(),
            'p_provider': providerId,
          }));

  @override
  Future<String?> declineChefRequest(String requestId, {String? providerId}) => _act(() =>
      _db.rpc('decline_chef_request', params: {'p_request': requestId, 'p_provider': providerId}));

  @override
  Future<String?> extendDeadline(String requestId) =>
      _act(() => _db.rpc('extend_quote_deadline', params: {'p_request': requestId}));

  @override
  Future<String?> selectQuote(String quoteId) => _act(() => _db.rpc('select_quote', params: {'p_quote': quoteId}));

  @override
  Future<String?> cancelChefRequest(String requestId) =>
      _act(() => _db.rpc('cancel_chef_request', params: {'p_request': requestId}));

  @override
  Future<void> markNotificationsRead() async {
    if (unreadCount == 0) return;
    await _act(() => _db.rpc('mark_notifications_read'));
  }

  @override
  List<ChefInvite> get chefInvitesWithoutApp {
    if (!isAdmin) return const [];
    final noApp = {for (final p in allProviders) if (p.type == ProviderType.chef && p.userId == null) p.id};
    return [
      for (final i in _invites)
        if (noApp.contains(i.providerId) && i.status != InviteStatus.declined &&
            (chefRequest(i.requestId)?.status == ChefRequestStatus.open))
          i,
    ];
  }

  // ---- listing settings
  @override
  Future<String?> setDakshina(String providerId, String poojaType, int? dakshina, int? muhurthamDakshina) =>
      _act(() async {
        if (dakshina == null) {
          await _db.from('pooja_dakshina').delete().eq('provider_id', providerId).eq('pooja_type', poojaType);
        } else {
          await _db.from('pooja_dakshina').upsert({
            'provider_id': providerId,
            'pooja_type': poojaType,
            'dakshina': dakshina,
            'muhurtham_dakshina': muhurthamDakshina,
          });
        }
      });

  @override
  Future<String?> setMuhurthamDay(String providerId, DateTime day, bool on) => _act(() async {
        if (on) {
          await _db.from('provider_muhurtham_days').upsert({'provider_id': providerId, 'day': dayKey(day)});
        } else {
          await _db.from('provider_muhurtham_days').delete().eq('provider_id', providerId).eq('day', dayKey(day));
        }
      });

  @override
  Future<String?> setEmergencyDakshina(int? amount) async {
    final l = myListing;
    if (l == null || l.type != ProviderType.poojari) return 'The poojari sets his own dakshina.';
    return _act(() => _db.from('providers').update({'emergency_dakshina': amount}).eq('id', l.id));
  }

  @override
  Future<String?> setChefDetails(String providerId,
          {required int? maxPlates, required bool veg, required bool nonveg, required bool satvik,
          required int? emergencyPlateRate}) =>
      _act(() => _db.from('providers').update({
            'max_plates': maxPlates,
            'serves_veg': veg,
            'serves_nonveg': nonveg,
            'pure_satvik': satvik,
            'emergency_plate_rate': emergencyPlateRate,
          }).eq('id', providerId));

  @override
  Future<String?> setUnavailable(String providerId, DateTime day, bool unavailable) => _act(() async {
        if (unavailable) {
          await _db.from('provider_unavailable').upsert({'provider_id': providerId, 'day': dayKey(day)});
        } else {
          await _db.from('provider_unavailable').delete().eq('provider_id', providerId).eq('day', dayKey(day));
        }
      });

  @override
  Future<String?> setChefMenu(String providerId, Set<String> itemIds) => _act(() async {
        final now = chefMenu(providerId);
        final add = itemIds.difference(now);
        final remove = now.difference(itemIds);
        if (remove.isNotEmpty) {
          await _db.from('chef_menu').delete().eq('provider_id', providerId).inFilter('item_id', remove.toList());
        }
        if (add.isNotEmpty) {
          await _db.from('chef_menu').insert([for (final i in add) {'provider_id': providerId, 'item_id': i}]);
        }
      });

  @override
  Future<String?> addWorkPhoto(String providerId, Uint8List bytes, String fileName) async {
    final uid = _uid;
    if (uid == null) return 'Sign in first.';
    final ext = fileName.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final path = '$uid/work-${DateTime.now().millisecondsSinceEpoch}.$ext';
    return _act(() async {
      await _db.storage.from('provider-photos').uploadBinary(path, bytes,
          fileOptions: FileOptions(contentType: ext == 'png' ? 'image/png' : 'image/jpeg'));
      await _db.from('provider_work_photos').insert({'provider_id': providerId, 'path': path});
    });
  }

  @override
  Future<String?> removeWorkPhoto(WorkPhoto photo) =>
      _act(() => _db.from('provider_work_photos').delete().eq('id', photo.id));

  // ---- admin catalogue
  @override
  Future<String?> saveMenuCategory(MenuCategory c) => _act(() async {
        final row = {'name_en': c.nameEn.trim(), 'name_te': c.nameTe.trim(), 'sort': c.sort, 'active': c.active};
        if (c.id.isEmpty) {
          await _db.from('menu_categories').insert(row);
        } else {
          await _db.from('menu_categories').update(row).eq('id', c.id);
        }
      });

  @override
  Future<String?> saveMenuItem(MenuItem i) => _act(() async {
        final row = {
          'category_id': i.categoryId,
          'name_en': i.nameEn.trim(),
          'name_te': i.nameTe.trim(),
          'diet': i.diet.name,
          'sort': i.sort,
          'active': i.active,
        };
        if (i.id.isEmpty) {
          await _db.from('menu_items').insert(row);
        } else {
          await _db.from('menu_items').update(row).eq('id', i.id);
        }
      });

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
    if (p.type == ProviderType.chef && (hasContactInfo(p.name) || hasContactInfo(p.specialities))) {
      return contactInfoMessage;
    }
    final id = myListing?.id ?? uid;
    // A poojari's dakshina is kept by the database from his pooja list.
    final keepFee = myListing != null && p.type == ProviderType.poojari;
    return _act(() async {
      await _db.from('providers').upsert({
          'id': id,
          'type': p.type.dbName,
          'display_name': p.name,
          'specialities': p.specialities,
          'languages': p.languages,
          'city': p.city,
          // Chefs: the super admin sets the real price; this records what was asked.
          if (!keepFee) 'base_fee': myListing?.baseFee ?? p.expectedFee ?? p.baseFee,
          if (!keepFee) 'expected_fee': p.expectedFee ?? p.baseFee,
          'available_days': p.availableDays.toList(),
          'experience_years': p.experienceYears,
          if ((p.idProofPath ?? _pendingIdProof) != null) 'id_proof_path': p.idProofPath ?? _pendingIdProof,
          if (_pendingPhotoPath != null) 'photo_path': _pendingPhotoPath,
        });
      final loc = pendingLocation;
      if (loc != null) await _saveLocation(id, loc);
    });
  }

  Future<void> _saveLocation(String providerId, GeoPoint p) => _db.rpc('set_listing_location', params: {
        'p_provider': providerId, 'p_lat': p.lat, 'p_lng': p.lng,
        'p_accuracy': p.accuracyM, 'p_mocked': p.mocked,
      });

  @override
  Future<String?> setMyLocation(GeoPoint point) async {
    if (!point.inIndia) return 'Location must be in India. Turn on location and try again.';
    pendingLocation = point;
    final l = myListing;
    if (l == null) {
      notifyListeners();
      return null;
    }
    return _act(() => _saveLocation(l.id, point));
  }

  @override
  Future<String?> referProvider(ReferralDraft d) async {
    final uid = _uid;
    if (uid == null) return 'Sign in first.';
    final ts = DateTime.now().millisecondsSinceEpoch;
    final photoExt = d.photoName.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final idExt = d.idProofName.contains('.') ? d.idProofName.split('.').last.toLowerCase() : 'jpg';
    final photoPath = '$uid/ref-$ts.$photoExt';
    final idPath = '$uid/ref-$ts-id.$idExt';
    return _act(() async {
      await _db.storage.from('provider-photos').uploadBinary(photoPath, d.photo,
          fileOptions: FileOptions(contentType: photoExt == 'png' ? 'image/png' : 'image/jpeg'));
      await _db.storage.from('id-proofs').uploadBinary(idPath, d.idProof);
      final newId = await _db.rpc('refer_provider', params: {
        'p_type': d.type.dbName,
        'p_name': d.name,
        'p_phone': d.phone,
        'p_specialities': d.specialities,
        'p_languages': d.languages,
        'p_expected_fee': d.expectedFee,
        'p_days': d.availableDays.toList(),
        'p_photo_path': photoPath,
        'p_id_proof_path': idPath,
        'p_lat': d.location.lat,
        'p_lng': d.location.lng,
        'p_accuracy': d.location.accuracyM,
        'p_mocked': d.location.mocked,
      }) as String;
      if (d.dakshina.isNotEmpty) {
        await _db.from('pooja_dakshina').insert([
          for (final e in d.dakshina.entries) {'provider_id': newId, 'pooja_type': e.key, 'dakshina': e.value},
        ]);
      }
    });
  }

  @override
  Future<String?> setUpiId(String upiId) {
    if (!isValidUpi(upiId)) return Future.value('Enter a UPI ID like name@okaxis.');
    return _act(() => _db.from('profiles').update({'upi_id': upiId.trim()}).eq('id', _uid!));
  }

  @override
  Future<String?> confirmProviderCall(String providerId) =>
      _act(() => _db.rpc('confirm_provider_call', params: {'p_provider': providerId}));

  @override
  Future<String?> markReferralPaid(String rewardId, String note) =>
      _act(() => _db.rpc('mark_referral_paid', params: {'p_reward': rewardId, 'p_note': note}));

  @override
  Future<String?> cancelReferral(String rewardId, String note) =>
      _act(() => _db.rpc('cancel_referral', params: {'p_reward': rewardId, 'p_note': note}));

  @override
  Future<String?> respondToRequest(String requestId, bool accept) =>
      _act(() => _db.rpc('respond_to_request', params: {'p_request': requestId, 'p_accept': accept}));

  @override
  Future<String?> setEmergencyAvailable(bool on) async {
    final l = myListing;
    if (l == null) return 'Register as a provider first.';
    return _act(() => _db.from('providers').update({'emergency_available': on}).eq('id', l.id));
  }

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
        await _db.from('providers').update({'id_proof_path': path}).eq('id', myListing!.id);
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
        await _db.from('providers').update({'photo_path': path}).eq('id', myListing!.id);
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
  Future<String?> updateRules(AppRules r) {
    final problem = r.problem();
    if (problem != null) return Future.value(problem);
    return _act(() =>
        _db.from('app_rules').update({
          'hold_deposit_percent': r.holdDepositPercent,
          'min_plate_veg': r.minPlateVeg,
          'min_plate_nonveg': r.minPlateNonveg,
          'min_plate_satvik': r.minPlateSatvik,
          'emergency_chef_commission_percent': r.emergencyChefCommissionPercent,
          'emergency_window': '${r.emergencyWindowHours} hours',
          'standard_commission_percent': r.standardCommissionPercent,
          'referral_reward_poojari': r.referralRewardPoojari,
          'referral_reward_chef': r.referralRewardChef,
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

  @override
  Future<String?> acceptTerms({bool provider = false}) =>
      _act(() => _db.rpc('accept_terms', params: {'p_version': termsVersion, 'p_provider': provider}));

  @override
  Future<String?> deleteMyAccount() async {
    final uid = _uid;
    if (uid == null) return 'Sign in first.';
    // Our own uploads first (photo, ID proof, work photos of my listing).
    final l = myListing;
    if (l != null) {
      bool mine(String? p) => p != null && p.startsWith('$uid/');
      // Public URLs end in ".../provider-photos/<path>".
      String? pathOf(String? url) {
        const marker = '/provider-photos/';
        final i = url?.indexOf(marker) ?? -1;
        return i < 0 ? null : Uri.decodeComponent(url!.substring(i + marker.length).split('?').first);
      }
      try {
        final photos = [pathOf(l.photoUrl), for (final w in workPhotos(l.id)) pathOf(w.url)]
            .where(mine).cast<String>().toList();
        if (photos.isNotEmpty) await _db.storage.from('provider-photos').remove(photos);
        if (mine(l.idProofPath)) await _db.storage.from('id-proofs').remove([l.idProofPath!]);
      } on StorageException {
        // Not fatal: the account is still deleted; staff clean up leftovers.
      }
    }
    try {
      await _db.rpc('delete_my_account');
    } on PostgrestException catch (e) {
      return e.message;
    } catch (_) {
      return 'Something went wrong. Check your connection and try again.';
    }
    await _db.auth.signOut();
    return null;
  }

  /// Language saved on the profile at first registration.
  String? language;

  @override
  void dispose() {
    _debounce?.cancel();
    _db.removeChannel(_channel);
    super.dispose();
  }
}
