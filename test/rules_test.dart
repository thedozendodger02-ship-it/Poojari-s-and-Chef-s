import 'package:flutter_test/flutter_test.dart';
import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shubhakaryam/logic/auction_rules.dart';
import 'package:shubhakaryam/logic/commission.dart';
import 'package:shubhakaryam/models/models.dart';

void main() {
  group('CommissionSplit', () {
    test('platform takes 50% of the extra over base', () {
      final s = CommissionSplit.calculate(baseFee: 5100, winningBid: 8100);
      expect(s.extra, 3000);
      expect(s.platformCommission, 1500);
      expect(s.providerPayout, 6600);
    });
    test('no extra means no commission', () {
      final s = CommissionSplit.calculate(baseFee: 5100, winningBid: 5100);
      expect(s.platformCommission, 0);
      expect(s.providerPayout, 5100);
    });
    test('odd rupee goes to the provider', () {
      final s = CommissionSplit.calculate(baseFee: 1000, winningBid: 1251);
      expect(s.platformCommission, 125);
      expect(s.providerPayout, 1126);
    });
    test('bid below base is rejected', () {
      expect(() => CommissionSplit.calculate(baseFee: 5000, winningBid: 4000), throwsArgumentError);
    });
  });

  group('rates', () {
    test('emergency price adds the surcharge, platform shares the surcharge', () {
      const r = AuctionRules(emergencySurchargePercent: 30);
      expect(r.emergencyPrice(18000), 23400);
      final s = CommissionSplit.emergency(baseFee: 18000, surchargePercent: 30);
      expect(s.total, 23400);
      expect(s.platformCommission, 2700);
      expect(s.providerPayout, 20700);
    });
    test('standard commission', () {
      final s = CommissionSplit.standard(price: 18000, commissionPercent: 10);
      expect(s.platformCommission, 1800);
      expect(s.providerPayout, 16200);
      expect(CommissionSplit.standard(price: 5100, commissionPercent: 0).platformCommission, 0);
    });
    test('bad rates are refused', () {
      expect(const AuctionRules().problem(), isNull);
      expect(const AuctionRules(demandThreshold: 1).problem(), isNotNull);
      expect(const AuctionRules(platformSharePercent: 120).problem(), isNotNull);
      expect(const AuctionRules(emergencyWindowHours: 0).problem(), isNotNull);
    });
  });

  test('formatSlot', () {
    expect(formatSlot(DateTime(2026, 12, 19, 7, 30), language: 'en'), 'Sat 19 Dec, 7:30 AM');
    expect(formatSlot(DateTime(2026, 12, 27, 12, 5), language: 'en'), 'Sun 27 Dec, 12:05 PM');
    expect(formatSlot(DateTime(2026, 12, 19, 7, 30), language: 'te'), 'శని 19 డిసెం, ఉదయం 7:30');
    expect(formatSlot(DateTime(2026, 12, 27, 18, 0), language: 'te'), 'ఆది 27 డిసెం, సాయంత్రం 6:00');
  });

  test('formatInr uses Indian grouping', () {
    expect(formatInr(250), '₹250');
    expect(formatInr(8100), '₹8,100');
    expect(formatInr(1234567), '₹12,34,567');
  });

  group('bidding', () {
    late DateTime now;
    late MockBookingRepository repo;
    setUp(() {
      now = DateTime(2026, 12, 6, 12);
      repo = MockBookingRepository(simulateRivals: false, clock: () => now);
    });

    test('only providers with 3+ requests are auctioned', () {
      expect(repo.auctionFor('p1'), isNotNull);
      expect(repo.auctionFor('p2'), isNull);
    });

    test('bid must beat the top bid by at least ₹250', () async {
      final a = repo.auctionFor('p1')!;
      expect(await repo.placeBid(a.id, 7700), contains('₹7,850'));
      expect(await repo.placeBid(a.id, 7850), isNull);
      expect(a.iAmWinning, isTrue);
      expect(await repo.placeBid(a.id, 9000), 'You are already the top bidder.');
    });

    test('a bid in the last 5 minutes extends the close by 5 minutes', () async {
      final a = repo.auctionFor('p1')!;
      a.closesAt = now.add(const Duration(minutes: 2));
      await repo.placeBid(a.id, 8000);
      expect(a.closesAt, now.add(const Duration(minutes: 7)));
    });

    test('no bids after close', () async {
      final a = repo.auctionFor('p1')!;
      a.closesAt = now;
      expect(await repo.placeBid(a.id, 9000), 'Bidding for this slot has closed.');
    });
  });
}
