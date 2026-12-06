import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'provider_detail_screen.dart';

/// The family's bids and bookings.
class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final bids = repo.auctions.where((a) => a.iHaveBid).toList();
    final upcoming = repo.myBookings.where((b) => b.status.isBooked || b.status == BookingStatus.pending
        || b.status == BookingStatus.inAuction).toList();
    final past = repo.myBookings.where((b) => !upcoming.contains(b)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      const PageTitle('My bookings'),
      const SectionTitle('Bidding'),
      if (bids.isEmpty) const EmptyNote('No bids. Providers marked "High demand" in Explore are open for bidding.'),
      for (final a in bids)
        ProviderTile(
          provider: a.provider,
          auction: a,
          chip: HighDemandChip(
            label: a.iAmWinning ? 'Winning · ${a.slotLabel}' : 'Outbid · ${a.slotLabel}',
            color: a.iAmWinning ? AppColors.leaf : AppColors.kumkum,
          ),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProviderDetailScreen(providerId: a.provider.id))),
        ),
      const SectionTitle('Upcoming'),
      if (upcoming.isEmpty) const EmptyNote('Nothing booked yet.'),
      for (final b in upcoming) _BookingCard(b),
      if (past.isNotEmpty) ...[
        const SectionTitle('Earlier'),
        for (final b in past) _BookingCard(b),
      ],
    ]);
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard(this.b);
  final BookingRequest b;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final canCancel = b.status == BookingStatus.pending || b.status == BookingStatus.confirmed;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(b.providerName, style: const TextStyle(fontWeight: FontWeight.w700))),
            StatusChip(b.status.label, good: b.status.isBooked,
                bad: b.status == BookingStatus.declined || b.status == BookingStatus.lost || b.status == BookingStatus.cancelled),
          ]),
          Text('${b.providerType.label} · ${formatSlot(b.slot)} · ${formatInr(b.price)}'),
          if (b.status.isBooked)
            Text('Pay ${formatInr(repo.rules.holdDeposit(b.price))} now to hold the slot, the rest after the ceremony.',
                style: Theme.of(context).textTheme.bodySmall),
          if (b.providerPhone != null) PhoneButton(b.providerPhone!, label: 'Call'),
          if (canCancel)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Cancel this booking?'),
                      content: Text('${b.providerName} on ${formatSlot(b.slot)}.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep')),
                        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cancel booking')),
                      ],
                    ),
                  );
                  if (yes == true && context.mounted) {
                    await runAction(context, () => repo.cancelBooking(b.id), success: 'Booking cancelled.');
                  }
                },
                child: const Text('Cancel'),
              ),
            ),
        ]),
      ),
    );
  }
}
