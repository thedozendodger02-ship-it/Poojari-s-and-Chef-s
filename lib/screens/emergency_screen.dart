import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// For sudden needs: post once, every available provider of that type sees
/// it, the first to accept gets the booking (poojari: basic dakshina +
/// surcharge; chef: their emergency rate per plate × plates).
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final ready = repo.emergencyReady;
    final mine = repo.myEmergencies;
    final active = mine.where((e) => e.status == EmergencyStatus.open || e.status == EmergencyStatus.accepted).toList();
    final past = mine.where((e) => !active.contains(e)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      PageTitle(l.emergencyTitle, subtitle: l.emergencySubtitle(repo.rules.emergencyWindowHours)),
      const SizedBox(height: 12),
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final t in ProviderType.values)
          Expanded(
            child: Card(
              color: AppColors.kumkum,
              margin: EdgeInsets.only(right: t == ProviderType.poojari ? 6 : 0, left: t == ProviderType.chef ? 6 : 0),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EmergencyForm(type: t))),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(t == ProviderType.poojari ? Icons.local_fire_department : Icons.restaurant, color: Colors.white),
                    const SizedBox(height: 8),
                    Text(t == ProviderType.poojari ? l.urgentPoojari : l.urgentChef,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(
                      ready[t] == null
                          ? l.noneAvailable
                          : t == ProviderType.chef
                              ? l.readyNowPlate(ready[t]!.ready, formatInr(ready[t]!.fromPrice))
                              : l.readyNow(ready[t]!.ready, formatInr(ready[t]!.fromPrice)),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ])),
      const SizedBox(height: 8),
      Text(l.emergencyPriceNote, style: Theme.of(context).textTheme.bodySmall),
      SectionTitle(l.yourRequests),
      if (active.isEmpty) EmptyNote(l.noActiveEmergency),
      for (final e in active) _EmergencyCard(e),
      if (past.isNotEmpty) ...[
        SectionTitle(l.earlier),
        for (final e in past) _EmergencyCard(e),
      ],
    ]);
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard(this.e);
  final EmergencyRequest e;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(e.occasion, style: const TextStyle(fontWeight: FontWeight.w700))),
            StatusChip(e.status.tr(l),
                good: e.status == EmergencyStatus.accepted,
                bad: e.status == EmergencyStatus.cancelled || e.status == EmergencyStatus.expired),
          ]),
          const SizedBox(height: 4),
          Text([
            e.type.tr(l),
            formatSlot(e.neededAt),
            areaName(context, e.locality),
            if (e.guests != null) l.guestsCount(e.guests!),
            if (e.maxBudget != null) l.budgetOf(formatInr(e.maxBudget!)),
          ].join(' · ')),
          if (e.status == EmergencyStatus.accepted) ...[
            const SizedBox(height: 8),
            Row(children: [
              if (repo.allProviders.where((p) => p.id == e.providerId).firstOrNull case final p?) ...[
                ProviderAvatar(p, radius: 24),
                const SizedBox(width: 10),
              ],
              Expanded(child: Text(l.isComing(e.providerName ?? '', formatInr(e.price ?? 0)),
                  style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700))),
            ]),
            SupportCallButton(note: e.type == ProviderType.poojari ? l.poojariCallNote : l.chefCallNote),
            if (e.neededAt.isBefore(DateTime.now()))
              e.doneAt != null
                  ? Text(l.functionDoneThanks, style: const TextStyle(color: AppColors.leaf))
                  : Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                        icon: const Icon(Icons.task_alt, size: 18),
                        label: Text(l.markFunctionDone),
                        onPressed: () => runAction(context, () => repo.markFunctionDone(e.id), success: l.functionDoneThanks),
                      ),
                    ),
          ],
          if (e.status == EmergencyStatus.open)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => runAction(context, () => repo.cancelEmergency(e.id), success: l.requestCancelled),
                child: Text(l.cancelRequest),
              ),
            ),
        ]),
      ),
    );
  }
}

class EmergencyForm extends StatefulWidget {
  const EmergencyForm({super.key, required this.type});
  final ProviderType type;
  @override
  State<EmergencyForm> createState() => _EmergencyFormState();
}

class _EmergencyFormState extends State<EmergencyForm> {
  final _form = GlobalKey<FormState>();
  final _occasion = TextEditingController();
  final _guests = TextEditingController();
  final _budget = TextEditingController();
  final _notes = TextEditingController();
  late DateTime _when = DateTime.now().add(const Duration(hours: 4));
  String? _locality;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_occasion, _guests, _budget, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    _locality ??= kadapaLocalities.contains(repo.me?.locality) ? repo.me!.locality : kadapaLocalities.first;
    final isChef = widget.type == ProviderType.chef;
    final window = repo.rules.emergencyWindowHours;
    const gap = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: Text(isChef ? l.urgentChef : l.urgentPoojari)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(
            controller: _occasion,
            decoration: InputDecoration(
                labelText: l.occasionLabel,
                hintText: isChef ? l.occasionHintChef : l.occasionHintPoojari),
            validator: (v) => (v ?? '').trim().isEmpty ? l.occasionRequired : null,
          ),
          gap,
          OutlinedButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text(l.neededAt(formatSlot(_when))),
            onPressed: () async {
              final now = DateTime.now();
              final t = await pickDateTime(context, _when,
                  first: now, last: now.add(Duration(hours: window)), timeHelp: l.neededAtHelp);
              if (t != null) setState(() => _when = t);
            },
          ),
          gap,
          DropdownButtonFormField<String>(
            initialValue: _locality,
            decoration: InputDecoration(labelText: l.areaInKadapa),
            items: [for (final a in kadapaLocalities) DropdownMenuItem(value: a, child: Text(areaName(context, a)))],
            onChanged: (v) => setState(() => _locality = v),
          ),
          if (isChef) ...[
            gap,
            TextFormField(
              controller: _guests,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.guestsLabel),
              validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : l.guestsRequired,
            ),
          ],
          gap,
          TextFormField(
            controller: _budget,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.maxBudgetLabel, prefixText: '₹ '),
            validator: (v) => (v ?? '').isEmpty || (int.tryParse(v!) ?? 0) > 0 ? null : l.budgetInvalid,
          ),
          gap,
          TextFormField(controller: _notes, maxLines: 2, decoration: InputDecoration(labelText: l.notesLabel)),
          const SizedBox(height: 8),
          Text(l.emergencyFormNote, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy
                ? null
                : () async {
                    if (!_form.currentState!.validate()) return;
                    setState(() => _busy = true);
                    final ok = await runAction(
                      context,
                      () => repo.createEmergency(EmergencyDraft(
                        type: widget.type,
                        occasion: _occasion.text.trim(),
                        neededAt: _when,
                        locality: _locality ?? '',
                        guests: int.tryParse(_guests.text),
                        maxBudget: int.tryParse(_budget.text),
                        notes: _notes.text.trim(),
                      )),
                      success: l.emergencySent,
                    );
                    if (!context.mounted) return;
                    setState(() => _busy = false);
                    if (ok) Navigator.of(context).pop();
                  },
            child: Text(_busy ? l.sending : l.sendEmergency),
          ),
        ]),
      ),
    );
  }
}
