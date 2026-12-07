import '../models/models.dart';

/// Prices, rates and bidding rules. The super admin edits these; the
/// database enforces them. The app checks them too, for an instant answer.
class AuctionRules {
  const AuctionRules({
    this.demandThreshold = 3,
    this.minRaise = 250,
    this.maxMultipleOfCurrent = 3,
    this.antiSnipeWindow = const Duration(minutes: 5),
    this.antiSnipeExtension = const Duration(minutes: 5),
    this.holdDepositPercent = 20,
    this.platformSharePercent = 50,
    this.emergencySurchargePercent = 30,
    this.emergencyWindowHours = 48,
    this.standardCommissionPercent = 0,
    this.referralRewardPoojari = 100,
    this.referralRewardChef = 100,
  });

  /// Requests for the same provider, date and time that open an auction.
  final int demandThreshold;
  final int minRaise;

  /// Bids above this multiple of the current price are treated as typos.
  final int maxMultipleOfCurrent;
  final Duration antiSnipeWindow;
  final Duration antiSnipeExtension;
  final int holdDepositPercent;

  /// Platform's share of the amount above base fee (bids and emergency surcharge).
  final int platformSharePercent;
  final int emergencySurchargePercent;
  final int emergencyWindowHours;

  /// Platform's cut of a normal booking (0 = free).
  final int standardCommissionPercent;

  /// Paid to whoever registers a new poojari / chef, after that provider's
  /// first booking. 0 turns it off.
  final int referralRewardPoojari;
  final int referralRewardChef;
  int referralReward(ProviderType t) => t == ProviderType.poojari ? referralRewardPoojari : referralRewardChef;

  AuctionRules copyWith({
    int? demandThreshold,
    int? minRaise,
    int? maxMultipleOfCurrent,
    int? holdDepositPercent,
    int? platformSharePercent,
    int? emergencySurchargePercent,
    int? emergencyWindowHours,
    int? standardCommissionPercent,
    int? referralRewardPoojari,
    int? referralRewardChef,
  }) =>
      AuctionRules(
        demandThreshold: demandThreshold ?? this.demandThreshold,
        minRaise: minRaise ?? this.minRaise,
        maxMultipleOfCurrent: maxMultipleOfCurrent ?? this.maxMultipleOfCurrent,
        antiSnipeWindow: antiSnipeWindow,
        antiSnipeExtension: antiSnipeExtension,
        holdDepositPercent: holdDepositPercent ?? this.holdDepositPercent,
        platformSharePercent: platformSharePercent ?? this.platformSharePercent,
        emergencySurchargePercent: emergencySurchargePercent ?? this.emergencySurchargePercent,
        emergencyWindowHours: emergencyWindowHours ?? this.emergencyWindowHours,
        standardCommissionPercent: standardCommissionPercent ?? this.standardCommissionPercent,
        referralRewardPoojari: referralRewardPoojari ?? this.referralRewardPoojari,
        referralRewardChef: referralRewardChef ?? this.referralRewardChef,
      );

  /// Returns a problem with these values, or null if they are usable.
  String? problem() {
    if (demandThreshold < 2) return 'Bidding needs at least 2 requests.';
    if (minRaise <= 0) return 'Minimum raise must be above ₹0.';
    if (maxMultipleOfCurrent < 2) return 'Typo limit must be at least 2×.';
    for (final p in [holdDepositPercent, platformSharePercent, standardCommissionPercent]) {
      if (p < 0 || p > 100) return 'Percentages must be between 0 and 100.';
    }
    if (emergencySurchargePercent < 0 || emergencySurchargePercent > 300) {
      return 'Emergency surcharge must be between 0% and 300%.';
    }
    if (emergencyWindowHours < 1 || emergencyWindowHours > 168) {
      return 'Emergency window must be between 1 and 168 hours.';
    }
    for (final r in [referralRewardPoojari, referralRewardChef]) {
      if (r < 0 || r > 10000) return 'Referral rewards must be between ₹0 and ₹10,000.';
    }
    return null;
  }

  bool isHighDemand(int requestCount) => requestCount >= demandThreshold;

  int minimumNextBid(Auction a) =>
      a.topBid == null ? a.provider.baseFee : a.topBid!.amount + minRaise;

  /// Returns an error message, or null if the bid is allowed.
  String? validate(Auction a, int amount, DateTime now) {
    if (a.isClosed(now)) return 'Bidding for this slot has closed.';
    if (!a.canBid) return 'Only families who requested this slot can bid.';
    if (a.iAmWinning) return 'You are already the top bidder.';
    final min = minimumNextBid(a);
    if (amount < min) return 'Bid at least ${formatInr(min)}.';
    if (amount > a.currentPrice * maxMultipleOfCurrent) {
      return 'That is over $maxMultipleOfCurrent× the current bid. Check the amount.';
    }
    return null;
  }

  /// A bid in the last few minutes pushes the close time back, so nobody
  /// can win by bidding at the final second.
  DateTime closeTimeAfterBid(Auction a, DateTime now) =>
      a.closesAt.difference(now) < antiSnipeWindow
          ? a.closesAt.add(antiSnipeExtension)
          : a.closesAt;

  int holdDeposit(int amount) => (amount * holdDepositPercent / 100).ceil();

  /// Base fee plus the emergency surcharge, rounded up to the rupee.
  int emergencyPrice(int baseFee) => baseFee + (baseFee * emergencySurchargePercent / 100).ceil();
}

/// Formats rupees with Indian digit grouping: 1234567 -> ₹12,34,567.
String formatInr(int amount) {
  final neg = amount < 0;
  var s = amount.abs().toString();
  if (s.length > 3) {
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    s = '${parts.join(',')},$last3';
  }
  return '${neg ? '-' : ''}₹$s';
}
