import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'chef_request_screen.dart';
import 'notifications_screen.dart';
import 'provider_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  ProviderType? _filter;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final list = repo.providers.where((p) => _filter == null || p.type == _filter).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.appName, style: TextStyle(
                color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800, fontSize: 15)),
            Text(l.tagline, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            Text(l.cityKadapa, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
        const NotificationBell(),
      ]),
      const SizedBox(height: 12),
      Card(
        color: AppColors.kumkum,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChefRequestScreen())),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const Icon(Icons.restaurant_menu, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.bookChefTitle,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                  Text(l.bookChefSub, style: const TextStyle(color: Colors.white, fontSize: 13)),
                ]),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SegmentedButton<ProviderType?>(
        segments: [
          ButtonSegment(value: null, label: Text(l.all)),
          ButtonSegment(value: ProviderType.poojari, label: Text(l.typePoojaris)),
          ButtonSegment(value: ProviderType.chef, label: Text(l.typeChefs)),
        ],
        selected: {_filter},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _filter = s.first),
      ),
      const SizedBox(height: 12),
      if (list.isEmpty) EmptyNote(l.noProviders),
      for (final p in list)
        ProviderTile(
          provider: p,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProviderDetailScreen(providerId: p.id))),
        ),
    ]);
  }
}
