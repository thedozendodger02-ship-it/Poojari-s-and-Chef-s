import 'package:material_ui/material_ui.dart';

import 'earnings_screen.dart';
import 'explore_screen.dart';
import 'my_bids_screen.dart';
import 'register_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: IndexedStack(index: _index, children: const [
            ExploreScreen(),
            MyBidsScreen(),
            RegisterScreen(),
            EarningsScreen(),
          ]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Explore'),
            NavigationDestination(icon: Icon(Icons.gavel_outlined), selectedIcon: Icon(Icons.gavel), label: 'My bids'),
            NavigationDestination(icon: Icon(Icons.person_add_alt_outlined), selectedIcon: Icon(Icons.person_add_alt_1), label: 'Register'),
            NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Earnings'),
          ],
        ),
      );
}
