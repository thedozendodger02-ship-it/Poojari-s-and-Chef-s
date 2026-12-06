import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../l10n/l10n.dart';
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
    final l = context.l;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      PageTitle(l.account),
      const SizedBox(height: 8),
      Card(
        child: ListTile(
          leading: listing != null ? ProviderAvatar(listing, radius: 22) : const CircleAvatar(child: Icon(Icons.person)),
          title: Text(me?.name.isNotEmpty == true ? me!.name : l.signedIn),
          subtitle: Text([me?.phone, if (me?.locality != null) areaName(context, me!.locality!)].whereType<String>().join(' · ')),
          trailing: StatusChip(repo.role.tr(l), good: repo.role.isAdmin),
        ),
      ),
      SectionTitle(l.workWithUs),
      Card(
        child: ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: Text(listing == null ? l.registerAsProvider : l.editMyListing),
          subtitle: Text(listing == null
              ? l.registerPitch
              : listing.verified ? l.liveAs(listing.type.tr(l)) : l.underReview),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen(standalone: true))),
        ),
      ),
      SectionTitle(l.help),
      Card(
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.support_agent),
            title: Text(l.support),
            subtitle: Text(l.supportText(supportPhone)),
          ),
          // Shown, not switchable: the language is chosen once, at the start.
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l.language),
            subtitle: Text(l.languageFixed),
            trailing: Text(context.isTelugu ? 'తెలుగు' : 'English',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      if (repo.isDemo) ...[
        SectionTitle(l.demoViewAs),
        Text(l.demoNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        SegmentedButton<UserRole>(
          segments: [for (final r in UserRole.values) ButtonSegment(value: r, label: Text(r.tr(l), textAlign: TextAlign.center))],
          selected: {repo.role},
          showSelectedIcon: false,
          onSelectionChanged: (s) => repo.switchDemoRole(s.first),
        ),
      ] else ...[
        const SizedBox(height: 24),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(l.signOut),
          onPressed: repo.signOut,
        ),
      ],
    ]);
  }
}
