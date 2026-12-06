import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
    final l = context.l;
    final bids = repo.auctions.where((a) => a.iHaveBid).toList();
    final upcoming = repo.myBookings.where((b) => b.status.isBooked || b.status == BookingStatus.pending
        || b.status == BookingStatus.inAuction).toList();
    final past = repo.myBookings.where((b) => !upcoming.contains(b)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      PageTitle(l.myBookings),
      SectionTitle(l.bidding),
      if (bids.isEmpty) EmptyNote(l.noBids),
      for (final a in bids)
        ProviderTile(
          provider: a.provider,
          auction: a,
          chip: HighDemandChip(
            label: a.iAmWinning ? l.winningSlot(a.slotLabel) : l.outbidSlot(a.slotLabel),
            color: a.iAmWinning ? AppColors.leaf : AppColors.kumkum,
          ),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProviderDetailScreen(providerId: a.provider.id))),
        ),
      SectionTitle(l.upcoming),
      if (upcoming.isEmpty) EmptyNote(l.nothingBooked),
      for (final b in upcoming) _BookingCard(b),
      if (past.isNotEmpty) ...[
        SectionTitle(l.earlier),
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
    final l = context.l;
    final canCancel = b.status == BookingStatus.pending || b.status == BookingStatus.confirmed;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (repo.allProviders.where((p) => p.id == b.providerId).firstOrNull case final p?) ...[
              ProviderAvatar(p, radius: 20),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(b.providerName, style: const TextStyle(fontWeight: FontWeight.w700))),
            StatusChip(b.status.tr(l), good: b.status.isBooked,
                bad: b.status == BookingStatus.declined || b.status == BookingStatus.lost || b.status == BookingStatus.cancelled),
          ]),
          Text('${b.providerType.tr(l)} · ${formatSlot(b.slot)} · ${formatInr(b.price)}'),
          if (b.status.isBooked)
            Text(l.payToHold(formatInr(repo.rules.holdDeposit(b.price))), style: Theme.of(context).textTheme.bodySmall),
          if (b.providerPhone != null) PhoneButton(b.providerPhone!, label: l.call),
          if (canCancel)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: Text(l.cancelBookingQ),
                      content: Text('${b.providerName} · ${formatSlot(b.slot)}'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keep)),
                        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.cancelBooking)),
                      ],
                    ),
                  );
                  if (yes == true && context.mounted) {
                    await runAction(context, () => repo.cancelBooking(b.id), success: l.bookingCancelled);
                  }
                },
                child: Text(l.cancel),
              ),
            ),
        ]),
      ),
    );
  }
}
