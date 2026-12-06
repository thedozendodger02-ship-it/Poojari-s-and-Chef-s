import 'package:material_ui/material_ui.dart';

import '../main.dart';
import 'account_screen.dart';
import 'admin_screen.dart';
import 'bookings_screen.dart';
import 'emergency_screen.dart';
import 'explore_screen.dart';
import 'work_screen.dart';

/// Tabs depend on who is signed in: everyone books; providers get Work;
/// admins and the super admin get Admin.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  String _tab = 'explore';

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final emergencyBadge = repo.openEmergencies.length;
    final workBadge = repo.incomingRequests.where((b) => b.status.name == 'pending').length + emergencyBadge;
    final tabs = <(String, Widget, NavigationDestination)>[
      ('explore', const ExploreScreen(),
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Explore')),
      ('emergency', const EmergencyScreen(),
          const NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt), label: 'Emergency')),
      ('bookings', const BookingsScreen(),
          const NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: 'Bookings')),
      if (repo.myListing != null)
        ('work', const WorkScreen(),
            NavigationDestination(
                icon: Badge(isLabelVisible: workBadge > 0, label: Text('$workBadge'), child: const Icon(Icons.work_outline)),
                selectedIcon: const Icon(Icons.work), label: 'Work')),
      if (repo.isAdmin)
        ('admin', const AdminScreen(),
            const NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined),
                selectedIcon: Icon(Icons.admin_panel_settings), label: 'Admin')),
      ('account', const AccountScreen(),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account')),
    ];
    var index = tabs.indexWhere((t) => t.$1 == _tab);
    if (index < 0) index = 0;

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
                    child: IndexedStack(index: index, children: [for (final t in tabs) t.$2]),
                  ),
                ),
              ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) => setState(() => _tab = tabs[i].$1),
        destinations: [for (final t in tabs) t.$3],
      ),
    );
  }
}
