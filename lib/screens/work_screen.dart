import 'package:material_ui/material_ui.dart';

import '../logic/rules.dart';
import '../main.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'ask_poojaris_screen.dart';
import 'chef_request_screen.dart';
import 'provider_settings_screen.dart';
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
    final isChef = me.type == ProviderType.chef;
    InviteStatus? st(ChefRequest r) => repo.myInviteStatus(r.id) ?? r.myInviteStatus;
    InviteStatus? pst(PoojariRequest r) => repo.myPoojariInviteStatus(r.id) ?? r.myInviteStatus;
    final askInbox = repo.poojariInbox.where((r) => r.status == ChefRequestStatus.open
        || pst(r) == InviteStatus.selected).toList()
      ..sort((a, b) => a.replyDeadline.compareTo(b.replyDeadline));
    final inbox = repo.chefInbox.where((r) => r.status == ChefRequestStatus.open
        || st(r) == InviteStatus.selected).toList()
      ..sort((a, b) => a.quoteDeadline.compareTo(b.quoteDeadline));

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
            if (isChef) ...[
              Text(me.maxPlates == null
                  ? l.menuSummaryNoPlates(repo.chefMenu(me.id).length)
                  : l.menuSummary(repo.chefMenu(me.id).length, me.maxPlates!),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(l.yourPrice(formatInr(me.baseFee)), style: t.bodySmall),
            ] else
              Text(l.dakshinaCount(repo.dakshinaFor(me.id).length), style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(trustLine(l, me), style: t.bodySmall),
            if (!isChef)
              Text(me.emergencyDakshina == null
                  ? l.noEmergencyDakshina
                  : l.emergencyDakshinaLine(formatInr(me.emergencyDakshina!)), style: t.bodySmall),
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
            ...listingSettingsButtons(context, me),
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
      if (isChef && me.emergencyAvailable && me.emergencyPlateRate == null)
        Text(l.setEmergencyRateFirst, style: t.bodySmall?.copyWith(color: AppColors.kumkum, fontWeight: FontWeight.w600)),
      if (!isChef && me.emergencyAvailable && me.emergencyDakshina == null)
        Text(l.setEmergencyDakshinaFirst, style: t.bodySmall?.copyWith(color: AppColors.kumkum, fontWeight: FontWeight.w600)),
      if (!isChef) ...[
        SectionTitle(l.askInboxTitle,
            trailing: askInbox.any((r) => pst(r) == InviteStatus.invited)
                ? StatusChip(l.newCount(askInbox.where((r) => pst(r) == InviteStatus.invited).length), bad: true)
                : null),
        if (askInbox.isEmpty) EmptyNote(l.noAskInbox),
        for (final r in askInbox)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(repo.poojaName(r.poojaType), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text([
                formatSlot(r.eventAt),
                areaName(context, r.locality),
                if (r.takesReplies(DateTime.now())) l.repliesClose(formatSlot(r.replyDeadline)),
              ].join(' · ')),
              trailing: pst(r) == null
                  ? null
                  : StatusChip(pst(r)!.trPoojari(l),
                      good: pst(r) == InviteStatus.selected || pst(r) == InviteStatus.quoted,
                      bad: pst(r) == InviteStatus.invited),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PoojariReplyScreen(requestId: r.id))),
            ),
          ),
      ],
      if (isChef) ...[
        SectionTitle(l.chefInboxTitle,
            trailing: inbox.any((r) => st(r) == InviteStatus.invited)
                ? StatusChip(l.newCount(inbox.where((r) => st(r) == InviteStatus.invited).length), bad: true)
                : null),
        if (inbox.isEmpty) EmptyNote(l.noChefInbox),
        for (final r in inbox)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text('${r.functionType} · ${l.platesCount(r.plates)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text([
                formatSlot(r.eventAt),
                areaName(context, r.locality),
                r.foodType.tr(l),
                if (r.status == ChefRequestStatus.open && r.takesQuotes(DateTime.now())) l.quotesClose(formatSlot(r.quoteDeadline)),
              ].join(' · ')),
              trailing: st(r) == null
                  ? null
                  : StatusChip(st(r)!.tr(l),
                      good: st(r) == InviteStatus.selected || st(r) == InviteStatus.quoted,
                      bad: st(r) == InviteStatus.invited),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChefQuoteScreen(requestId: r.id))),
            ),
          ),
      ],
      if (me.emergencyAvailable && me.verified) ...[
        SectionTitle(l.emergencyRequests, trailing: StatusChip(l.openCount(repo.openEmergencies.length), bad: repo.openEmergencies.isNotEmpty)),
        if (repo.openEmergencies.isEmpty) EmptyNote(l.noOpenEmergency),
        for (final e in repo.openEmergencies) _OpenEmergency(e, myPrice: e.myPrice ?? repo.rules.emergencyPriceFor(me, guests: e.guests) ?? 0),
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
                if (e.type == ProviderType.chef) SupportCallButton(note: l.chefSideCallNote),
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
              Text([
                if (b.poojaType != null) repo.poojaName(b.poojaType),
                formatSlot(b.slot),
                l.dakshinaAmount(formatInr(b.price)),
              ].join(' · ')),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton(
                    onPressed: () => runAction(context, () => repo.respondToRequest(b.id, false), success: l.declinedMsg),
                    child: Text(l.decline))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(
                    onPressed: () => runAction(context, () => repo.respondToRequest(b.id, true),
                        success: isChef ? l.confirmedChef : l.confirmedCanCall),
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
              Text([
                if (b.poojaType != null) repo.poojaName(b.poojaType),
                b.status == BookingStatus.won ? l.wonInBidding : l.booked,
                l.youReceive(formatInr(b.providerPayout ?? b.price)),
              ].join(' · ')),
              if (b.extraDakshina > 0)
                Text(l.extraDakshinaGot(formatInr(b.extraDakshina)),
                    style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700)),
              if (b.customerPhone != null) PhoneButton(b.customerPhone!, label: l.call),
              if (isChef) SupportCallButton(note: l.chefSideCallNote),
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
    final isPoojari = e.type == ProviderType.poojari;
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
            Text(isPoojari
                ? (overBudget
                    ? l.overBudgetDakshinaNote(formatInr(myPrice), formatInr(e.maxBudget!))
                    : l.emergencyDakshinaLine(formatInr(myPrice)))
                : overBudget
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
