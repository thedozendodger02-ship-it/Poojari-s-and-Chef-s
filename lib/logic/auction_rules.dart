import '../models/models.dart';

/// Business rules for bidding. Keep these identical on the server: the app
/// checks them for a quick answer, the server must check them again.
class AuctionRules {
  const AuctionRules({
    this.demandThreshold = 3,
    this.minRaise = 250,
    this.maxMultipleOfCurrent = 3,
    this.antiSnipeWindow = const Duration(minutes: 5),
    this.antiSnipeExtension = const Duration(minutes: 5),
    this.holdDepositPercent = 20,
  });

  /// Requests for the same provider, date and time that open an auction.
  final int demandThreshold;
  final int minRaise;

  /// Bids above this multiple of the current price are treated as typos.
  final int maxMultipleOfCurrent;
  final Duration antiSnipeWindow;
  final Duration antiSnipeExtension;
  final int holdDepositPercent;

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
