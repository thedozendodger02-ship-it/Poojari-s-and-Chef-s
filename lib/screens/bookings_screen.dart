import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'ask_poojaris_screen.dart';
import 'chef_request_screen.dart';

/// The family's cooking requests and bookings.
class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final requests = [...repo.myChefRequests]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final now = DateTime.now();
    final upcoming = repo.myBookings
        .where((b) => (b.status.isBooked || b.status == BookingStatus.pending) && b.slot.isAfter(now))
        .toList();
    final past = repo.myBookings.where((b) => !upcoming.contains(b)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      PageTitle(l.myBookings),
      SectionTitle(l.cookingRequests),
      if (requests.isEmpty) EmptyNote(l.noCookingRequests),
      for (final r in requests) _RequestCard(r),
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

class _RequestCard extends StatelessWidget {
  const _RequestCard(this.r);
  final ChefRequest r;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final quotes = repo.quotesFor(r.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.restaurant_menu, color: AppColors.kumkum),
        title: Text('${r.functionType} · ${l.platesCount(r.plates)}', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text([
          formatSlot(r.eventAt),
          r.foodType.tr(l),
          if (r.status == ChefRequestStatus.open) l.quotesCount(quotes.length),
        ].join(' · ')),
        trailing: StatusChip(r.status.tr(l), good: r.status == ChefRequestStatus.booked,
            bad: r.status == ChefRequestStatus.cancelled || r.status == ChefRequestStatus.expired),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChefRequestDetailScreen(requestId: r.id))),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard(this.b);
  final BookingRequest b;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final now = DateTime.now();
    final isPoojari = b.providerType == ProviderType.poojari;
    final canCancel = (b.status == BookingStatus.pending || b.status == BookingStatus.confirmed) && b.slot.isAfter(now);
    final canExtra = isPoojari && b.status.isBooked;
    final canRate = b.status.isBooked && b.slot.isBefore(now) && !b.reviewed;
    final canMarkDone = b.status.isBooked && b.slot.isBefore(now) && b.doneAt == null;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (repo.provider(b.providerId) case final p?) ...[
              ProviderAvatar(p, radius: 20),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(b.providerName, style: const TextStyle(fontWeight: FontWeight.w700))),
            StatusChip(b.status.tr(l), good: b.status.isBooked,
                bad: b.status == BookingStatus.declined || b.status == BookingStatus.lost || b.status == BookingStatus.cancelled),
          ]),
          Text([
            if (b.poojaType != null) repo.poojaName(b.poojaType) else b.providerType.tr(l),
            formatSlot(b.slot),
            isPoojari ? l.dakshinaAmount(formatInr(b.price)) : l.totalPrice(formatInr(b.price)),
          ].join(' · ')),
          if (b.extraDakshina > 0)
            Text(l.extraDakshinaGot(formatInr(b.extraDakshina)),
                style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700)),
          if (b.status.isBooked && b.doneAt == null)
            SupportCallButton(note: isPoojari ? l.poojariCallNote : l.chefCallNote),
          if (b.doneAt != null) Text(l.functionDoneThanks, style: const TextStyle(color: AppColors.leaf)),
          if (b.reviewed) Text(l.rated, style: Theme.of(context).textTheme.bodySmall),
          Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
            if (b.poojariRequestId != null)
              TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PoojariRequestDetailScreen(requestId: b.poojariRequestId!))),
                child: Text(l.viewRequest),
              ),
            if (canMarkDone)
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                icon: const Icon(Icons.task_alt, size: 18),
                label: Text(l.markFunctionDone),
                onPressed: () => runAction(context, () => repo.markFunctionDone(b.id), success: l.functionDoneThanks),
              ),
            if (b.chefRequestId != null)
              TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChefRequestDetailScreen(requestId: b.chefRequestId!))),
                child: Text(l.viewRequest),
              ),
            if (canExtra)
              TextButton.icon(
                icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
                label: Text(l.giveExtraDakshina),
                onPressed: () async {
                  final amount = await showDialog<int>(context: context, builder: (_) => const _ExtraDakshinaDialog());
                  if (amount != null && context.mounted) {
                    await runAction(context, () => repo.giveExtraDakshina(b.id, amount), success: l.extraDakshinaThanks);
                  }
                },
              ),
            if (canRate)
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                icon: const Icon(Icons.star_outline, size: 18),
                label: Text(l.rate),
                onPressed: () async {
                  final r = await showDialog<(int, String)>(context: context, builder: (_) => _ReviewDialog(b.providerName));
                  if (r != null && context.mounted) {
                    await runAction(context, () => repo.addReview(b.id, r.$1, r.$2), success: l.reviewThanks);
                  }
                },
              ),
            if (canCancel)
              TextButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: Text(l.cancelBookingQ),
                      content: Text('${b.providerName} · ${formatSlot(b.slot)}'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keep)),
                        FilledButton(
                            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                            onPressed: () => Navigator.pop(c, true),
                            child: Text(l.cancelBooking)),
                      ],
                    ),
                  );
                  if (yes == true && context.mounted) {
                    await runAction(context, () => repo.cancelBooking(b.id), success: l.bookingCancelled);
                  }
                },
                child: Text(l.cancel),
              ),
          ]),
        ]),
      ),
    );
  }
}

class _ExtraDakshinaDialog extends StatefulWidget {
  const _ExtraDakshinaDialog();
  @override
  State<_ExtraDakshinaDialog> createState() => _ExtraDakshinaDialogState();
}

class _ExtraDakshinaDialogState extends State<_ExtraDakshinaDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Text(l.giveExtraDakshina),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.extraDakshinaHelp),
        const SizedBox(height: 12),
        TextField(
          controller: _c,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l.amountLabel, prefixText: '₹ '),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(context, int.tryParse(_c.text)),
          child: Text(l.save),
        ),
      ],
    );
  }
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog(this.name);
  final String name;
  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  int _stars = 5;
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Text(l.rateTitle(widget.name)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Stars(_stars, size: 30, onChanged: (v) => setState(() => _stars = v)),
        TextField(controller: _c, maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: l.reviewComment)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(context, (_stars, _c.text.trim())),
          child: Text(l.save),
        ),
      ],
    );
  }
}
