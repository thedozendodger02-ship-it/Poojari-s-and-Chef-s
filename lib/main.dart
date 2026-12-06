import 'package:material_ui/material_ui.dart';

import 'data/booking_repository.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

void main() => runApp(ShubhakaryamApp(repository: MockBookingRepository()));

class ShubhakaryamApp extends StatelessWidget {
  const ShubhakaryamApp({super.key, required this.repository});
  final BookingRepository repository;

  @override
  Widget build(BuildContext context) => RepoScope(
        notifier: repository,
        child: MaterialApp(
          title: 'Shubhakaryam',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          home: const HomeShell(),
        ),
      );
}

/// Makes the repository available to every screen and rebuilds them when
/// bids or providers change.
class RepoScope extends InheritedNotifier<BookingRepository> {
  const RepoScope({super.key, required super.notifier, required super.child});

  static BookingRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RepoScope>()!.notifier!;
}
