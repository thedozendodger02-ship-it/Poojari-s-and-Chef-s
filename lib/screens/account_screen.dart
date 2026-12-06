import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../main.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final me = repo.me;
    final listing = repo.myListing;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      const PageTitle('Account'),
      const SizedBox(height: 8),
      Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(me?.name.isNotEmpty == true ? me!.name : 'Signed in'),
          subtitle: Text([me?.phone, me?.locality].whereType<String>().join(' · ')),
          trailing: StatusChip(repo.role.label, good: repo.role.isAdmin),
        ),
      ),
      const SectionTitle('Work with us'),
      Card(
        child: ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: Text(listing == null ? 'Register as a poojari or chef' : 'Edit my listing'),
          subtitle: Text(listing == null
              ? 'Get bookings in Kadapa. Prices are set with Shubhakaryam.'
              : listing.verified ? 'Live · ${listing.type.label}' : 'Under review'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen(standalone: true))),
        ),
      ),
      const SectionTitle('Help'),
      const Card(
        child: ListTile(
          leading: Icon(Icons.support_agent),
          title: Text('Support'),
          subtitle: Text('For cancellations after a provider has accepted, disputes or payments, call $supportPhone.'),
        ),
      ),
      if (repo.isDemo) ...[
        const SectionTitle('Demo: view the app as'),
        Text('Sample data only. Switch to try each kind of user.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        SegmentedButton<UserRole>(
          segments: [for (final r in UserRole.values) ButtonSegment(value: r, label: Text(r.label, textAlign: TextAlign.center))],
          selected: {repo.role},
          showSelectedIcon: false,
          onSelectionChanged: (s) => repo.switchDemoRole(s.first),
        ),
      ] else ...[
        const SizedBox(height: 24),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
          onPressed: repo.signOut,
        ),
      ],
    ]);
  }
}
