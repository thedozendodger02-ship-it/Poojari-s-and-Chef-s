import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'provider_detail_screen.dart';

class MyBidsScreen extends StatelessWidget {
  const MyBidsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final mine = repo.auctions.where((a) => a.iHaveBid).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
      Text('My bids', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      if (mine.isEmpty)
        const Text('No bids yet. Open a provider marked "High demand" in Explore to place one.'),
      for (final a in mine)
        ProviderTile(
          provider: a.provider,
          auction: a,
          chip: HighDemandChip(
            label: a.iAmWinning ? 'Winning · ${a.slotLabel}' : 'Outbid · ${a.slotLabel}',
            color: a.iAmWinning ? SevaColors.leaf : SevaColors.kumkum,
          ),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProviderDetailScreen(providerId: a.provider.id))),
        ),
    ]);
  }
}
