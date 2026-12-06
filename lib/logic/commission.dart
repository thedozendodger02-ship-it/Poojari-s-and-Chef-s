/// How the money from one booking is split.
///
/// Rule: the provider always gets their base fee. Anything bid above the
/// base fee is "extra"; the platform takes [platformShare] of the extra and
/// the provider keeps the rest.
class CommissionSplit {
  const CommissionSplit._({
    required this.total,
    required this.baseFee,
    required this.extra,
    required this.platformCommission,
    required this.providerPayout,
  });

  factory CommissionSplit.calculate({
    required int baseFee,
    required int winningBid,
    double platformShare = 0.5,
  }) {
    if (baseFee < 0) throw ArgumentError.value(baseFee, 'baseFee');
    if (winningBid < baseFee) {
      throw ArgumentError('Winning bid ($winningBid) is below base fee ($baseFee)');
    }
    final extra = winningBid - baseFee;
    // Rounded down to whole rupees; any odd rupee goes to the provider.
    final commission = (extra * platformShare).floor();
    return CommissionSplit._(
      total: winningBid,
      baseFee: baseFee,
      extra: extra,
      platformCommission: commission,
      providerPayout: winningBid - commission,
    );
  }

  /// Emergency booking: base fee + surcharge; the platform shares the surcharge.
  factory CommissionSplit.emergency({
    required int baseFee,
    required int surchargePercent,
    double platformShare = 0.5,
  }) =>
      CommissionSplit.calculate(
        baseFee: baseFee,
        winningBid: baseFee + (baseFee * surchargePercent / 100).ceil(),
        platformShare: platformShare,
      );

  /// Normal booking: a flat percentage of the price (often 0).
  factory CommissionSplit.standard({required int price, required int commissionPercent}) {
    final c = (price * commissionPercent / 100).floor();
    return CommissionSplit._(total: price, baseFee: price, extra: 0, platformCommission: c, providerPayout: price - c);
  }

  final int total;
  final int baseFee;
  final int extra;
  final int platformCommission;
  final int providerPayout;
}
