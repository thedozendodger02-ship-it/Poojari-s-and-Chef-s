import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
import '../logic/commission.dart';
import '../main.dart';
import '../theme.dart';

/// Admin view: what the platform earned from auctions.
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final splits = repo.closedAuctions
        .map((c) => CommissionSplit.calculate(baseFee: c.baseFee, winningBid: c.winningBid))
        .toList();
    final commission = splits.fold<int>(0, (s, x) => s + x.platformCommission);
    final gross = splits.fold<int>(0, (s, x) => s + x.total);
    final extra = splits.fold<int>(0, (s, x) => s + x.extra);
    final t = Theme.of(context).textTheme;

    Widget kpi(String value, String label) => Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(child: Text(value, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
              Text(label, style: t.bodySmall),
            ]),
          ),
        );

    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
      Text('Platform earnings', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1.9,
        children: [
          kpi(formatInr(commission), 'Your 50% commission'),
          kpi(formatInr(gross), 'Auction bookings value'),
          kpi(formatInr(extra), 'Extra bid over base'),
          kpi('${splits.length}', 'Auctions closed'),
        ],
      ),
      const SizedBox(height: 16),
      Text('Closed auctions', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      for (var i = 0; i < splits.length; i++)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(repo.closedAuctions[i].providerName),
          subtitle: Text('Base ${formatInr(splits[i].baseFee)} · won at ${formatInr(splits[i].total)} · '
              'provider gets ${formatInr(splits[i].providerPayout)}'),
          trailing: Text('+${formatInr(splits[i].platformCommission)}',
              style: const TextStyle(color: SevaColors.leaf, fontWeight: FontWeight.w700)),
        ),
      const SizedBox(height: 8),
      Text('Sample data.', style: t.bodySmall),
    ]);
  }
}
