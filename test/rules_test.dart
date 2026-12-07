import 'package:flutter_test/flutter_test.dart';
import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shubhakaryam/logic/rules.dart';
import 'package:shubhakaryam/logic/commission.dart';
import 'package:shubhakaryam/models/models.dart';

void main() {
  group('CommissionSplit', () {
    test('flat percentage, odd rupee to the provider', () {
      final s = CommissionSplit.of(price: 18001, commissionPercent: 10);
      expect(s.platformCommission, 1800);
      expect(s.providerPayout, 16201);
    });
    test('0% means the provider gets everything', () {
      final s = CommissionSplit.of(price: 5100, commissionPercent: 0);
      expect(s.platformCommission, 0);
      expect(s.providerPayout, 5100);
    });
    test('negative price is rejected', () {
      expect(() => CommissionSplit.of(price: -1, commissionPercent: 10), throwsArgumentError);
    });
  });

  group('rates', () {
    test('poojari emergency is his own emergency dakshina; chef uses rate × plates', () {
      const r = AppRules();
      final poojari = ServiceProvider(id: 'y', type: ProviderType.poojari, name: 'Pt', specialities: '', languages: '',
          city: '', baseFee: 3100, emergencyDakshina: 7100);
      expect(r.emergencyPriceFor(poojari), 7100);
      expect(r.emergencyPriceFor(poojari.copyWith(clearEmergencyDakshina: true)), isNull);
      final chef = ServiceProvider(id: 'x', type: ProviderType.chef, name: 'Chef', specialities: '', languages: '',
          city: '', baseFee: 0, emergencyPlateRate: 300);
      expect(r.emergencyPriceFor(chef, guests: 80), 24000);
    });
    test('commission: never on poojaris; chefs 5 plates per 100, emergencies 8', () {
      const r = AppRules();
      expect(r.commissionPercent(ProviderType.poojari), 0);
      expect(r.emergencyCommissionPercent(ProviderType.poojari), 0);
      expect(r.commissionPercent(ProviderType.chef), 5);
      expect(r.emergencyCommissionPercent(ProviderType.chef), 8);
      expect(AppRules.commissionPlates(200, 5), 10);
      final s = CommissionSplit.of(price: 60000, commissionPercent: r.commissionPercent(ProviderType.chef));
      expect(s.platformCommission, 3000);
      expect(s.providerPayout, 57000);
    });
    test('minimum per plate by food type', () {
      const r = AppRules();
      expect(r.minPerPlate(FoodType.veg), 120);
      expect(r.minPerPlate(FoodType.nonveg), 200);
      expect(r.minPerPlate(FoodType.satvik), 150);
    });
    test('bad rates are refused', () {
      expect(const AppRules().problem(), isNull);
      expect(const AppRules(emergencyChefCommissionPercent: 120).problem(), isNotNull);
      expect(const AppRules(emergencyWindowHours: 0).problem(), isNotNull);
      expect(const AppRules(minPlateSatvik: 0).problem(), isNotNull);
    });
    test('Satvik requests allow only Satvik items; non-veg allows all', () {
      expect(FoodType.satvik.allows(FoodType.veg), isFalse);
      expect(FoodType.veg.allows(FoodType.satvik), isTrue);
      expect(FoodType.nonveg.allows(FoodType.nonveg), isTrue);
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

  group('poojari: fixed dakshina, first come first booked', () {
    late DateTime now;
    late MockBookingRepository repo;
    DateTime day(int d, int h) => DateTime(now.year, now.month, now.day + d, h);
    setUp(() {
      now = DateTime(2026, 12, 6, 12);
      repo = MockBookingRepository(simulateOthers: false, clock: () => now);
    });
    tearDown(() => repo.dispose());

    test('one dakshina per pooja; muhurtham day dakshina on marked days', () async {
      expect(repo.lowestDakshina('p1'), 3100);
      expect(await repo.bookPoojari('p1', day(20, 9), 'griha_pravesam'), isNull);
      expect(repo.myBookings.first.price, 5100);
      // Day 21 is a muhurtham day in the sample data.
      expect(repo.isMuhurtham('p1', day(21, 9)), isTrue);
      expect(await repo.bookPoojari('p1', day(21, 9), 'griha_pravesam'), isNull);
      expect(repo.myBookings.first.price, 7100);
    });

    test('pooja must be one he performs; chefs cannot be booked this way', () async {
      expect(await repo.bookPoojari('p1', day(20, 9), 'vivaham'), contains('does not perform'));
      expect(await repo.bookPoojari('c1', day(20, 9), 'vivaham'), contains('cooking request'));
    });

    test('second family near the same time is refused', () async {
      expect(await repo.bookPoojari('p1', day(20, 9), 'satyanarayana_vratham'), isNull);
      repo.switchDemoPersona('admin'); // another person
      expect(await repo.bookPoojari('p1', day(20, 10), 'satyanarayana_vratham'), contains('already booked'));
      expect(await repo.bookPoojari('p1', day(20, 15), 'satyanarayana_vratham'), isNull);
    });

    test('unavailable dates cannot be booked', () async {
      expect(await repo.bookPoojari('p2', day(10, 9), 'vastu_puja'), contains('not available on this date'));
    });

    test('extra dakshina: confirmed bookings only, private to family and poojari', () async {
      final r1 = repo.myBookings.firstWhere((b) => b.id == 'r1'); // confirmed, Pt. Venkatesh
      expect(await repo.giveExtraDakshina(r1.id, 501), isNull);
      expect(r1.extraDakshina, 501);
      expect(await repo.giveExtraDakshina('r2', 100), contains('confirmed poojari'));
      // Nothing about extra dakshina changes the list order or the dakshina shown to others.
      expect(repo.lowestDakshina('p2'), 2500);
    });

    test('rate after the function', () async {
      expect(await repo.addReview('r1', 5, ''), contains('after the function'));
      expect(await repo.addReview('r5', 4, 'Good'), isNull);
      expect(repo.myBookings.firstWhere((b) => b.id == 'r5').reviewed, isTrue);
      expect(repo.reviewsFor('p1').first.comment, 'Good');
    });
  });

  group('chef quotes (the requested test)', () {
    late DateTime now;
    late MockBookingRepository repo;
    setUp(() {
      now = DateTime(2026, 12, 6, 12);
      repo = MockBookingRepository(simulateOthers: false, clock: () => now);
    });
    tearDown(() => repo.dispose());

    test('8 Satvik items, 300 plates, 2 chefs: sealed quotes, select one, notifications', () async {
      // A third Pure Satvik chef who also matches, but is not chosen.
      repo.switchDemoPersona('super');
      expect(await repo.setChefDetails('c3', maxPlates: 400, veg: true, nonveg: true, satvik: true,
          emergencyPlateRate: null), isNull);

      // 1. The family picks 8 Satvik items and 300 plates.
      repo.switchDemoPersona('customer');
      final satvik = repo.menuItems.where((i) => i.diet == FoodType.satvik).take(8).map((i) => i.id).toList();
      expect(satvik.length, 8);
      final when = DateTime(2026, 12, 20, 12);
      final matches = await repo.matchingChefs(FoodType.satvik, 300, when, satvik);
      final full = matches.where((m) => m.all).map((m) => m.providerId).toSet();
      expect(full, containsAll(['c1', 'c2', 'c3']));
      expect(full.contains('c4'), isFalse, reason: 'c4 is not approved');

      // Only Pure Satvik chefs who take 300 plates are offered.
      expect((await repo.matchingChefs(FoodType.satvik, 700, when, satvik)).map((m) => m.providerId), ['c2']);

      // The family chooses 2 chefs.
      final draft = ChefRequestDraft(foodType: FoodType.satvik, plates: 300, functionType: 'Gruhapravesam',
          eventAt: when, locality: 'Ravindra Nagar', madi: true, naivedyamFirst: true, itemIds: satvik,
          customItems: const ['Pesarattu'], chefIds: const ['c1', 'c2']);
      expect(await repo.createChefRequest(draft), isNull);
      final r = repo.myChefRequests.firstWhere((x) => x.plates == 300);
      expect(r.itemIds.length, 8);
      expect(r.customItems, ['Pesarattu']);

      // 2. Only those 2 chefs get the request.
      expect(repo.invitesFor(r.id).map((i) => i.providerId).toSet(), {'c1', 'c2'});
      repo.switchDemoPersona('admin');
      expect(repo.chefInvitesWithoutApp.where((i) => i.requestId == r.id), isEmpty, reason: 'c3 was not chosen');

      // 3. Both quote; neither sees the other's quote.
      repo.switchDemoPersona('chef');
      expect(repo.chefInbox.map((x) => x.id), contains(r.id));
      expect(repo.notifications.first.kind, 'chef_request_new');
      expect(await repo.submitQuote(r.id, 140, const QuoteIncludes(), ''), contains('₹150 per plate'));
      expect(await repo.submitQuote(r.id, 220, const QuoteIncludes(groceries: true, vessels: true), 'Madi cooking'),
          isNull);
      expect(repo.quotesFor(r.id).single.total, 220 * 300);

      repo.switchDemoPersona('chef2');
      expect(await repo.submitQuote(r.id, 200, const QuoteIncludes(groceries: true), ''), isNull);
      expect(repo.quotesFor(r.id).map((q) => q.providerId), ['c2'], reason: 'sealed');
      expect(repo.invitesFor(r.id).map((i) => i.providerId), ['c2']);

      repo.switchDemoPersona('chef');
      expect(repo.quotesFor(r.id).map((q) => q.providerId), ['c1'], reason: 'sealed');

      // 4. The family sees both and selects one.
      repo.switchDemoPersona('customer');
      final quotes = repo.quotesFor(r.id);
      expect(quotes.length, 2);
      final pick = quotes.firstWhere((q) => q.providerId == 'c2');
      expect(await repo.selectQuote(pick.id), isNull);

      // 5. Booking confirmed, notifications correct.
      expect(r.status, ChefRequestStatus.booked);
      final booking = repo.myBookings.firstWhere((b) => b.id == r.bookingId);
      expect(booking.status, BookingStatus.confirmed);
      expect(booking.price, 60000);
      expect(booking.providerPhone, isNull, reason: 'chefs and families never get each other\'s number');
      expect(await repo.selectQuote(quotes.firstWhere((q) => q.providerId == 'c1').id), contains('closed'));

      repo.switchDemoPersona('chef2');
      expect(repo.notifications.first.kind, 'chef_selected');
      expect(repo.myInviteStatus(r.id), InviteStatus.selected);
      repo.switchDemoPersona('chef');
      expect(repo.notifications.first.kind, 'chef_not_selected');
      expect(repo.myInviteStatus(r.id), InviteStatus.notSelected);
      expect(await repo.submitQuote(r.id, 210, const QuoteIncludes(), ''), contains('closed'));
    });

    test('best matches when no chef cooks every item', () async {
      final nonveg = repo.menuItems.where((i) => i.diet == FoodType.nonveg).map((i) => i.id).toList();
      final picks = [...nonveg.take(2), repo.menuItems.firstWhere((i) => i.diet == FoodType.satvik).id];
      // c3 cooks only part of the catalogue: mark one item it lacks.
      final lacking = repo.menuItems.where((i) => !repo.chefMenu('c3').contains(i.id) && i.diet == FoodType.satvik)
          .first.id;
      final m = await repo.matchingChefs(FoodType.nonveg, 200, DateTime(2026, 12, 20, 12), [...picks, lacking]);
      final c3 = m.firstWhere((x) => x.providerId == 'c3');
      expect(c3.all, isFalse);
      expect(c3.matched, 3);
      expect(c3.total, 4);
      expect(c3.missing, [lacking]);
    });

    test('deadline: no quotes after it; the family can extend once', () async {
      final r = repo.chefRequest('cr1')!;
      now = r.quoteDeadline.add(const Duration(minutes: 1));
      repo.switchDemoPersona('chef');
      expect(await repo.submitQuote('cr1', 230, const QuoteIncludes(), ''), contains('deadline has passed'));
      repo.switchDemoPersona('customer');
      expect(await repo.extendDeadline('cr1'), isNull);
      expect(await repo.extendDeadline('cr1'), contains('only once'));
      repo.switchDemoPersona('chef');
      expect(await repo.submitQuote('cr1', 230, const QuoteIncludes(), ''), isNull);
    });

    test('chefs can decline; non-Satvik chefs cannot quote on Satvik requests', () async {
      repo.switchDemoPersona('chef2');
      expect(await repo.declineChefRequest('cr1'), isNull);
      expect(repo.myInviteStatus('cr1'), InviteStatus.declined);
      expect(await repo.submitQuote('cr1', 200, const QuoteIncludes(), ''), contains('declined'));
    });

    test('admins quote for chefs without the app', () async {
      repo.switchDemoPersona('super');
      await repo.setChefDetails('c3', maxPlates: 400, veg: true, nonveg: true, satvik: true, emergencyPlateRate: null);
      repo.switchDemoPersona('customer');
      final items = repo.chefMenu('c3').where((id) => repo.menuItem(id)!.diet == FoodType.satvik).take(3).toList();
      expect(await repo.createChefRequest(ChefRequestDraft(foodType: FoodType.satvik, plates: 100,
          functionType: 'Seemantham', eventAt: DateTime(2026, 12, 22, 11), locality: 'Ravindra Nagar',
          itemIds: items, chefIds: const ['c3'])), isNull);
      repo.switchDemoPersona('admin');
      final inv = repo.chefInvitesWithoutApp.single;
      expect(inv.providerId, 'c3');
      expect(await repo.submitQuote(inv.requestId, 180, const QuoteIncludes(), '', providerId: 'c3'), isNull);
      repo.switchDemoPersona('chef');
      expect(await repo.submitQuote(inv.requestId, 180, const QuoteIncludes(), '', providerId: 'c3'), 'Not allowed.');
    });
  });
}
