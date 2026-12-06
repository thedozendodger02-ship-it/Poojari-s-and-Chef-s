import 'package:material_ui/material_ui.dart';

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
    final list = repo.providers.where((p) => _filter == null || p.type == _filter).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
      Text('Shubhakaryam', style: TextStyle(
          color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800, fontSize: 15)),
      Text('Book Pujari & Chefs',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      Text('Kadapa', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 12),
      SegmentedButton<ProviderType?>(
        segments: const [
          ButtonSegment(value: null, label: Text('All')),
          ButtonSegment(value: ProviderType.poojari, label: Text('Poojaris')),
          ButtonSegment(value: ProviderType.chef, label: Text('Chefs')),
        ],
        selected: {_filter},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _filter = s.first),
      ),
      const SizedBox(height: 12),
      if (list.isEmpty) const Text('No providers yet.'),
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
