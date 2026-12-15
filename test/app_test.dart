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
    final repo = MockBookingRepository(simulateOthers: false)..switchDemoRole(role);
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

  testWidgets('book a poojari at the fixed dakshina, then offered a cook', (tester) async {
    final repo = await start(tester);
    await tester.tap(find.text('Pt. Raghavendra Sharma'));
    await tester.pumpAndSettle();
    expect(find.text('Senior Poojari'), findsWidgets);
    expect(find.text('Poojas and dakshina'), findsOneWidget);
    // Never price, fee, bid or hire on a poojari's page.
    for (final word in ['price', 'Price', 'fee', 'Fee', 'bid', 'Bid', 'hire', 'Hire']) {
      expect(find.textContaining(word), findsNothing, reason: word);
    }
    await tester.tap(find.text('Satyanarayana Vratham'));
    await tester.pumpAndSettle();
    expect(find.text('Book Poojari'), findsOneWidget);
    await see(tester, find.text('Choose date and time'));
    await tester.tap(find.text('Choose date and time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('₹3,100'), findsWidgets);
    await see(tester, find.text('Book Poojari'));
    await tester.tap(find.text('Book Poojari'));
    await tester.pumpAndSettle();
    expect(repo.myBookings.first.poojaType, 'satyanarayana_vratham');
    expect(repo.myBookings.first.price, 3100);

    // Part 4: "Need a cook for this function?" opens the chef flow, Pure Satvik chosen.
    await see(tester, find.text('Find a cook'));
    expect(find.text('Need a cook for this function?'), findsOneWidget);
    await tester.tap(find.text('Find a cook'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4 · Food type'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing selected yet. Tick the items you want.'), findsWidgets);
  });

  testWidgets('Book a Chef: Satvik menu, 300 plates, two chefs, then sealed quotes arrive', (tester) async {
    final repo = await start(tester);
    await tester.tap(find.text('Book a Chef'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pure Satvik'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    // Only Satvik items are offered.
    expect(find.byIcon(Icons.set_meal), findsNothing);
    for (var i = 0; i < 8; i++) {
      final box = find.byType(CheckboxListTile).at(i);
      await tester.ensureVisible(box);
      await tester.pumpAndSettle();
      await tester.tap(box);
      await tester.pump();
    }
    expect(repo.menuItems.isNotEmpty, isTrue);
    await see(tester, find.text('Selected items (8)'), step: -300);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Number of plates'), '300');
    await tester.enterText(find.widgetWithText(TextField, 'Function'), 'Gruhapravesam');
    expect(find.text('Madi cooking (after bath, in madi clothes)'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Chefs who cook all 8 items'), findsOneWidget);
    expect(find.text('Chef Lakshmi Narayanan'), findsOneWidget);
    expect(find.text('Chef Arjun Rao'), findsOneWidget);
    expect(find.text('Chef Ramana Reddy'), findsNothing, reason: 'not Pure Satvik');
    await tester.tap(find.text('Chef Lakshmi Narayanan'));
    await tester.tap(find.text('Chef Arjun Rao'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Request (2)'));
    await tester.pumpAndSettle();
    final r = repo.myChefRequests.firstWhere((x) => x.plates == 300);
    expect(repo.invitesFor(r.id).map((i) => i.providerId).toSet(), {'c1', 'c2'});
    expect(find.text('Cooking request'), findsOneWidget);
    expect(find.text('No quotes yet. The chefs have been told.'), findsOneWidget);

    // Both chefs quote; the family compares and selects one.
    repo.switchDemoPersona('chef');
    await repo.submitQuote(r.id, 220, const QuoteIncludes(groceries: true), '');
    repo.switchDemoPersona('chef2');
    await repo.submitQuote(r.id, 200, const QuoteIncludes(), '');
    repo.switchDemoPersona('customer');
    await tester.pumpAndSettle();
    expect(find.text('Quotes (2)'), findsOneWidget);
    expect(find.text('₹60,000'), findsOneWidget);
    expect(find.text('₹66,000'), findsOneWidget);
    await see(tester, find.text('₹60,000'));
    await tester.tap(find.text('₹60,000'));
    await tester.pumpAndSettle();
    await see(tester, find.text('Select'));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.text('Book Chef Arjun Rao for ₹60,000?'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(r.status, ChefRequestStatus.booked);
    await see(tester, find.text('Booked: Chef Arjun Rao'), step: -300);
  });

  testWidgets('a chef sees only their own quote and can update it', (tester) async {
    final repo = await start(tester);
    repo.switchDemoPersona('chef');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    await see(tester, find.text('Cooking requests for you'));
    await see(tester, find.textContaining('Satyanarayana Vratham ·'));
    await tester.tap(find.textContaining('Satyanarayana Vratham ·'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pesarattu'), findsOneWidget, reason: "the family's own item");
    await see(tester, find.text('Update quote'));
    expect(find.text('150 plates × ₹220 = ₹33,000'), findsOneWidget);
    expect(find.textContaining('195'), findsNothing, reason: "the other chef's quote is sealed");
    await tester.enterText(find.widgetWithText(TextField, 'Your price per plate'), '100');
    await tester.pump();
    await tester.tap(find.text('Update quote'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The minimum is ₹150 per plate'), findsOneWidget);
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
    await see(tester, find.text('Accept this job'));
    expect(find.text('Shanti puja after a death in the family'), findsOneWidget);
    await tester.tap(find.text('Accept this job'));
    await tester.pumpAndSettle();
    expect(repo.myEmergencyJobs, hasLength(1));
    await see(tester, find.text('Emergency jobs you accepted'));
  });

  testWidgets('super admin sets a chef price, never a poojari dakshina; admin cannot', (tester) async {
    final repo = await start(tester, role: UserRole.superAdmin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Pt. Srinivasa Charyulu'), findsOneWidget);
    // Only chefs (Chef Padmavathi) have the button among the pending listings.
    await see(tester, find.text('Set basic amount'));
    expect(find.text('Set basic amount'), findsOneWidget);
    await tester.tap(find.text('Set basic amount'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '250');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.allProviders.firstWhere((p) => p.name == 'Chef Padmavathi').baseFee, 250);

    repo.switchDemoRole(UserRole.admin);
    await tester.pumpAndSettle();
    expect(find.text('Set basic amount'), findsNothing);
    await see(tester, find.text('Approve').first);
    expect(find.text('Approve'), findsWidgets);
  });

  testWidgets('super admin changes the emergency surcharge', (tester) async {
    final repo = await start(tester, role: UserRole.superAdmin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Rates & rules'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rates & rules'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Minimum per plate · Pure Satvik'), '175');
    await see(tester, find.widgetWithText(TextField, 'Commission on chef emergency bookings'));
    await tester.enterText(find.widgetWithText(TextField, 'Commission on chef emergency bookings'), '10');
    await see(tester, find.text('Save rates'));
    await tester.tap(find.text('Save rates'));
    await tester.pumpAndSettle();
    expect(repo.rules.emergencyChefCommissionPercent, 10);
    expect(repo.rules.minPlateSatvik, 175);
  });

  testWidgets('admin adds a menu item', (tester) async {
    final repo = await start(tester, role: UserRole.admin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Muhurtham days'), findsNothing, reason: 'each poojari marks his own');
    final before = repo.menuItems.length;
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name in English letters'), 'Ariselu');
    await tester.enterText(find.widgetWithText(TextField, 'Name in Telugu'), 'అరిసెలు');
    await tester.tap(find.text('Pure Satvik').last);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.menuItems.length, before + 1);
    expect(repo.menuItems.last.diet, FoodType.satvik);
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
    // His own dakshina for each pooja he does.
    final vratham = find.byKey(const ValueKey('dakshina-satyanarayana_vratham'));
    await tester.scrollUntilVisible(vratham, 200,
        scrollable: find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first);
    await tester.enterText(vratham, '2500');
    final submit = find.text('Submit for verification');
    await tester.scrollUntilVisible(submit, 200,
        scrollable: find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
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

    // The provider terms must be accepted.
    await see(tester, submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Please agree to the terms to list yourself.'), findsOneWidget);
    await tester.tap(find.textContaining('I agree to the terms for poojaris and chefs'));
    await tester.pumpAndSettle();
    await see(tester, submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.textContaining('is submitted for verification'), findsOneWidget);
    expect(repo.privateInfo[repo.myListing!.id]!.location!.accuracyM, 12);
    expect(repo.myListing!.photoBytes, isNotNull);
    expect(repo.myListing!.verified, isFalse);
    expect(repo.dakshinaFor(repo.myListing!.id).single.dakshina, 2500);
    expect(repo.myListing!.baseFee, 2500);
  });

  testWidgets('family sees the people they registered and their rewards', (tester) async {
    await start(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Earn ₹100: register a poojari or chef'), findsOneWidget);
    expect(find.text('People you registered'), findsOneWidget);
    expect(find.text('Waiting for approval'), findsOneWidget);
    expect(find.text('Add your UPI ID so we can send your rewards.'), findsOneWidget);
  });

  testWidgets('referral form needs photo, ID, location and consent', (tester) async {
    await start(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Earn ₹100: register a poojari or chef'));
    await tester.pumpAndSettle();
    expect(find.textContaining('You get ₹100 after their first function is done'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Their full name'), 'Pt. Sastry');
    await tester.enterText(find.widgetWithText(TextFormField, 'Their mobile number'), '12345');
    final submit = find.text('Submit');
    await tester.scrollUntilVisible(submit, 200,
        scrollable: find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Add your photo.'), findsOneWidget);
    await see(tester, find.text('Enter a valid 10-digit mobile number.'), step: -200);
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);
    await see(tester, find.textContaining('They agreed to be listed'));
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
    // The reward is earned only once the function is done.
    expect(find.text('Mark paid'), findsNothing);
    await tester.tap(find.text('Function done'));
    await tester.pumpAndSettle();
    await see(tester, find.text('Mark paid'));
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'UPI 4512');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.allRewards.firstWhere((r) => r.id == 'rw1').status, ReferralStatus.paid);
  });

  testWidgets('family asks all poojaris, sees the replies and books one', (tester) async {
    final repo = await start(tester);
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Ask all poojaris'), findsOneWidget);
    expect(find.text('You have not asked yet.'), findsOneWidget);

    final t = DateTime.now().add(const Duration(days: 9));
    expect(await repo.createPoojariRequest(PoojariRequestDraft(poojaType: 'satyanarayana_vratham',
        eventAt: DateTime(t.year, t.month, t.day, 10), locality: 'Nagarajupet')), isNull);
    final id = repo.myPoojariRequests.first.id;
    repo.switchDemoRole(UserRole.provider);
    expect(await repo.replyPoojariRequest(id, 3300, 'With homam'), isNull);
    repo.switchDemoRole(UserRole.customer);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Satyanarayana Vratham'));
    await tester.pumpAndSettle();
    expect(find.text('Replies (1)'), findsOneWidget);
    expect(find.text('₹3,300'), findsOneWidget);
    expect(find.textContaining('Only you see these replies'), findsOneWidget);
    await tester.tap(find.text('Book Poojari'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(repo.poojariRequest(id)!.status, ChefRequestStatus.booked);
    expect(find.text('Call Shubhakaryam'), findsOneWidget);
  });

  testWidgets('poojari replies with his own dakshina from the Work tab', (tester) async {
    final repo = await start(tester, role: UserRole.provider);
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    await see(tester, find.text('Families asking for a poojari'));
    final card = find.text('Satyanarayana Vratham');
    await see(tester, card.first);
    await tester.tap(card.first);
    await tester.pumpAndSettle();
    // Prefilled with his listed dakshina.
    expect(find.widgetWithText(TextField, '3100'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '3100'), '3300');
    await tester.tap(find.text('Send reply'));
    await tester.pumpAndSettle();
    expect(repo.myReply('pr1')!.dakshina, 3300);
    expect(find.text('Update reply'), findsOneWidget);
  });

  testWidgets('everyone agrees to the terms first; they can read the policies and delete their account', (tester) async {
    final repo = await start(tester);
    repo.forgetTerms();
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsOneWidget);
    final agree = find.text('Agree and continue');
    expect(tester.widget<FilledButton>(find.ancestor(of: agree, matching: find.byType(FilledButton))).onPressed, isNull);

    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('1. What we collect'), findsOneWidget);
    expect(find.textContaining('{{'), findsNothing, reason: 'details filled in from details.json');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('I am 18 or older'));
    await tester.pumpAndSettle();
    await tester.tap(agree);
    await tester.pumpAndSettle();
    expect(repo.needsTerms, isFalse);
    expect(find.text('Explore'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await see(tester, find.text('Delete my account'));
    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    final del = find.widgetWithText(FilledButton, 'Delete');
    expect(tester.widget<FilledButton>(del).onPressed, isNull, reason: 'needs DELETE typed');
    await tester.enterText(find.byType(TextField).last, 'delete');
    await tester.pumpAndSettle();
    await tester.tap(del);
    await tester.pumpAndSettle();
    expect(find.textContaining('Demo mode: nothing is deleted'), findsOneWidget);
  });
}
