import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../main.dart';
import 'account_screen.dart';
import 'admin_screen.dart';
import 'ask_poojaris_screen.dart';
import 'bookings_screen.dart';
import 'emergency_screen.dart';
import 'explore_screen.dart';
import 'legal_screen.dart';
import 'work_screen.dart';

/// Tabs depend on who is signed in: everyone books and can ask all
/// poojaris at once; providers get Work;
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
    final l = context.l;
    if (!repo.loading && repo.needsTerms) return const TermsGate();
    final emergencyBadge = repo.openEmergencies.length;
    final workBadge = repo.incomingRequests.where((b) => b.status.name == 'pending').length + emergencyBadge;
    final tabs = <(String, Widget, NavigationDestination)>[
      ('explore', const ExploreScreen(),
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: l.tabExplore)),
      ('emergency', const EmergencyScreen(),
          NavigationDestination(icon: const Icon(Icons.bolt_outlined), selectedIcon: const Icon(Icons.bolt), label: l.tabEmergency)),
      ('ask', const AskPoojarisScreen(),
          NavigationDestination(icon: const Icon(Icons.campaign_outlined), selectedIcon: const Icon(Icons.campaign), label: l.tabAsk)),
      ('bookings', const BookingsScreen(),
          NavigationDestination(icon: const Icon(Icons.event_note_outlined), selectedIcon: const Icon(Icons.event_note), label: l.tabBookings)),
      if (repo.myListing != null)
        ('work', const WorkScreen(),
            NavigationDestination(
                icon: Badge(isLabelVisible: workBadge > 0, label: Text('$workBadge'), child: const Icon(Icons.work_outline)),
                selectedIcon: const Icon(Icons.work), label: l.tabWork)),
      if (repo.isAdmin)
        ('admin', const AdminScreen(),
            NavigationDestination(icon: const Icon(Icons.admin_panel_settings_outlined),
                selectedIcon: const Icon(Icons.admin_panel_settings), label: l.tabAdmin)),
      ('account', const AccountScreen(),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: l.tabAccount)),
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
                    content: Text(l.loadError),
                    actions: [TextButton(onPressed: repo.refresh, child: Text(l.retry))],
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
