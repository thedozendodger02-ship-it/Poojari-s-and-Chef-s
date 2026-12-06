import 'package:flutter_test/flutter_test.dart';
import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shubhakaryam/models/models.dart';

void main() {
  late MockBookingRepository repo;
  setUp(() => repo = MockBookingRepository(simulateRivals: false));
  tearDown(() => repo.dispose());

  test('only the super admin sets prices, rates and roles', () async {
    repo.switchDemoRole(UserRole.admin);
    expect(await repo.setVerified('p4', true), isNull);
    expect(await repo.setBaseFee('p4', 5000), contains('super admin'));
    expect(await repo.updateRules(repo.rules.copyWith(minRaise: 500)), contains('super admin'));
    expect(await repo.setRole('u2', UserRole.admin), contains('super admin'));

    repo.switchDemoRole(UserRole.superAdmin);
    expect(await repo.setBaseFee('p4', 5000), isNull);
    expect(repo.allProviders.firstWhere((p) => p.id == 'p4').baseFee, 5000);
    expect(await repo.updateRules(repo.rules.copyWith(emergencySurchargePercent: 40)), isNull);
    expect(repo.rules.emergencySurchargePercent, 40);
    expect(await repo.updateRules(repo.rules.copyWith(demandThreshold: 1)), isNotNull);
    expect(await repo.setRole('u2', UserRole.admin), isNull);
    expect(await repo.setRole(repo.me.id, UserRole.customer), contains('own role'));
  });

  test('customers cannot use admin powers', () async {
    expect(await repo.setVerified('p4', true), 'Admins only.');
    expect(repo.earnings, isEmpty);
  });

  test('emergency: window, budget, first provider to accept', () async {
    final soon = DateTime.now().add(const Duration(hours: 3));
    expect(await repo.createEmergency(EmergencyDraft(type: ProviderType.chef, occasion: 'Lunch',
        neededAt: DateTime.now().add(const Duration(days: 4)), locality: 'Nagarajupet')), contains('48 hours'));
    expect(await repo.createEmergency(EmergencyDraft(type: ProviderType.poojari, occasion: 'Shanti puja',
        neededAt: soon, locality: 'Nagarajupet', maxBudget: 6000)), isNull);
    final mine = repo.myEmergencies.first;

    // Provider p1 (base 5100 + 30% = 6630) is above the 6000 budget.
    repo.switchDemoRole(UserRole.provider);
    expect(repo.openEmergencies.map((e) => e.id), contains(mine.id));
    expect(await repo.acceptEmergency(mine.id), contains('budget'));
    // Ramesh's request has no budget: accepted.
    expect(await repo.acceptEmergency('e1'), isNull);
    final job = repo.myEmergencyJobs.single;
    expect(job.price, 6630);
    expect(job.providerPayout, 5100 + 765);
    expect(await repo.acceptEmergency('e1'), contains('already been taken'));

    await repo.setEmergencyAvailable(false);
    expect(repo.openEmergencies, isEmpty);
  });

  test('provider answers requests; family sees confirmation', () async {
    repo.switchDemoRole(UserRole.provider);
    final req = repo.incomingRequests.firstWhere((b) => b.status == BookingStatus.pending);
    expect(await repo.respondToRequest(req.id, true), isNull);
    expect(req.status, BookingStatus.confirmed);
    expect(await repo.respondToRequest(req.id, false), contains('already answered'));

    repo.switchDemoRole(UserRole.customer);
    final b = repo.myBookings.firstWhere((b) => b.status == BookingStatus.pending);
    expect(await repo.cancelBooking(b.id), isNull);
    expect(await repo.cancelBooking(b.id), contains('cannot be cancelled'));
  });

  test('registration keeps the super admin price', () async {
    repo.switchDemoRole(UserRole.provider);
    final before = repo.myListing!;
    await repo.registerProvider(ServiceProvider(
      id: before.id, type: before.type, name: before.name, specialities: 'New text', languages: 'Telugu',
      city: 'Kadapa', baseFee: 9999, expectedFee: 9999));
    expect(repo.myListing!.baseFee, before.baseFee);
    expect(repo.myListing!.expectedFee, 9999);
    expect(repo.myListing!.verified, isTrue);
  });
}
