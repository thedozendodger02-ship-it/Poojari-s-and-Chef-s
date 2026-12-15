import 'package:flutter/foundation.dart';

import '../config.dart';
import '../logic/location.dart';
import '../logic/rules.dart';
import '../models/models.dart';

export 'mock_repository.dart';

/// Everything the app reads and changes. Two implementations: sample data
/// in memory (demo mode) and Supabase (live). Methods that change something
/// return an error message to show, or null on success.
abstract class BookingRepository extends ChangeNotifier {
  AppRules get rules;
  Profile? get me;
  UserRole get role => me?.role ?? UserRole.customer;
  bool get isAdmin => role.isAdmin;
  bool get isSuperAdmin => role.isSuperAdmin;

  /// True while the first load is running.
  bool get loading => false;

  /// Last load error to show, if any.
  String? get loadError => null;

  /// Demo mode lets you switch between people to try every screen.
  bool get isDemo => false;
  void switchDemoRole(UserRole role) {}
  String get demoPersona => '';
  void switchDemoPersona(String key) {}

  Future<void> refresh() async {}
  Future<void> signOut() async {}

  /// True until the signed-in person agrees to the current terms and
  /// privacy policy ([termsVersion]).
  bool get needsTerms => me != null && me!.termsVersion != termsVersion;

  /// Records agreement to the terms (and, for [provider], the provider terms).
  Future<String?> acceptTerms({bool provider = false});

  /// Deletes the signed-in person's account and everything that is theirs
  /// (store requirement). People with bookings with them are told.
  Future<String?> deleteMyAccount();

  // ---- browsing
  List<ServiceProvider> get providers;           // verified, bookable
  ServiceProvider? provider(String id) => allProviders.where((p) => p.id == id).firstOrNull
      ?? providers.where((p) => p.id == id).firstOrNull;

  // ---- catalogue
  List<PoojaType> get poojaTypes;
  PoojaType? poojaType(String? key) => poojaTypes.where((t) => t.key == key).firstOrNull;
  String poojaName(String? key) => poojaType(key)?.name ?? (key ?? '');

  /// All categories and items; inactive ones are hidden from families and chefs.
  List<MenuCategory> get menuCategories;
  List<MenuItem> get menuItems;
  MenuItem? menuItem(String id) => menuItems.where((i) => i.id == id).firstOrNull;

  /// A poojari's own busy auspicious days ([dayKey]); his muhurtham
  /// dakshina applies on them.
  Set<String> muhurthamDays(String providerId);
  bool isMuhurtham(String providerId, DateTime t) => muhurthamDays(providerId).contains(dayKey(t));

  // ---- poojaris: fixed dakshina, first come first booked
  List<PoojaDakshina> dakshinaFor(String providerId);

  /// Lowest dakshina, for the list ("Dakshina from ₹…").
  int? lowestDakshina(String providerId) {
    final d = dakshinaFor(providerId);
    return d.isEmpty ? null : d.map((x) => x.dakshina).reduce((a, b) => a < b ? a : b);
  }

  /// Days a provider is not available ([dayKey]).
  Set<String> unavailableDays(String providerId);

  /// Other families' bookings of this poojari (times only).
  Future<List<DateTime>> takenTimes(String providerId);

  /// Books a poojari for a pooja; holds the time at once (first come, first booked).
  Future<String?> bookPoojari(String providerId, DateTime when, String poojaType);
  Future<String?> giveExtraDakshina(String bookingId, int amount);

  // ---- ask all poojaris
  /// Approved poojaris (with the app) who do this pooja and are free then,
  /// with their own dakshina for that day.
  Future<List<({String providerId, int dakshina})>> matchingPoojaris(String poojaType, DateTime at);
  Future<String?> createPoojariRequest(PoojariRequestDraft draft);
  List<PoojariRequest> get myPoojariRequests;     // as a family
  List<PoojariRequest> get poojariInbox;          // as a poojari
  PoojariRequest? poojariRequest(String id);

  /// The family sees every reply; a poojari only his own.
  List<PoojariReply> repliesFor(String requestId);
  PoojariReply? myReply(String requestId) =>
      repliesFor(requestId).where((q) => q.providerId == myListing?.id).firstOrNull;
  InviteStatus? myPoojariInviteStatus(String requestId);
  Future<String?> replyPoojariRequest(String requestId, int dakshina, String note);
  Future<String?> declinePoojariRequest(String requestId);
  Future<String?> selectPoojariReply(String replyId);
  Future<String?> cancelPoojariRequest(String requestId);

  // ---- the family's bookings
  List<BookingRequest> get myBookings;
  Future<String?> cancelBooking(String requestId);
  List<Review> reviewsFor(String providerId);
  Future<String?> addReview(String bookingId, int stars, String comment);

  /// The family after the function (or an admin, after calling them). The
  /// referral reward is earned only then. [id]: a booking or an emergency.
  Future<String?> markFunctionDone(String id);

  // ---- chefs: request for quotes
  Set<String> chefMenu(String providerId);
  List<WorkPhoto> workPhotos(String providerId);

  /// Chefs who can take a request, best match first.
  Future<List<ChefMatch>> matchingChefs(FoodType food, int plates, DateTime at, List<String> itemIds);
  Future<String?> createChefRequest(ChefRequestDraft draft);
  List<ChefRequest> get myChefRequests;           // as a family
  List<ChefRequest> get chefInbox;                // as a chef: requests I was asked to quote on
  ChefRequest? chefRequest(String id);

  /// A family sees every quote on their request; a chef only their own.
  List<ChefQuote> quotesFor(String requestId);

  /// A family sees everyone they asked; a chef only their own invitation.
  List<ChefInvite> invitesFor(String requestId);
  InviteStatus? myInviteStatus(String requestId) =>
      invitesFor(requestId).where((i) => i.providerId == myListing?.id).firstOrNull?.status;
  ChefQuote? myQuote(String requestId) => quotesFor(requestId).where((q) => q.providerId == myListing?.id).firstOrNull;

  /// [providerId]: admins quote for chefs who have no app yet.
  Future<String?> submitQuote(String requestId, int perPlate, QuoteIncludes includes, String note,
      {String? providerId});
  Future<String?> declineChefRequest(String requestId, {String? providerId});
  Future<String?> extendDeadline(String requestId);
  Future<String?> selectQuote(String quoteId);
  Future<String?> cancelChefRequest(String requestId);

  // ---- notifications (in the app)
  List<AppNotification> get notifications;
  int get unreadCount => notifications.where((n) => !n.read).length;
  Future<void> markNotificationsRead();

  // ---- emergency
  /// Providers available for emergencies right now: type -> (count, lowest
  /// price; for chefs the lowest rate per plate).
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

  /// [dakshina] null removes the pooja. Only the poojari himself (or whoever
  /// registered him, while he has no app). Never an admin.
  Future<String?> setDakshina(String providerId, String poojaType, int? dakshina, int? muhurthamDakshina);
  Future<String?> setMuhurthamDay(String providerId, DateTime day, bool on);

  /// The poojari's own emergency dakshina (null: not set).
  Future<String?> setEmergencyDakshina(int? amount);

  /// Whether I may change this poojari's dakshina and muhurtham days.
  bool maySetDakshina(ServiceProvider p) =>
      p.type == ProviderType.poojari && (p.userId == me?.id || (!p.hasApp && p.addedBy == me?.id));
  Future<String?> setUnavailable(String providerId, DateTime day, bool unavailable);
  Future<String?> setChefMenu(String providerId, Set<String> itemIds);

  /// Plates, food types and emergency rate. Turning on Pure Satvik sends an
  /// approved listing back for review.
  Future<String?> setChefDetails(String providerId,
      {required int? maxPlates, required bool veg, required bool nonveg, required bool satvik,
      required int? emergencyPlateRate});
  Future<String?> addWorkPhoto(String providerId, Uint8List bytes, String fileName);
  Future<String?> removeWorkPhoto(WorkPhoto photo);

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
  Future<String?> setBaseFee(String providerId, int fee);        // super admin, chefs only
  Future<String?> updateRules(AppRules rules);                   // super admin
  Future<String?> setRole(String userId, UserRole role);         // super admin
  Future<String?> idProofLink(String providerId);
  Future<String?> saveMenuCategory(MenuCategory c);              // admin; id '' = new
  Future<String?> saveMenuItem(MenuItem i);                      // admin; id '' = new

  /// Pending requests for providers who have no app yet; admins answer them.
  List<BookingRequest> get requestsForProvidersWithoutApp;

  /// Cooking requests sent to chefs who have no app yet; admins quote for them.
  List<ChefInvite> get chefInvitesWithoutApp;
  List<ReferralReward> get allRewards;

  /// Admins: past bookings of referred providers (reward pending) that the
  /// family has not marked done yet; staff call and confirm.
  List<BookingRequest> get bookingsToConfirmDone;
  Future<String?> confirmProviderCall(String providerId);           // admin
  Future<String?> markReferralPaid(String rewardId, String note);   // super admin
  Future<String?> cancelReferral(String rewardId, String note);     // super admin
}

/// Mirrors the database rule: null when a listing may be approved.
String? listingProblem(ServiceProvider p, ProviderPrivate? info, {bool hasDakshina = true}) {
  if (!p.hasPhoto) return 'Approval needs a photo.';
  if (p.idProofPath == null) return 'Approval needs an ID proof.';
  if (info?.location == null) return 'Approval needs the location.';
  if (p.addedBy != null && !(info?.callConfirmed ?? false)) return 'Call the provider to confirm before approving.';
  if (p.type == ProviderType.poojari && !hasDakshina) return 'Approval needs at least one pooja with its dakshina.';
  return null;
}

final _upiPattern = RegExp(r'^[A-Za-z0-9._-]{2,64}@[A-Za-z0-9.-]{2,64}$');
bool isValidUpi(String v) => _upiPattern.hasMatch(v.trim());

/// The same checks as the database, for an instant answer in the app.
String? chefRequestProblem(ChefRequestDraft d, DateTime now, List<MenuItem> items) {
  if (d.plates < 10 || d.plates > 10000) return 'Enter the number of plates (10 to 10,000).';
  if (d.functionType.trim().isEmpty) return 'Enter the function type.';
  if (!d.eventAt.isAfter(now.add(Duration(hours: d.deadlineHours)))) {
    return 'The quote deadline must end before the function. Choose a shorter deadline or a later date.';
  }
  if (d.itemIds.isEmpty && d.customItems.isEmpty) return 'Select at least one item.';
  for (final id in d.itemIds) {
    final i = items.where((x) => x.id == id).firstOrNull;
    if (i == null || !i.active || !d.foodType.allows(i.diet)) return 'Some items do not suit the food type.';
  }
  if ([d.functionType, d.locality, d.notes, ...d.customItems].any(hasContactInfo)) return contactInfoMessage;
  if (d.chefIds.isEmpty) return 'Select at least one chef.';
  if (d.chefIds.length > 20) return 'Select up to 20 chefs.';
  return null;
}

/// The same checks as the database, for an instant answer in the app.
String? poojariRequestProblem(PoojariRequestDraft d, DateTime now) {
  if (d.poojaType.isEmpty) return 'Choose the pooja.';
  if (!d.eventAt.isAfter(now.add(const Duration(hours: poojariReplyHours)))) {
    return 'For a function within 12 hours, use Emergency.';
  }
  if (d.eventAt.isAfter(now.add(const Duration(days: 365)))) return 'Pick a date within a year.';
  if (d.notes.length > 500) return 'Notes can be up to 500 letters.';
  if (hasContactInfo(d.notes)) return contactInfoMessage;
  return null;
}
