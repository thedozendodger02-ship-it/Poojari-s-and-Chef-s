import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shubhakaryam/language.dart';
import 'package:shubhakaryam/logic/location.dart';
import 'package:shubhakaryam/main.dart';
import 'package:shubhakaryam/models/models.dart';

void main() {
  Future<MockBookingRepository> start(WidgetTester tester,
      {UserRole role = UserRole.customer, String? locale = 'en'}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final repo = MockBookingRepository(simulateRivals: false)..switchDemoRole(role);
    addTearDown(repo.dispose);
    await tester.pumpWidget(ShubhakaryamApp(repository: repo, locale: locale));
    await tester.pumpAndSettle();
    return repo;
  }

  /// Scrolls the page's list until [f] is built and on screen.
  Future<void> see(WidgetTester tester, Finder f, {double step = 200}) async {
    await tester.scrollUntilVisible(f, step,
        scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
    await tester.pumpAndSettle();
  }

  testWidgets('browse, open an auction and place a bid', (tester) async {
    await start(tester);
    await tester.tap(find.text('Pt. Raghavendra Sharma'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('₹7,600'), findsWidgets);
    await tester.tap(find.text('+₹500'));
    await tester.pump();
    expect(find.text('You are the top bidder'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('customers see no Work or Admin tab', (tester) async {
    await start(tester);
    expect(find.text('Emergency'), findsOneWidget);
    expect(find.text('Work'), findsNothing);
    expect(find.text('Admin'), findsNothing);
  });

  testWidgets('family posts an emergency request', (tester) async {
    final repo = await start(tester);
    await tester.tap(find.text('Emergency'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ready now'), findsWidgets);
    await tester.tap(find.text('Urgent poojari'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Shanti puja');
    await tester.tap(find.text('Send emergency request'));
    await tester.pumpAndSettle();
    expect(repo.myEmergencies.first.occasion, 'Shanti puja');
    expect(find.text('Looking for a provider'), findsOneWidget);
  });

  testWidgets('provider accepts an emergency job from Work', (tester) async {
    final repo = await start(tester, role: UserRole.provider);
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.text('Shanti puja after a death in the family'), findsOneWidget);
    await tester.tap(find.text('Accept this job'));
    await tester.pumpAndSettle();
    expect(repo.myEmergencyJobs, hasLength(1));
    expect(find.text('Emergency jobs you accepted'), findsOneWidget);
  });

  testWidgets('super admin sets a price; admin cannot', (tester) async {
    final repo = await start(tester, role: UserRole.superAdmin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Pt. Srinivasa Charyulu'), findsOneWidget);
    await see(tester, find.text('Set price').first);
    await tester.tap(find.text('Set price').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '5500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.allProviders.firstWhere((p) => p.name == 'Pt. Srinivasa Charyulu').baseFee, 5500);

    repo.switchDemoRole(UserRole.admin);
    await tester.pumpAndSettle();
    expect(find.text('Set price'), findsNothing);
    await see(tester, find.text('Approve').first);
    expect(find.text('Approve'), findsWidgets);
  });

  testWidgets('super admin changes the emergency surcharge', (tester) async {
    final repo = await start(tester, role: UserRole.superAdmin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rates & rules'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Emergency surcharge'), '40');
    await see(tester, find.text('Save rates'));
    await tester.tap(find.text('Save rates'));
    await tester.pumpAndSettle();
    expect(repo.rules.emergencySurchargePercent, 40);
  });

  group('language', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      appLocale.value = null;
    });
    tearDown(() => appLocale.value = null);

    testWidgets('first launch asks for the language once, then remembers it', (tester) async {
      await start(tester, locale: null);
      expect(find.text('తెలుగు'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getString('language'), 'en');

      // Next launch: straight into the app, no picker.
      appLocale.value = null;
      await loadLanguage();
      expect(appLocale.value, 'en');
    });

    testWidgets('Telugu shows Telugu tabs and dates, and no way to switch', (tester) async {
      await start(tester, locale: 'te');
      expect(find.text('హోమ్'), findsOneWidget);
      expect(find.text('అత్యవసరం'), findsOneWidget);
      expect(find.text('Explore'), findsNothing);
      await tester.tap(find.text('ఖాతా'));
      await tester.pumpAndSettle();
      await see(tester, find.text('తెలుగు'));
      expect(find.text('తెలుగు'), findsOneWidget);
      expect(find.text('English'), findsNothing);
    });
  });

  testWidgets('provider photos are shown on the list and the detail page', (tester) async {
    await start(tester);
    Finder photoOf(String name) =>
        find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Photo of $name');
    expect(photoOf('Pt. Raghavendra Sharma'), findsWidgets);
    expect(find.byType(Image), findsWidgets);
    await tester.tap(find.text('Pt. Raghavendra Sharma'));
    await tester.pumpAndSettle();
    expect(photoOf('Pt. Raghavendra Sharma'), findsWidgets);
  });

  testWidgets('registering needs a photo and an ID proof', (tester) async {
    final repo = await start(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await see(tester, find.text('Register as a poojari or chef'));
    await tester.tap(find.text('Register as a poojari or chef'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), 'Pt. Test Sharma');
    final submit = find.text('Submit for verification');
    await tester.scrollUntilVisible(submit, 200,
        scrollable: find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Add your photo.'), findsOneWidget);

    await repo.uploadPhoto(File('assets/demo/p1.png').readAsBytesSync(), 'me.png');
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Upload your ID proof.'), findsOneWidget);

    await repo.uploadIdProof(File('assets/demo/p1.png').readAsBytesSync(), 'aadhaar.png');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Take the location.'), findsOneWidget);

    // GPS is faked in tests; a fake-GPS app is refused.
    captureLocation = () async => const GeoPoint(14.47, 78.82, accuracyM: 30, mocked: true);
    addTearDown(() => captureLocation = () async => throw const LocationException(LocationProblem.failed));
    await tester.tap(find.text('Take location here'));
    await tester.pumpAndSettle();
    expect(find.textContaining('fake location app'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6)); // let the message close
    await tester.pumpAndSettle();
    captureLocation = () async => const GeoPoint(14.4702, 78.8231, accuracyM: 12);
    await tester.tap(find.text('Take location here'));
    await tester.pumpAndSettle();
    expect(find.text('Location taken · ±12 m'), findsOneWidget);

    await see(tester, submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.textContaining('is submitted for verification'), findsOneWidget);
    expect(repo.privateInfo[repo.myListing!.id]!.location!.accuracyM, 12);
    expect(repo.myListing!.photoBytes, isNotNull);
    expect(repo.myListing!.verified, isFalse);
  });

  testWidgets('family sees the people they registered and their rewards', (tester) async {
    await start(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Earn ₹100: register a poojari or chef'), findsOneWidget);
    expect(find.text('People you registered'), findsOneWidget);
    expect(find.text('Earned ₹100 · to be paid'), findsOneWidget);
    expect(find.text('Waiting for approval'), findsOneWidget);
    expect(find.text('Add your UPI ID so we can send your rewards.'), findsOneWidget);
  });

  testWidgets('referral form needs photo, ID, location and consent', (tester) async {
    await start(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Earn ₹100: register a poojari or chef'));
    await tester.pumpAndSettle();
    expect(find.textContaining('You get ₹100 after their first booking'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Their full name'), 'Pt. Sastry');
    await tester.enterText(find.widgetWithText(TextFormField, 'Their mobile number'), '12345');
    final submit = find.text('Submit');
    await tester.scrollUntilVisible(submit, 200,
        scrollable: find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Add your photo.'), findsOneWidget);
    await see(tester, find.text('Enter a valid 10-digit mobile number.'), step: -200);
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);
    expect(find.textContaining('They agreed to be listed'), findsOneWidget);
  });

  testWidgets('admin calls a referred provider before approving', (tester) async {
    final repo = await start(tester, role: UserRole.admin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Answer for providers without the app'), findsOneWidget);
    expect(find.text('Not called yet'), findsOneWidget);
    final approve = find.text('Approve');
    await see(tester, approve.first);
    await tester.tap(approve.first);
    await tester.pumpAndSettle();
    expect(find.text('Call Pt. Srinivasa Charyulu first'), findsOneWidget);
    await tester.tap(find.text('I called, they agreed'));
    await tester.pumpAndSettle();
    expect(repo.allProviders.firstWhere((p) => p.id == 'p4').verified, isTrue);
    // c4 was registered from a phone running a fake-GPS app
    await see(tester, find.text('Phone reported a fake GPS app'));
  });

  testWidgets('super admin marks a reward paid', (tester) async {
    final repo = await start(tester, role: UserRole.superAdmin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Referrals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Referrals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'UPI 4512');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.allRewards.firstWhere((r) => r.id == 'rw1').status, ReferralStatus.paid);
  });
}
