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
  Bid({required this.bidder, required this.amount, required this.placedAt});
  final String bidder;
  final int amount;
  final DateTime placedAt;
  bool get isMine => bidder == Bid.me;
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
    List<Bid>? bids,
  }) : bids = bids ?? [];

  final String id;
  final ServiceProvider provider;
  final String slotLabel;
  final int requestCount;
  DateTime closesAt;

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
