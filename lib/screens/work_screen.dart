import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
import '../logic/commission.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

/// Provider's side: listing status, emergency availability, requests to answer.
class WorkScreen extends StatelessWidget {
  const WorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = repo.myListing;
    if (l == null) return const EmptyNote('Register as a provider from Account.');
    final pending = repo.incomingRequests.where((b) => b.status == BookingStatus.pending).toList();
    final booked = repo.incomingRequests.where((b) => b.status.isBooked).toList();
    final t = Theme.of(context).textTheme;
    final emergency = CommissionSplit.emergency(baseFee: l.baseFee,
        surchargePercent: repo.rules.emergencySurchargePercent, platformShare: repo.rules.platformSharePercent / 100);

    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      const PageTitle('My work'),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ProviderAvatar(l),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                Text(l.type.label),
              ])),
              StatusChip(l.verified ? 'Verified' : 'Under review', good: l.verified),
            ]),
            const SizedBox(height: 10),
            Text('Your price: ${formatInr(l.baseFee)}', style: const TextStyle(fontWeight: FontWeight.w700)),
            if (l.expectedFee != null && l.expectedFee != l.baseFee)
              Text('You asked for ${formatInr(l.expectedFee!)}. Prices are set by Shubhakaryam.', style: t.bodySmall),
            Text('In bidding you get ${formatInr(l.baseFee)} + ${100 - repo.rules.platformSharePercent}% of every rupee bid above it. '
                'Emergency jobs cost the family ${formatInr(emergency.total)}; you receive ${formatInr(emergency.providerPayout)}.',
                style: t.bodySmall),
            if (!l.verified)
              Text(l.idProofPath == null ? 'Upload your ID proof so we can verify you.' : 'ID proof received. Verification usually takes 48 hours.',
                  style: t.bodySmall?.copyWith(color: AppColors.saffronDark, fontWeight: FontWeight.w600)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen(standalone: true))),
                child: const Text('Edit listing'),
              ),
            ),
          ]),
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Available for emergencies', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(l.verified
            ? 'Families with sudden needs can reach you. Turn off when you are busy.'
            : 'Available once you are verified.'),
        value: l.emergencyAvailable,
        onChanged: l.verified ? (on) => runAction(context, () => repo.setEmergencyAvailable(on)) : null,
      ),
      if (l.emergencyAvailable && l.verified) ...[
        SectionTitle('Emergency requests', trailing: StatusChip('${repo.openEmergencies.length} open', bad: repo.openEmergencies.isNotEmpty)),
        if (repo.openEmergencies.isEmpty) const EmptyNote('No open emergency requests right now.'),
        for (final e in repo.openEmergencies) _OpenEmergency(e, myPrice: e.myPrice ?? repo.rules.emergencyPrice(l.baseFee)),
      ],
      if (repo.myEmergencyJobs.isNotEmpty) ...[
        const SectionTitle('Emergency jobs you accepted'),
        for (final e in repo.myEmergencyJobs)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(e.occasion),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${formatSlot(e.neededAt)} · ${e.locality} · you receive ${formatInr(e.providerPayout ?? 0)}'),
                if (e.customerPhone != null) PhoneButton(e.customerPhone!, label: e.customerName),
              ]),
            ),
          ),
      ],
      SectionTitle('Requests to answer', trailing: pending.isEmpty ? null : StatusChip('${pending.length} new', bad: true)),
      if (pending.isEmpty) const EmptyNote('No new requests.'),
      for (final b in pending)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${b.customerName}${b.customerLocality != null ? ' · ${b.customerLocality}' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${formatSlot(b.slot)} · ${formatInr(b.price)}'),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton(
                    onPressed: () => runAction(context, () => repo.respondToRequest(b.id, false), success: 'Declined.'),
                    child: const Text('Decline'))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(
                    onPressed: () => runAction(context, () => repo.respondToRequest(b.id, true), success: 'Confirmed. The family can now call you.'),
                    child: const Text('Accept'))),
              ]),
            ]),
          ),
        ),
      const SectionTitle('Confirmed bookings'),
      if (booked.isEmpty) const EmptyNote('No confirmed bookings yet.'),
      for (final b in booked)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text('${b.customerName} · ${formatSlot(b.slot)}'),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${b.status == BookingStatus.won ? 'Won in bidding' : 'Booked'} · you receive ${formatInr(b.providerPayout ?? b.price)}'),
              if (b.customerPhone != null) PhoneButton(b.customerPhone!, label: 'Call'),
            ]),
          ),
        ),
    ]);
  }
}

class _OpenEmergency extends StatelessWidget {
  const _OpenEmergency(this.e, {required this.myPrice});
  final EmergencyRequest e;
  final int myPrice;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final overBudget = e.maxBudget != null && myPrice > e.maxBudget!;
    return Card(
      color: AppColors.saffronLight,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.black87),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.occasion, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text('${formatSlot(e.neededAt)} · ${e.locality}${e.guests != null ? ' · ${e.guests} guests' : ''}'),
            if (e.notes.isNotEmpty) Text(e.notes, style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 6),
            Text(overBudget
                ? 'Your emergency price ${formatInr(myPrice)} is above their budget of ${formatInr(e.maxBudget!)}.'
                : 'Your emergency price: ${formatInr(myPrice)}',
                style: TextStyle(fontWeight: FontWeight.w700, color: overBudget ? AppColors.kumkum : AppColors.leaf)),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: overBudget
                  ? null
                  : () => runAction(context, () => repo.acceptEmergency(e.id),
                      success: 'Accepted. Call the family to confirm the details.'),
              child: const Text('Accept this job'),
            ),
          ]),
        ),
      ),
    );
  }
}
