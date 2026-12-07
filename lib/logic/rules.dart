import '../models/models.dart';

/// Rates and rules. The super admin edits these; the database enforces
/// them. The app checks them too, for an instant answer.
class AppRules {
  const AppRules({
    this.holdDepositPercent = 20,
    this.emergencySurchargePercent = 30,
    this.emergencyWindowHours = 48,
    this.standardCommissionPercent = 0,
    this.poojariCommissionPercent = 0,
    this.referralRewardPoojari = 100,
    this.referralRewardChef = 100,
    this.minPlateVeg = 120,
    this.minPlateNonveg = 200,
    this.minPlateSatvik = 150,
  });

  final int holdDepositPercent;

  /// Added to a poojari's basic dakshina for emergencies. Chefs set their
  /// own emergency rate per plate.
  final int emergencySurchargePercent;
  final int emergencyWindowHours;

  /// Platform's cut of chef bookings (0 = free).
  final int standardCommissionPercent;

  /// Platform's cut of dakshina (0 = free). Never taken on extra dakshina.
  final int poojariCommissionPercent;

  /// Paid to whoever registers a new poojari / chef, after that provider's
  /// first booking. 0 turns it off.
  final int referralRewardPoojari;
  final int referralRewardChef;
  int referralReward(ProviderType t) => t == ProviderType.poojari ? referralRewardPoojari : referralRewardChef;

  /// Quotes below these (rupees per plate) are refused.
  final int minPlateVeg;
  final int minPlateNonveg;
  final int minPlateSatvik;
  int minPerPlate(FoodType f) => switch (f) {
        FoodType.satvik => minPlateSatvik,
        FoodType.veg => minPlateVeg,
        FoodType.nonveg => minPlateNonveg,
      };

  int commissionPercent(ProviderType t) =>
      t == ProviderType.poojari ? poojariCommissionPercent : standardCommissionPercent;

  AppRules copyWith({
    int? holdDepositPercent,
    int? emergencySurchargePercent,
    int? emergencyWindowHours,
    int? standardCommissionPercent,
    int? poojariCommissionPercent,
    int? referralRewardPoojari,
    int? referralRewardChef,
    int? minPlateVeg,
    int? minPlateNonveg,
    int? minPlateSatvik,
  }) =>
      AppRules(
        holdDepositPercent: holdDepositPercent ?? this.holdDepositPercent,
        emergencySurchargePercent: emergencySurchargePercent ?? this.emergencySurchargePercent,
        emergencyWindowHours: emergencyWindowHours ?? this.emergencyWindowHours,
        standardCommissionPercent: standardCommissionPercent ?? this.standardCommissionPercent,
        poojariCommissionPercent: poojariCommissionPercent ?? this.poojariCommissionPercent,
        referralRewardPoojari: referralRewardPoojari ?? this.referralRewardPoojari,
        referralRewardChef: referralRewardChef ?? this.referralRewardChef,
        minPlateVeg: minPlateVeg ?? this.minPlateVeg,
        minPlateNonveg: minPlateNonveg ?? this.minPlateNonveg,
        minPlateSatvik: minPlateSatvik ?? this.minPlateSatvik,
      );

  /// Returns a problem with these values, or null if they are usable.
  String? problem() {
    for (final p in [holdDepositPercent, standardCommissionPercent, poojariCommissionPercent]) {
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
    for (final m in [minPlateVeg, minPlateNonveg, minPlateSatvik]) {
      if (m < 1 || m > 10000) return 'Minimum per plate must be between ₹1 and ₹10,000.';
    }
    return null;
  }

  int holdDeposit(int amount) => (amount * holdDepositPercent / 100).ceil();

  /// Poojari: basic dakshina plus the emergency surcharge, rounded up.
  int emergencyPrice(int baseFee) => baseFee + (baseFee * emergencySurchargePercent / 100).ceil();

  /// What a provider charges for an emergency request, or null if a chef
  /// has not set an emergency rate.
  int? emergencyPriceFor(ServiceProvider p, {int? guests}) => p.type == ProviderType.chef
      ? (p.emergencyPlateRate == null ? null : p.emergencyPlateRate! * (guests ?? 0))
      : emergencyPrice(p.baseFee);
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
