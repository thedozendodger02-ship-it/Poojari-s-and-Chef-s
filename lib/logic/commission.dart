/// How the money from one booking is split: the platform takes a flat
/// percentage of the price (0 for poojaris unless the super admin changes
/// it). Extra dakshina is never included.
class CommissionSplit {
  const CommissionSplit._({required this.total, required this.platformCommission, required this.providerPayout});

  factory CommissionSplit.of({required int price, required int commissionPercent}) {
    if (price < 0) throw ArgumentError.value(price, 'price');
    // Rounded down to whole rupees; any odd rupee goes to the provider.
    final c = (price * commissionPercent / 100).floor();
    return CommissionSplit._(total: price, platformCommission: c, providerPayout: price - c);
  }

  final int total;
  final int platformCommission;
  final int providerPayout;
}
