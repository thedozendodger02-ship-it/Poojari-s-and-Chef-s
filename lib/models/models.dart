enum ProviderType { poojari, chef }

extension ProviderTypeLabel on ProviderType {
  String get label => this == ProviderType.poojari ? 'Poojari' : 'Chef';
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
    this.rating,
    this.completedBookings = 0,
    this.availableDays = const {},
    this.verified = false,
  });

  final String id;
  final ProviderType type;
  final String name;
  final String specialities;
  final String languages;
  final String city;

  /// Fee the provider charges when there is no auction, in rupees.
  final int baseFee;
  final double? rating;
  final int completedBookings;
  final Set<String> availableDays;
  final bool verified;

  String get initials {
    final words = name
        .replaceFirst(RegExp(r'^(Pt\.|Chef|Acharya)\s+'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }
}

class Bid {
  Bid({required this.bidder, required this.amount, required this.placedAt, bool? isMine})
      : isMine = isMine ?? bidder == Bid.me;

  /// "You" or "Family in `locality`": other bidders are never named.
  final String bidder;
  final int amount;
  final DateTime placedAt;
  final bool isMine;
  static const me = 'You';
}

/// One provider's date/time slot that is open for bidding.
class Auction {
  Auction({
    required this.id,
    required this.provider,
    required this.slotLabel,
    required this.requestCount,
    required this.closesAt,
    this.canBid = true,
    List<Bid>? bids,
  }) : bids = bids ?? [];

  final String id;
  final ServiceProvider provider;
  final String slotLabel;
  final int requestCount;
  DateTime closesAt;

  /// Only families who requested this slot may bid.
  final bool canBid;

  /// Newest (highest) bid first.
  final List<Bid> bids;

  Bid? get topBid => bids.isEmpty ? null : bids.first;
  int get currentPrice => topBid?.amount ?? provider.baseFee;
  bool get iAmWinning => topBid?.isMine ?? false;
  bool get iHaveBid => bids.any((b) => b.isMine);
  bool isClosed(DateTime now) => !now.isBefore(closesAt);
}

/// A finished auction, used for the earnings view.
class ClosedAuction {
  const ClosedAuction({
    required this.providerName,
    required this.baseFee,
    required this.winningBid,
  });
  final String providerName;
  final int baseFee;
  final int winningBid;
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "Sat 19 Dec, 7:30 AM" in the phone's local time.
String formatSlot(DateTime t) {
  final l = t.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final m = l.minute.toString().padLeft(2, '0');
  return '${_weekdays[l.weekday - 1]} ${l.day} ${_months[l.month - 1]}, $h:$m ${l.hour < 12 ? 'AM' : 'PM'}';
}
