import 'package:flutter_test/flutter_test.dart';
import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shubhakaryam/main.dart';

void main() {
  testWidgets('browse, open an auction and place a bid', (tester) async {
    final repo = MockBookingRepository(simulateRivals: false);
    await tester.pumpWidget(ShubhakaryamApp(repository: repo));
    expect(find.text('Pt. Raghavendra Sharma'), findsOneWidget);
    await tester.tap(find.text('Pt. Raghavendra Sharma'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('₹7,600'), findsWidgets);
    await tester.tap(find.text('+₹500'));
    await tester.pump();
    expect(find.text('You are the top bidder'), findsOneWidget);
    // Leave the detail screen so its countdown timer is disposed.
    await tester.pageBack();
    await tester.pumpAndSettle();
    repo.dispose();
  });
}
