import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../logic/auction_rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// For sudden needs: post once, every available provider of that type sees
/// it, the first to accept gets the booking at base fee + emergency surcharge.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final ready = repo.emergencyReady;
    final mine = repo.myEmergencies;
    final active = mine.where((e) => e.status == EmergencyStatus.open || e.status == EmergencyStatus.accepted).toList();
    final past = mine.where((e) => !active.contains(e)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      PageTitle('Emergency booking',
          subtitle: 'Need a poojari or chef within ${repo.rules.emergencyWindowHours} hours? '
              'Available providers see your request at once.'),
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
                    Text('Urgent ${t.label.toLowerCase()}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(
                      ready[t] == null
                          ? 'None available right now'
                          : '${ready[t]!.ready} ready now · from ${formatInr(ready[t]!.fromPrice)}',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ])),
      const SizedBox(height: 8),
      Text('Emergency price = provider\'s fee + ${repo.rules.emergencySurchargePercent}%. '
          'You can set a maximum budget.', style: Theme.of(context).textTheme.bodySmall),
      SectionTitle('Your requests'),
      if (active.isEmpty) const EmptyNote('No active emergency requests.'),
      for (final e in active) _EmergencyCard(e),
      if (past.isNotEmpty) ...[
        const SectionTitle('Earlier'),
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
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(e.occasion, style: const TextStyle(fontWeight: FontWeight.w700))),
            StatusChip(e.status.label,
                good: e.status == EmergencyStatus.accepted,
                bad: e.status == EmergencyStatus.cancelled || e.status == EmergencyStatus.expired),
          ]),
          const SizedBox(height: 4),
          Text('${e.type.label} · ${formatSlot(e.neededAt)} · ${e.locality}'
              '${e.guests != null ? ' · ${e.guests} guests' : ''}'
              '${e.maxBudget != null ? ' · budget ${formatInr(e.maxBudget!)}' : ''}'),
          if (e.status == EmergencyStatus.accepted) ...[
            const SizedBox(height: 8),
            Text('${e.providerName} is coming · ${formatInr(e.price ?? 0)}',
                style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700)),
            if (e.providerPhone != null) PhoneButton(e.providerPhone!, label: 'Call'),
          ],
          if (e.status == EmergencyStatus.open)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => runAction(context, () => repo.cancelEmergency(e.id), success: 'Request cancelled.'),
                child: const Text('Cancel request'),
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
    _locality ??= kadapaLocalities.contains(repo.me?.locality) ? repo.me!.locality : kadapaLocalities.first;
    final isChef = widget.type == ProviderType.chef;
    final window = repo.rules.emergencyWindowHours;
    const gap = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: Text('Urgent ${widget.type.label.toLowerCase()}')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(
            controller: _occasion,
            decoration: InputDecoration(
                labelText: 'What is the occasion?',
                hintText: isChef ? 'Caterer cancelled for engagement lunch' : 'Shanti puja, griha pravesham'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Tell providers what it is for.' : null,
          ),
          gap,
          OutlinedButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text('Needed at ${formatSlot(_when)}'),
            onPressed: () async {
              final now = DateTime.now();
              final t = await pickDateTime(context, _when,
                  first: now, last: now.add(Duration(hours: window)), timeHelp: 'Needed at');
              if (t != null) setState(() => _when = t);
            },
          ),
          gap,
          DropdownButtonFormField<String>(
            initialValue: _locality,
            decoration: const InputDecoration(labelText: 'Area in Kadapa'),
            items: [for (final l in kadapaLocalities) DropdownMenuItem(value: l, child: Text(l))],
            onChanged: (v) => setState(() => _locality = v),
          ),
          if (isChef) ...[
            gap,
            TextFormField(
              controller: _guests,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Number of guests'),
              validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Enter the number of guests.',
            ),
          ],
          gap,
          TextFormField(
            controller: _budget,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Maximum budget (optional)', prefixText: '₹ '),
            validator: (v) => (v ?? '').isEmpty || (int.tryParse(v!) ?? 0) > 0 ? null : 'Enter an amount or leave empty.',
          ),
          gap,
          TextFormField(controller: _notes, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes (optional)')),
          const SizedBox(height: 8),
          Text('Price is the provider\'s fee + ${repo.rules.emergencySurchargePercent}% emergency charge. '
              'Only providers within your budget can accept.', style: Theme.of(context).textTheme.bodySmall),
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
                      success: 'Request sent to available providers.',
                    );
                    if (!context.mounted) return;
                    setState(() => _busy = false);
                    if (ok) Navigator.of(context).pop();
                  },
            child: Text(_busy ? 'Sending…' : 'Send emergency request'),
          ),
        ]),
      ),
    );
  }
}
