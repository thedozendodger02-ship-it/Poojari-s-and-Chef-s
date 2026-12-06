import 'package:material_ui/material_ui.dart';

import '../main.dart';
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
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final pages = <Widget>[
      const ExploreScreen(),
      const MyBidsScreen(),
      const RegisterScreen(),
      if (repo.isAdmin) const EarningsScreen(),
    ];
    final index = _index.clamp(0, pages.length - 1);
    return Scaffold(
      body: SafeArea(
        child: repo.loading
            ? const Center(child: CircularProgressIndicator())
            : Column(children: [
                if (repo.loadError != null)
                  MaterialBanner(
                    content: Text(repo.loadError!),
                    actions: [TextButton(onPressed: repo.refresh, child: const Text('Retry'))],
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: repo.refresh,
                    child: IndexedStack(index: index, children: pages),
                  ),
                ),
              ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Explore'),
          const NavigationDestination(icon: Icon(Icons.gavel_outlined), selectedIcon: Icon(Icons.gavel), label: 'My bids'),
          const NavigationDestination(icon: Icon(Icons.person_add_alt_outlined), selectedIcon: Icon(Icons.person_add_alt_1), label: 'Register'),
          if (repo.isAdmin)
            const NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Earnings'),
        ],
      ),
    );
  }
}
