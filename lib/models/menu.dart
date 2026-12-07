// Dakshina, the chef menu catalogue, cooking requests, quotes, reviews and
// in-app notifications.

/// App language, chosen once on the first screen ('te' or 'en').
String appLanguage = 'te';

/// Telugu name when Telugu was chosen and one is given.
String localName(String en, String te) => appLanguage == 'te' && te.trim().isNotEmpty ? te : en;

/// satvik < veg < nonveg. A request shows items up to its food type.
/// Pure Satvik: no onion, garlic, egg or non-veg.
enum FoodType { satvik, veg, nonveg }

extension FoodTypeX on FoodType {
  static FoodType parse(Object? v) => FoodType.values.firstWhere((f) => f.name == v, orElse: () => FoodType.veg);

  /// Whether an item of food type [item] may be on a [this] request.
  bool allows(FoodType item) => item.index <= index;
}

class PoojaType {
  const PoojaType({required this.key, required this.nameEn, required this.nameTe, this.sort = 0});
  final String key;
  final String nameEn;
  final String nameTe;
  final int sort;
  String get name => localName(nameEn, nameTe);
}

/// One pooja a poojari performs and his dakshina for it.
class PoojaDakshina {
  const PoojaDakshina({required this.providerId, required this.poojaType, required this.dakshina,
      this.muhurthamDakshina});
  final String providerId;
  final String poojaType;
  final int dakshina;

  /// Applies on the poojari's own muhurtham days.
  final int? muhurthamDakshina;

  /// The one price the family sees for that day.
  int priceOn({required bool muhurtham}) => muhurtham ? (muhurthamDakshina ?? dakshina) : dakshina;
}

class MenuCategory {
  const MenuCategory({required this.id, required this.nameEn, this.nameTe = '', this.sort = 0, this.active = true});
  final String id;
  final String nameEn;
  final String nameTe;
  final int sort;
  final bool active;
  String get name => localName(nameEn, nameTe);

  MenuCategory copyWith({String? nameEn, String? nameTe, int? sort, bool? active}) => MenuCategory(
      id: id, nameEn: nameEn ?? this.nameEn, nameTe: nameTe ?? this.nameTe, sort: sort ?? this.sort,
      active: active ?? this.active);
}

class MenuItem {
  const MenuItem({required this.id, required this.categoryId, required this.nameEn, this.nameTe = '',
      required this.diet, this.sort = 0, this.active = true});
  final String id;
  final String categoryId;
  final String nameEn;
  final String nameTe;
  final FoodType diet;
  final int sort;
  final bool active;
  String get name => localName(nameEn, nameTe);

  MenuItem copyWith({String? categoryId, String? nameEn, String? nameTe, FoodType? diet, bool? active}) => MenuItem(
      id: id, categoryId: categoryId ?? this.categoryId, nameEn: nameEn ?? this.nameEn,
      nameTe: nameTe ?? this.nameTe, diet: diet ?? this.diet, sort: sort, active: active ?? this.active);
}

class WorkPhoto {
  const WorkPhoto({required this.id, required this.providerId, this.url, this.bytes});
  final String id;
  final String providerId;

  /// Network URL, or `asset:path` in demo mode.
  final String? url;
  final List<int>? bytes;
}

class Review {
  const Review({required this.providerId, required this.stars, required this.comment, required this.createdAt});
  final String providerId;
  final int stars;
  final String comment;
  final DateTime createdAt;
}

enum ChefRequestStatus { open, booked, cancelled, expired }

enum InviteStatus { invited, declined, quoted, selected, notSelected }

extension InviteStatusX on InviteStatus {
  String get dbName => this == InviteStatus.notSelected ? 'not_selected' : name;
  static InviteStatus? parse(Object? v) =>
      v == null ? null : InviteStatus.values.firstWhere((s) => s.dbName == v, orElse: () => InviteStatus.invited);
}

/// A catalogue item, or something the family typed in.
class RequestItem {
  const RequestItem({this.itemId, this.customName});
  final String? itemId;
  final String? customName;
}

/// A family's cooking request, sent to the chefs they chose.
class ChefRequest {
  ChefRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.foodType,
    required this.plates,
    required this.functionType,
    required this.eventAt,
    required this.locality,
    required this.notes,
    required this.madi,
    required this.naivedyamFirst,
    required this.deadlineHours,
    required this.quoteDeadline,
    required this.items,
    required this.createdAt,
    this.extended = false,
    this.status = ChefRequestStatus.open,
    this.selectedQuoteId,
    this.bookingId,
    this.fromBookingId,
    this.iAmCustomer = true,
    this.myInviteStatus,
  });

  final String id;
  final String customerId;
  final String customerName;
  final FoodType foodType;
  final int plates;
  final String functionType;
  final DateTime eventAt;
  final String locality;
  final String notes;

  /// Pure Satvik extras: cooking after bath (madi), naivedyam before serving.
  final bool madi;
  final bool naivedyamFirst;
  final int deadlineHours;
  DateTime quoteDeadline;
  bool extended;
  ChefRequestStatus status;
  String? selectedQuoteId;
  String? bookingId;
  final String? fromBookingId;
  final List<RequestItem> items;
  final DateTime createdAt;
  final bool iAmCustomer;

  /// For a chef: their own invitation. Chefs never see who else was asked.
  InviteStatus? myInviteStatus;

  bool takesQuotes(DateTime now) => status == ChefRequestStatus.open && now.isBefore(quoteDeadline);
  List<String> get itemIds => [for (final i in items) if (i.itemId != null) i.itemId!];
  List<String> get customItems => [for (final i in items) if (i.customName != null) i.customName!];
}

class ChefInvite {
  ChefInvite({required this.requestId, required this.providerId, required this.status});
  final String requestId;
  final String providerId;
  InviteStatus status;
}

/// What the quote includes, besides cooking.
class QuoteIncludes {
  const QuoteIncludes({this.groceries = false, this.vessels = false, this.servingStaff = false,
      this.cleaning = false, this.leavesPlates = false});
  final bool groceries;
  final bool vessels;
  final bool servingStaff;
  final bool cleaning;
  final bool leavesPlates;
  int get count => [groceries, vessels, servingStaff, cleaning, leavesPlates].where((x) => x).length;
}

class ChefQuote {
  ChefQuote({required this.id, required this.requestId, required this.providerId, required this.perPlate,
      required this.total, required this.includes, this.note = '', required this.updatedAt});
  final String id;
  final String requestId;
  final String providerId;
  final int perPlate;

  /// Price per plate × plates.
  final int total;
  final QuoteIncludes includes;
  final String note;
  final DateTime updatedAt;
}

class ChefRequestDraft {
  const ChefRequestDraft({
    required this.foodType,
    required this.plates,
    required this.functionType,
    required this.eventAt,
    required this.locality,
    this.notes = '',
    this.madi = false,
    this.naivedyamFirst = false,
    this.deadlineHours = 24,
    required this.itemIds,
    this.customItems = const [],
    required this.chefIds,
    this.fromBookingId,
  });
  final FoodType foodType;
  final int plates;
  final String functionType;
  final DateTime eventAt;
  final String locality;
  final String notes;
  final bool madi;
  final bool naivedyamFirst;
  final int deadlineHours;
  final List<String> itemIds;
  final List<String> customItems;
  final List<String> chefIds;
  final String? fromBookingId;
}

/// A chef who can take a request: how many of the chosen items they cook.
class ChefMatch {
  const ChefMatch({required this.providerId, required this.matched, required this.total, this.missing = const []});
  final String providerId;
  final int matched;
  final int total;
  final List<String> missing;
  bool get all => matched == total;
}

/// Shown in the app; the text is made from [kind] and [params] in the
/// user's language.
class AppNotification {
  AppNotification({required this.id, required this.kind, this.params = const {}, this.refId, this.read = false,
      required this.createdAt});
  final String id;
  final String kind;
  final Map<String, dynamic> params;
  final String? refId;
  bool read;
  final DateTime createdAt;
}

/// "Ask all poojaris": a family posts a pooja, date and place; every free
/// poojari who does that pooja replies with his own dakshina.
class PoojariRequest {
  PoojariRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.poojaType,
    required this.eventAt,
    required this.locality,
    required this.notes,
    required this.replyDeadline,
    required this.createdAt,
    this.status = ChefRequestStatus.open,
    this.selectedReplyId,
    this.bookingId,
    this.iAmCustomer = true,
    this.myInviteStatus,
    this.invitedCount,
  });
  final String id;
  final String customerId;
  final String customerName;
  final String poojaType;
  final DateTime eventAt;
  final String locality;
  final String notes;
  final DateTime replyDeadline;
  final DateTime createdAt;
  ChefRequestStatus status;
  String? selectedReplyId;
  String? bookingId;
  final bool iAmCustomer;

  /// For a poojari: his own invitation ([InviteStatus.quoted] = replied).
  InviteStatus? myInviteStatus;

  /// For the family: how many poojaris got it.
  int? invitedCount;

  bool takesReplies(DateTime now) => status == ChefRequestStatus.open && now.isBefore(replyDeadline);
}

/// Hours poojaris have to reply (same as the database).
const poojariReplyHours = 12;

class PoojariInvite {
  PoojariInvite({required this.requestId, required this.providerId, required this.status});
  final String requestId;
  final String providerId;
  InviteStatus status;
}

/// Database names: 'replied' is [InviteStatus.quoted].
InviteStatus? parsePoojariInvite(Object? v) => v == 'replied' ? InviteStatus.quoted : InviteStatusX.parse(v);

class PoojariReply {
  PoojariReply({required this.id, required this.requestId, required this.providerId, required this.dakshina,
      this.note = '', required this.updatedAt});
  final String id;
  final String requestId;
  final String providerId;
  final int dakshina;
  final String note;
  final DateTime updatedAt;
}

class PoojariRequestDraft {
  const PoojariRequestDraft({required this.poojaType, required this.eventAt, required this.locality, this.notes = ''});
  final String poojaType;
  final DateTime eventAt;
  final String locality;
  final String notes;
}

/// Phone numbers, emails and links: not allowed in what chefs and families
/// write to each other (same check as the database).
bool hasContactInfo(String? t) {
  final s = t ?? '';
  if (s.isEmpty) return false;
  if (RegExp(r'[0-9]{8,}').hasMatch(s.replaceAll(RegExp(r'[\s().+-]'), ''))) return true;
  if (RegExp(r'[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}', caseSensitive: false).hasMatch(s)) return true;
  if (RegExp(r'(https?://|www\.|wa\.me|\.com\b|\.in\b)', caseSensitive: false).hasMatch(s)) return true;
  return RegExp(r'(whats ?app|telegram|instagram|facebook)', caseSensitive: false).hasMatch(s);
}

const contactInfoMessage = 'Phone numbers, emails and links are not allowed here. Shubhakaryam connects you.';

/// Date only, as the database stores days.
DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
String dayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
