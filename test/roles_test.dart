import 'package:flutter_test/flutter_test.dart';
import 'dart:typed_data';

import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shubhakaryam/logic/location.dart';
import 'package:shubhakaryam/models/models.dart';

void main() {
  late MockBookingRepository repo;
  setUp(() => repo = MockBookingRepository(simulateOthers: false));
  tearDown(() => repo.dispose());

  test('only the super admin sets prices, rates and roles', () async {
    repo.switchDemoRole(UserRole.admin);
    expect(await repo.setVerified('c4', true), isNull);
    expect(await repo.setBaseFee('c4', 250), contains('super admin'));
    expect(await repo.updateRules(repo.rules.copyWith(minPlateVeg: 500)), contains('super admin'));
    expect(await repo.setRole('u2', UserRole.admin), contains('super admin'));

    repo.switchDemoRole(UserRole.superAdmin);
    expect(await repo.setBaseFee('c4', 250), isNull);
    expect(repo.allProviders.firstWhere((p) => p.id == 'c4').baseFee, 250);
    // Not even the super admin touches a poojari's dakshina.
    expect(await repo.setBaseFee('p4', 5000), contains('sets his own dakshina'));
    expect(await repo.setDakshina('p1', 'griha_pravesam', 1, null), isNotNull);
    expect(repo.dakshinaFor('p1').firstWhere((d) => d.poojaType == 'griha_pravesam').dakshina, 5100);
    expect(await repo.setMuhurthamDay('p1', DateTime.now().add(const Duration(days: 40)), true), isNotNull);
    expect(await repo.updateRules(repo.rules.copyWith(emergencyChefCommissionPercent: 10)), isNull);
    expect(repo.rules.emergencyChefCommissionPercent, 10);
    expect(await repo.updateRules(repo.rules.copyWith(minPlateVeg: 0)), isNotNull);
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

    // Poojari p1's own emergency dakshina (7100) is above the 6000 budget.
    repo.switchDemoRole(UserRole.provider);
    expect(repo.openEmergencies.map((e) => e.id), contains(mine.id));
    expect(await repo.acceptEmergency(mine.id), contains('budget'));
    // Ramesh's request has no budget: accepted.
    expect(await repo.acceptEmergency('e1'), isNull);
    final job = repo.myEmergencyJobs.single;
    expect(job.price, 7100);
    expect(job.providerPayout, 7100, reason: 'no commission on dakshina');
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

  group('referrals', () {
    ReferralDraft draft({String phone = '9700099999', GeoPoint location = const GeoPoint(14.48, 78.81)}) => ReferralDraft(
          type: ProviderType.poojari, name: 'Pt. Sastry', phone: phone, specialities: 'Vratams', languages: 'Telugu',
          expectedFee: 3000, availableDays: const {'Sat'}, photo: Uint8List(4), photoName: 'p.jpg',
          idProof: Uint8List(4), idProofName: 'id.png', location: location,
          dakshina: const {'satyanarayana_vratham': 3000});

    test('anyone can register a provider; bad entries are refused', () async {
      expect(await repo.referProvider(draft(phone: '12345')), contains('valid 10-digit'));
      expect(await repo.referProvider(draft(phone: '98480 12345')), contains('your own number'));
      expect(await repo.referProvider(draft(phone: '97000 12345')), contains('already registered'));
      expect(await repo.referProvider(draft(location: const GeoPoint(51.5, -0.1))), contains('in India'));
      expect(await repo.referProvider(draft()), isNull);

      final p = repo.myReferredProviders.firstWhere((x) => x.name == 'Pt. Sastry');
      expect(p.verified, isFalse);
      expect(p.hasApp, isFalse);
      expect(repo.myRewards.firstWhere((r) => r.providerId == p.id).amount, 100);
      expect(repo.privateInfo[p.id]!.phone, '+91 9700099999');
      expect(repo.providers.contains(p), isFalse, reason: 'hidden from families until approved');
    });

    test('no reward when the super admin set it to 0', () async {
      repo.switchDemoRole(UserRole.superAdmin);
      await repo.updateRules(repo.rules.copyWith(referralRewardPoojari: 0));
      repo.switchDemoRole(UserRole.customer);
      expect(await repo.referProvider(draft()), isNull);
      expect(repo.myRewards.where((r) => r.providerId == repo.myReferredProviders.last.id), isEmpty);
    });

    test('admins must call a referred provider before approving', () async {
      repo.switchDemoRole(UserRole.admin);
      expect(await repo.setVerified('p4', true), contains('Call the provider'));
      expect(await repo.confirmProviderCall('p4'), isNull);
      expect(await repo.setVerified('p4', true), isNull);
    });

    test('approval needs a location', () async {
      await repo.registerProvider(ServiceProvider(id: '', type: ProviderType.chef, name: 'Chef New', specialities: '',
          languages: '', city: 'Kadapa', baseFee: 9000, expectedFee: 9000));
      await repo.uploadPhoto(Uint8List(4), 'p.jpg');
      await repo.uploadIdProof(Uint8List(4), 'id.png');
      final id = repo.myListing!.id;
      repo.switchDemoRole(UserRole.admin);
      expect(await repo.setVerified(id, true), contains('location'));
    });

    test('admins answer requests for providers without the app', () async {
      repo.switchDemoRole(UserRole.admin);
      final r = repo.requestsForProvidersWithoutApp.single;
      expect(r.providerId, 'c3');
      expect(await repo.respondToRequest(r.id, true), isNull);
      expect(repo.requestsForProvidersWithoutApp, isEmpty);
    });

    test('a referral reward is earned only once the function is done', () async {
      repo.switchDemoRole(UserRole.admin);
      expect(repo.allRewards.firstWhere((r) => r.id == 'rw1').status, ReferralStatus.pending,
          reason: 'c3 has a confirmed booking, but it is not marked done');
      expect(repo.bookingsToConfirmDone.map((b) => b.id), contains('r6'));
      expect(await repo.markFunctionDone('r6'), isNull);
      expect(repo.allRewards.firstWhere((r) => r.id == 'rw1').status, ReferralStatus.earned);
      expect(repo.bookingsToConfirmDone.map((b) => b.id), isNot(contains('r6')));
    });

    test('a referred poojari needs his dakshina', () async {
      final d = ReferralDraft(
          type: ProviderType.poojari, name: 'Pt. Sastry', phone: '9700099999', specialities: '', languages: 'Telugu',
          expectedFee: 3000, availableDays: const {'Sat'}, photo: Uint8List(4), photoName: 'p.jpg',
          idProof: Uint8List(4), idProofName: 'id.png', location: const GeoPoint(14.48, 78.81));
      expect(await repo.referProvider(d), contains('dakshina'));
    });

    test('only the super admin marks an earned reward paid', () async {
      repo.switchDemoRole(UserRole.admin);
      expect(await repo.markFunctionDone('r6'), isNull);
      expect(await repo.markReferralPaid('rw1', 'UPI 1'), contains('super admin'));
      repo.switchDemoRole(UserRole.superAdmin);
      expect(await repo.markReferralPaid('rw2', ''), contains('Only earned'));
      expect(await repo.markReferralPaid('rw1', 'UPI 4512'), isNull);
      expect(repo.allRewards.firstWhere((r) => r.id == 'rw1').status, ReferralStatus.paid);
    });

    test('UPI ID is checked', () async {
      expect(await repo.setUpiId('not a upi'), isNotNull);
      expect(await repo.setUpiId('lakshmi@okaxis'), isNull);
      expect(repo.me.upiId, 'lakshmi@okaxis');
    });
  });

  test('distance and Kadapa checks', () {
    const proddatur = GeoPoint(14.7502, 78.5481);
    expect(kadapaCentre.distanceKm(proddatur), closeTo(43, 3));
    expect(const GeoPoint(51.5, -0.1).inIndia, isFalse);
  });
}
