import 'dart:typed_data';

import '../logic/location.dart';
import 'menu.dart';

export 'menu.dart';

enum ProviderType { poojari, chef }

extension ProviderTypeLabel on ProviderType {
  String get label => this == ProviderType.poojari ? 'Poojari' : 'Chef';
  String get dbName => name;
  static ProviderType parse(Object? v) => v == 'chef' ? ProviderType.chef : ProviderType.poojari;
}

/// customer < provider < admin (verifies providers) < superAdmin (prices, rates, roles).
enum UserRole { customer, provider, admin, superAdmin }

extension UserRoleX on UserRole {
  bool get isAdmin => this == UserRole.admin || this == UserRole.superAdmin;
  bool get isSuperAdmin => this == UserRole.superAdmin;
  String get dbName => this == UserRole.superAdmin ? 'super_admin' : name;
  String get label => switch (this) {
        UserRole.customer => 'Customer',
        UserRole.provider => 'Provider',
        UserRole.admin => 'Admin',
        UserRole.superAdmin => 'Super admin',
      };
  static UserRole parse(Object? v) => switch (v) {
        'super_admin' => UserRole.superAdmin,
        'admin' => UserRole.admin,
        'provider' => UserRole.provider,
        _ => UserRole.customer,
      };
}

class Profile {
  const Profile({required this.id, required this.name, this.phone, this.locality, this.role = UserRole.customer,
      this.upiId, this.termsVersion});
  final String id;
  final String name;
  final String? phone;
  final String? locality;
  final UserRole role;

  /// Where referral rewards are sent, e.g. name@okaxis.
  final String? upiId;

  /// The version of the terms and privacy policy this person agreed to.
  final String? termsVersion;

  Profile copyWith({UserRole? role, String? upiId, String? termsVersion}) => Profile(
      id: id, name: name, phone: phone, locality: locality, role: role ?? this.role, upiId: upiId ?? this.upiId,
      termsVersion: termsVersion ?? this.termsVersion);

  /// Same person with [termsVersion] set exactly (null = not agreed).
  Profile withTerms(String? v) =>
      Profile(id: id, name: name, phone: phone, locality: locality, role: role, upiId: upiId, termsVersion: v);
}

/// A poojari or chef registered on the platform.
class ServiceProvider {
  ServiceProvider({
    required this.id,
    required this.type,
    required this.name,
    required this.specialities,
    required this.languages,
    required this.city,
    required this.baseFee,
    this.expectedFee,
    this.rating,
    this.completedBookings = 0,
    this.availableDays = const {},
    this.verified = false,
    this.emergencyAvailable = false,
    this.idProofPath,
    this.photoUrl,
    this.photoBytes,
    this.userId,
    this.addedBy,
    this.experienceYears,
    this.maxPlates,
    this.servesVeg = true,
    this.servesNonveg = false,
    this.pureSatvik = false,
    this.emergencyPlateRate,
    this.emergencyDakshina,
    this.reviewCount = 0,
  });

  final String id;
  final ProviderType type;
  final String name;
  final String specialities;
  final String languages;
  final String city;

  /// Poojaris: their lowest dakshina (they set it). Chefs: the usual
  /// price the super admin set.
  final int baseFee;

  /// What the provider asked for when registering.
  final int? expectedFee;
  final double? rating;
  final int completedBookings;
  final Set<String> availableDays;
  final bool verified;
  final bool emergencyAvailable;
  final String? idProofPath;

  /// Network URL, or `asset:path` for demo pictures.
  final String? photoUrl;

  /// A photo picked on this phone and not yet reloaded from the server.
  final Uint8List? photoBytes;
  bool get hasPhoto => photoUrl != null || photoBytes != null;

  /// The account that runs this listing. Null until the provider signs in
  /// with their phone number; admins answer their requests until then.
  final String? userId;
  bool get hasApp => userId != null;

  /// Who registered this provider for a referral reward (null = themselves).
  final String? addedBy;

  final int? experienceYears;

  /// "Senior Poojari" from 20 years.
  bool get isSenior => (experienceYears ?? 0) >= 20;

  // Chefs only.
  /// Most plates they can cook for at one function.
  final int? maxPlates;
  final bool servesVeg;
  final bool servesNonveg;

  /// Cooks Pure Satvik food: no onion, garlic, egg or non-veg.
  final bool pureSatvik;

  /// Rate per plate for emergency bookings.
  final int? emergencyPlateRate;

  /// Poojaris: their own dakshina for an emergency (set by them alone).
  final int? emergencyDakshina;
  final int reviewCount;

  bool cooks(FoodType f) => switch (f) {
        FoodType.satvik => pureSatvik,
        FoodType.veg => servesVeg,
        FoodType.nonveg => servesNonveg,
      };

  String get initials {
    final words = name
        .replaceFirst(RegExp(r'^(Pt\.|Chef|Acharya)\s+'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  ServiceProvider copyWith({int? baseFee, bool? verified, bool? emergencyAvailable, String? idProofPath,
          String? photoUrl, Uint8List? photoBytes, String? userId, double? rating, int? reviewCount,
          int? completedBookings, int? maxPlates, bool clearMaxPlates = false, bool? servesVeg, bool? servesNonveg,
          bool? pureSatvik, int? emergencyPlateRate, bool clearEmergencyRate = false, int? emergencyDakshina,
          bool clearEmergencyDakshina = false}) =>
      ServiceProvider(
        id: id, type: type, name: name, specialities: specialities, languages: languages, city: city,
        baseFee: baseFee ?? this.baseFee, expectedFee: expectedFee, rating: rating ?? this.rating,
        completedBookings: completedBookings ?? this.completedBookings, availableDays: availableDays,
        verified: verified ?? this.verified,
        emergencyAvailable: emergencyAvailable ?? this.emergencyAvailable,
        idProofPath: idProofPath ?? this.idProofPath,
        photoUrl: photoUrl ?? this.photoUrl,
        photoBytes: photoBytes ?? this.photoBytes,
        userId: userId ?? this.userId,
        addedBy: addedBy,
        experienceYears: experienceYears,
        maxPlates: clearMaxPlates ? null : maxPlates ?? this.maxPlates,
        servesVeg: servesVeg ?? this.servesVeg,
        servesNonveg: servesNonveg ?? this.servesNonveg,
        pureSatvik: pureSatvik ?? this.pureSatvik,
        emergencyPlateRate: clearEmergencyRate ? null : emergencyPlateRate ?? this.emergencyPlateRate,
        emergencyDakshina: clearEmergencyDakshina ? null : emergencyDakshina ?? this.emergencyDakshina,
        reviewCount: reviewCount ?? this.reviewCount,
      );
}

/// A provider's phone and location: seen by admins, the provider and who
/// registered them, never by families.
class ProviderPrivate {
  const ProviderPrivate({required this.providerId, this.phone, this.location, this.callConfirmed = false});
  final String providerId;
  final String? phone;
  final GeoPoint? location;

  /// An admin called this (referred) provider and they agreed to be listed.
  final bool callConfirmed;

  ProviderPrivate copyWith({GeoPoint? location, bool? callConfirmed}) => ProviderPrivate(
      providerId: providerId, phone: phone, location: location ?? this.location,
      callConfirmed: callConfirmed ?? this.callConfirmed);
}

/// pending: waiting for approval and the provider's first function being done;
/// earned: owed to the referrer; paid: sent by UPI.
enum ReferralStatus { pending, earned, paid, cancelled }

extension ReferralStatusX on ReferralStatus {
  static ReferralStatus parse(Object? v) =>
      ReferralStatus.values.firstWhere((s) => s.name == v, orElse: () => ReferralStatus.pending);
}

class ReferralReward {
  ReferralReward({
    required this.id,
    required this.providerId,
    required this.referrerId,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.note = '',
  });
  final String id;
  final String providerId;
  final String referrerId;
  final int amount;
  ReferralStatus status;
  final DateTime createdAt;
  String note;
}

/// Someone registering a poojari or chef they know.
class ReferralDraft {
  const ReferralDraft({
    required this.type,
    required this.name,
    required this.phone,
    required this.specialities,
    required this.languages,
    required this.expectedFee,
    required this.availableDays,
    required this.photo,
    required this.photoName,
    required this.idProof,
    required this.idProofName,
    required this.location,
    this.dakshina = const {},
  });
  final ProviderType type;
  final String name;
  final String phone;          // 10 digits
  final String specialities;
  final String languages;
  final int expectedFee;
  final Set<String> availableDays;
  final Uint8List photo;
  final String photoName;
  final Uint8List idProof;
  final String idProofName;
  final GeoPoint location;

  /// Poojaris: their dakshina per pooja (pooja key -> rupees), as they told it.
  final Map<String, int> dakshina;
}

/// Mobile numbers are compared by their last 10 digits.
String digits10(String? phone) {
  final d = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  return d.length <= 10 ? d : d.substring(d.length - 10);
}

bool isValidMobile(String phone) => RegExp(r'^[6-9]\d{9}$').hasMatch(digits10(phone)) && digits10(phone).length == 10;

enum BookingStatus { pending, confirmed, declined, inAuction, won, lost, cancelled }

extension BookingStatusX on BookingStatus {
  static BookingStatus parse(Object? v) => switch (v) {
        'confirmed' => BookingStatus.confirmed,
        'declined' => BookingStatus.declined,
        'in_auction' => BookingStatus.inAuction,
        'won' => BookingStatus.won,
        'lost' => BookingStatus.lost,
        'cancelled' => BookingStatus.cancelled,
        _ => BookingStatus.pending,
      };
  String get label => switch (this) {
        BookingStatus.pending => 'Waiting for provider',
        BookingStatus.confirmed => 'Confirmed',
        BookingStatus.declined => 'Declined',
        BookingStatus.inAuction => 'In bidding',
        BookingStatus.won => 'Won',
        BookingStatus.lost => 'Outbid',
        BookingStatus.cancelled => 'Cancelled',
      };
  bool get isBooked => this == BookingStatus.confirmed || this == BookingStatus.won;
}

/// A normal booking request, seen by the family or by the provider.
class BookingRequest {
  BookingRequest({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.providerType,
    required this.customerName,
    required this.customerLocality,
    required this.slot,
    required this.status,
    required this.price,
    this.providerPhone,
    this.customerPhone,
    this.providerPayout,
    this.iAmCustomer = true,
    this.providerHasApp = true,
    this.poojaType,
    this.extraDakshina = 0,
    this.chefRequestId,
    this.poojariRequestId,
    this.doneAt,
    this.reviewed = false,
  });

  final String id;
  final String providerId;
  final String providerName;
  final ProviderType providerType;
  final String customerName;
  final String? customerLocality;
  final DateTime slot;
  BookingStatus status;
  final int price;
  int? providerPayout;

  /// Admins only: families call Shubhakaryam instead.
  final String? providerPhone;

  /// A poojari sees the family's number once booked; chefs never.
  String? customerPhone;
  final bool iAmCustomer;

  /// False: the provider has no app yet, so an admin answers for them.
  final bool providerHasApp;

  /// Poojari bookings: which pooja (a key of [PoojaType]).
  final String? poojaType;

  /// Optional gesture after booking; private to this family and the poojari.
  int extraDakshina;

  /// Chef bookings made from a cooking request.
  final String? chefRequestId;

  /// Poojari bookings made from "Ask all poojaris".
  final String? poojariRequestId;

  /// When the family (or an admin, after calling) marked the function done.
  DateTime? doneAt;
  bool reviewed;
}

enum EmergencyStatus { open, accepted, cancelled, expired }

extension EmergencyStatusX on EmergencyStatus {
  static EmergencyStatus parse(Object? v) => switch (v) {
        'accepted' => EmergencyStatus.accepted,
        'cancelled' => EmergencyStatus.cancelled,
        'expired' => EmergencyStatus.expired,
        _ => EmergencyStatus.open,
      };
  String get label => switch (this) {
        EmergencyStatus.open => 'Looking for a provider',
        EmergencyStatus.accepted => 'Accepted',
        EmergencyStatus.cancelled => 'Cancelled',
        EmergencyStatus.expired => 'Expired',
      };
}

/// An urgent need posted to every available provider of a type.
class EmergencyRequest {
  EmergencyRequest({
    required this.id,
    required this.type,
    required this.occasion,
    required this.neededAt,
    required this.locality,
    required this.status,
    required this.customerName,
    this.guests,
    this.maxBudget,
    this.notes = '',
    this.providerId,
    this.providerName,
    this.providerPhone,
    this.customerPhone,
    this.price,
    this.providerPayout,
    this.myPrice,
    this.iAmCustomer = true,
    this.doneAt,
  });

  final String id;
  final ProviderType type;
  final String occasion;
  final DateTime neededAt;
  final String locality;
  EmergencyStatus status;
  final String customerName;
  final int? guests;
  final int? maxBudget;
  final String notes;
  String? providerId;
  String? providerName;
  String? providerPhone;
  String? customerPhone;
  int? price;
  int? providerPayout;

  /// For a provider looking at an open request: what they would charge.
  final int? myPrice;
  final bool iAmCustomer;
  DateTime? doneAt;
}

class EmergencyDraft {
  const EmergencyDraft({
    required this.type,
    required this.occasion,
    required this.neededAt,
    required this.locality,
    this.guests,
    this.maxBudget,
    this.notes = '',
  });
  final ProviderType type;
  final String occasion;
  final DateTime neededAt;
  final String locality;
  final int? guests;
  final int? maxBudget;
  final String notes;
}

/// auction: old bidding records, kept as an archive.
enum EarningSource { auction, emergency, standard, chef }

/// One booking the platform earned from, for the admin view.
class EarningEntry {
  const EarningEntry({
    required this.source,
    required this.providerName,
    required this.baseFee,
    required this.total,
    required this.platformCommission,
    required this.providerPayout,
  });
  final EarningSource source;
  final String providerName;
  final int baseFee;
  final int total;
  final int platformCommission;
  final int providerPayout;
}

const _weekdays = {
  'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  'te': ['సోమ', 'మంగళ', 'బుధ', 'గురు', 'శుక్ర', 'శని', 'ఆది'],
};
const _months = {
  'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
  'te': ['జన', 'ఫిబ్ర', 'మార్చి', 'ఏప్రి', 'మే', 'జూన్', 'జులై', 'ఆగ', 'సెప్టెం', 'అక్టో', 'నవం', 'డిసెం'],
};

/// "Sat 19 Dec, 7:30 AM" / "శని 19 డిసెం, ఉదయం 7:30" in the phone's local time.
String formatSlot(DateTime t, {String? language}) {
  final lang = _weekdays.containsKey(language ?? appLanguage) ? (language ?? appLanguage) : 'en';
  final l = t.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final m = l.minute.toString().padLeft(2, '0');
  final day = '${_weekdays[lang]![l.weekday - 1]} ${l.day} ${_months[lang]![l.month - 1]}';
  if (lang == 'te') return '$day, ${_teluguPartOfDay(l.hour)} $h:$m';
  return '$day, $h:$m ${l.hour < 12 ? 'AM' : 'PM'}';
}

/// "Sat 19 Dec" without the time.
String formatDay(DateTime t, {String? language}) {
  final lang = _weekdays.containsKey(language ?? appLanguage) ? (language ?? appLanguage) : 'en';
  final l = t.toLocal();
  return '${_weekdays[lang]![l.weekday - 1]} ${l.day} ${_months[lang]![l.month - 1]} ${l.year}';
}

/// Telugu says the part of the day instead of AM/PM.
String _teluguPartOfDay(int hour) => switch (hour) {
      < 4 => 'రాత్రి',
      < 12 => 'ఉదయం',
      < 16 => 'మధ్యాహ్నం',
      < 19 => 'సాయంత్రం',
      _ => 'రాత్రి',
    };
