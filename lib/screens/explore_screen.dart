import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../main.dart';
import '../models/models.dart';
import '../widgets/common.dart';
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
      Text(l.appName, style: TextStyle(
          color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800, fontSize: 15)),
      Text(l.tagline, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      Text(l.cityKadapa, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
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
          auction: repo.auctionFor(p.id),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProviderDetailScreen(providerId: p.id))),
        ),
    ]);
  }
}
