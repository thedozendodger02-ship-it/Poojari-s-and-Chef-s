import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
import '../models/models.dart';
import '../theme.dart';

class ProviderAvatar extends StatelessWidget {
  const ProviderAvatar(this.provider, {super.key, this.radius = 26});
  final ServiceProvider provider;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = SevaColors.avatars[provider.id.hashCode.abs() % SevaColors.avatars.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(provider.initials,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: radius * .7)),
    );
  }
}

class HighDemandChip extends StatelessWidget {
  const HighDemandChip({super.key, this.label = 'High demand · bidding', this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
            color: color ?? SevaColors.kumkum, borderRadius: BorderRadius.circular(99)),
        child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class ProviderTile extends StatelessWidget {
  const ProviderTile({super.key, required this.provider, this.auction, required this.onTap, this.chip});
  final ServiceProvider provider;
  final Auction? auction;
  final VoidCallback onTap;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            ProviderAvatar(provider),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(provider.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(provider.specialities, style: t.bodySmall?.copyWith(color: muted)),
                Text(provider.rating == null
                    ? 'New · not yet rated'
                    : '★ ${provider.rating} · ${provider.completedBookings} bookings',
                    style: t.bodySmall?.copyWith(color: muted)),
                if (chip != null) chip! else if (auction != null) const HighDemandChip(),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatInr(auction?.currentPrice ?? provider.baseFee),
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(auction != null ? 'top bid' : 'base', style: t.bodySmall?.copyWith(color: muted)),
            ]),
          ]),
        ),
      ),
    );
  }
}
