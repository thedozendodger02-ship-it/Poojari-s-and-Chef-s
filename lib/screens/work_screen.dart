import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
import '../logic/commission.dart';
import '../main.dart';
import '../l10n/l10n.dart';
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
    final l = context.l;
    final me = repo.myListing;
    if (me == null) return EmptyNote(l.registerFromAccount);
    final pending = repo.incomingRequests.where((b) => b.status == BookingStatus.pending).toList();
    final booked = repo.incomingRequests.where((b) => b.status.isBooked).toList();
    final t = Theme.of(context).textTheme;
    final emergency = CommissionSplit.emergency(baseFee: me.baseFee,
        surchargePercent: repo.rules.emergencySurchargePercent, platformShare: repo.rules.platformSharePercent / 100);

    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      PageTitle(l.myWork),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ProviderAvatar(me),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(me.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                Text(me.type.tr(l)),
              ])),
              StatusChip(me.verified ? l.verified : l.underReview, good: me.verified),
            ]),
            const SizedBox(height: 10),
            Text(l.yourPrice(formatInr(me.baseFee)), style: const TextStyle(fontWeight: FontWeight.w700)),
            if (me.expectedFee != null && me.expectedFee != me.baseFee)
              Text(l.youAsked(formatInr(me.expectedFee!)), style: t.bodySmall),
            Text('${l.biddingShare(formatInr(me.baseFee), 100 - repo.rules.platformSharePercent)} '
                '${l.emergencyPay(formatInr(emergency.total), formatInr(emergency.providerPayout))}',
                style: t.bodySmall),
            if (!me.verified)
              Text(me.idProofPath == null || !me.hasPhoto ? l.uploadIdNote : l.idReceived,
                  style: t.bodySmall?.copyWith(color: AppColors.saffronDark, fontWeight: FontWeight.w600)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen(standalone: true))),
                child: Text(l.editListing),
              ),
            ),
          ]),
        ),
      ),
      if (repo.privateInfo[me.id]?.location == null && repo.pendingLocation == null)
        Card(
          color: AppColors.saffronLight,
          child: ListTile(
            leading: const Icon(Icons.location_off_outlined, color: AppColors.kumkum),
            title: Text(l.addLocationNote, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700)),
            trailing: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen(standalone: true))),
              child: Text(l.takeLocation),
            ),
          ),
        ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.availableEmergencies, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(me.verified ? l.availableEmergenciesOn : l.availableAfterVerify),
        value: me.emergencyAvailable,
        onChanged: me.verified ? (on) => runAction(context, () => repo.setEmergencyAvailable(on)) : null,
      ),
      if (me.emergencyAvailable && me.verified) ...[
        SectionTitle(l.emergencyRequests, trailing: StatusChip(l.openCount(repo.openEmergencies.length), bad: repo.openEmergencies.isNotEmpty)),
        if (repo.openEmergencies.isEmpty) EmptyNote(l.noOpenEmergency),
        for (final e in repo.openEmergencies) _OpenEmergency(e, myPrice: e.myPrice ?? repo.rules.emergencyPrice(me.baseFee)),
      ],
      if (repo.myEmergencyJobs.isNotEmpty) ...[
        SectionTitle(l.emergencyJobs),
        for (final e in repo.myEmergencyJobs)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(e.occasion),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${formatSlot(e.neededAt)} · ${areaName(context, e.locality)} · ${l.youReceive(formatInr(e.providerPayout ?? 0))}'),
                if (e.customerPhone != null) PhoneButton(e.customerPhone!, label: e.customerName),
              ]),
            ),
          ),
      ],
      SectionTitle(l.requestsToAnswer, trailing: pending.isEmpty ? null : StatusChip(l.newCount(pending.length), bad: true)),
      if (pending.isEmpty) EmptyNote(l.noNewRequests),
      for (final b in pending)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${b.customerName}${b.customerLocality != null ? ' · ${areaName(context, b.customerLocality!)}' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${formatSlot(b.slot)} · ${formatInr(b.price)}'),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton(
                    onPressed: () => runAction(context, () => repo.respondToRequest(b.id, false), success: l.declinedMsg),
                    child: Text(l.decline))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(
                    onPressed: () => runAction(context, () => repo.respondToRequest(b.id, true), success: l.confirmedCanCall),
                    child: Text(l.accept))),
              ]),
            ]),
          ),
        ),
      SectionTitle(l.confirmedBookings),
      if (booked.isEmpty) EmptyNote(l.noConfirmed),
      for (final b in booked)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text('${b.customerName} · ${formatSlot(b.slot)}'),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${b.status == BookingStatus.won ? l.wonInBidding : l.booked} · ${l.youReceive(formatInr(b.providerPayout ?? b.price))}'),
              if (b.customerPhone != null) PhoneButton(b.customerPhone!, label: l.call),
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
    final l = context.l;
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
            Text('${formatSlot(e.neededAt)} · ${areaName(context, e.locality)}${e.guests != null ? ' · ${l.guestsCount(e.guests!)}' : ''}'),
            if (e.notes.isNotEmpty) Text(e.notes, style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 6),
            Text(overBudget
                ? l.overBudgetNote(formatInr(myPrice), formatInr(e.maxBudget!))
                : l.yourEmergencyPrice(formatInr(myPrice)),
                style: TextStyle(fontWeight: FontWeight.w700, color: overBudget ? AppColors.kumkum : AppColors.leaf)),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: overBudget
                  ? null
                  : () => runAction(context, () => repo.acceptEmergency(e.id),
                      success: l.acceptedCall),
              child: Text(l.acceptJob),
            ),
          ]),
        ),
      ),
    );
  }
}
