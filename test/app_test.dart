import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shubhakaryam/main.dart';
import 'package:shubhakaryam/models/models.dart';

void main() {
  Future<MockBookingRepository> start(WidgetTester tester, {UserRole role = UserRole.customer}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final repo = MockBookingRepository(simulateRivals: false)..switchDemoRole(role);
    addTearDown(repo.dispose);
    await tester.pumpWidget(ShubhakaryamApp(repository: repo));
    return repo;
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
    await tester.tap(find.text('Set price').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '5500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.allProviders.firstWhere((p) => p.name == 'Pt. Srinivasa Charyulu').baseFee, 5500);

    repo.switchDemoRole(UserRole.admin);
    await tester.pumpAndSettle();
    expect(find.text('Set price'), findsNothing);
    expect(find.text('Approve'), findsWidgets);
  });

  testWidgets('super admin changes the emergency surcharge', (tester) async {
    final repo = await start(tester, role: UserRole.superAdmin);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rates & rules'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Emergency surcharge'), '40');
    await tester.scrollUntilVisible(find.text('Save rates'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Save rates'));
    await tester.pumpAndSettle();
    expect(repo.rules.emergencySurchargePercent, 40);
  });
}
