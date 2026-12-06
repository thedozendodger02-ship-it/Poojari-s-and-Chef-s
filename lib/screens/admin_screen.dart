import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/auction_rules.dart';
import '../logic/commission.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Admins verify providers. The super admin also sets prices, rates and roles.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final pendingCount = repo.allProviders.where((p) => !p.verified).length;
    return DefaultTabController(
      length: 4,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(children: [
            Expanded(child: PageTitle(repo.isSuperAdmin ? 'Super admin' : 'Admin')),
            StatusChip(repo.role.label, good: true),
          ]),
        ),
        TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
          Tab(text: pendingCount == 0 ? 'Providers' : 'Providers ($pendingCount new)'),
          const Tab(text: 'Rates & rules'),
          const Tab(text: 'Users'),
          const Tab(text: 'Earnings'),
        ]),
        const Expanded(child: TabBarView(children: [_Providers(), _Rates(), _Users(), _Earnings()])),
      ]),
    );
  }
}

// ------------------------------------------------------------------ providers
class _Providers extends StatefulWidget {
  const _Providers();
  @override
  State<_Providers> createState() => _ProvidersState();
}

class _ProvidersState extends State<_Providers> {
  bool _pendingOnly = true;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final list = repo.allProviders.where((p) => !_pendingOnly || !p.verified).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Waiting for review')),
          ButtonSegment(value: false, label: Text('All providers')),
        ],
        selected: {_pendingOnly},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _pendingOnly = s.first),
      ),
      const SizedBox(height: 12),
      if (list.isEmpty) const EmptyNote('Nobody is waiting for review.'),
      for (final p in list) _ProviderAdminCard(p),
    ]);
  }
}

class _ProviderAdminCard extends StatelessWidget {
  const _ProviderAdminCard(this.p);
  final ServiceProvider p;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final t = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            ProviderAvatar(p, radius: 22),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('${p.type.label} · ${p.city}', style: t.bodySmall),
            ])),
            StatusChip(p.verified ? 'Verified' : 'Under review', good: p.verified),
          ]),
          const SizedBox(height: 8),
          Text('${p.specialities} · ${p.languages}', style: t.bodySmall),
          Text('Days: ${p.availableDays.isEmpty ? 'not given' : p.availableDays.join(', ')}', style: t.bodySmall),
          const SizedBox(height: 6),
          Text('Price ${formatInr(p.baseFee)}'
              '${p.expectedFee != null && p.expectedFee != p.baseFee ? ' · asked ${formatInr(p.expectedFee!)}' : ''}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Wrap(spacing: 8, children: [
            TextButton.icon(
              icon: const Icon(Icons.badge_outlined, size: 18),
              label: Text(p.idProofPath == null ? 'No ID proof' : 'View ID proof'),
              onPressed: p.idProofPath == null
                  ? null
                  : () async {
                      final link = await repo.idProofLink(p.id);
                      if (!context.mounted) return;
                      if (link == null) {
                        showMessage(context, repo.isDemo ? 'Demo mode: ${p.idProofPath}' : 'Could not open the file.');
                      } else {
                        await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
                      }
                    },
            ),
            if (repo.isSuperAdmin)
              TextButton.icon(
                icon: const Icon(Icons.currency_rupee, size: 18),
                label: const Text('Set price'),
                onPressed: () => _setPrice(context, p),
              ),
          ]),
          Row(children: [
            if (!p.verified)
              Expanded(child: FilledButton(
                onPressed: () => runAction(context, () => repo.setVerified(p.id, true), success: '${p.name} is now live.'),
                child: const Text('Approve'),
              ))
            else
              Expanded(child: OutlinedButton(
                onPressed: () => runAction(context, () => repo.setVerified(p.id, false), success: '${p.name} is hidden.'),
                child: const Text('Suspend'),
              )),
          ]),
          if (!p.verified && !repo.isSuperAdmin)
            Text('Check the price with the super admin before approving.', style: t.bodySmall),
        ]),
      ),
    );
  }

  Future<void> _setPrice(BuildContext context, ServiceProvider p) async {
    final repo = RepoScope.of(context);
    final fee = await showDialog<int>(context: context, builder: (_) => _PriceDialog(p));
    if (fee != null && context.mounted) {
      await runAction(context, () => repo.setBaseFee(p.id, fee), success: 'Price set to ${formatInr(fee)}.');
    }
  }
}

class _PriceDialog extends StatefulWidget {
  const _PriceDialog(this.p);
  final ServiceProvider p;
  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _c = TextEditingController(text: '${widget.p.baseFee}');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return AlertDialog(
      title: Text('Price for ${p.name}'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (p.expectedFee != null) Text('They asked for ${formatInr(p.expectedFee!)}.'),
        const SizedBox(height: 12),
        TextField(
          controller: _c,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
              labelText: p.type == ProviderType.chef ? 'Price per 50 guests' : 'Price', prefixText: '₹ '),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(_c.text)), child: const Text('Save')),
      ],
    );
  }
}

// ------------------------------------------------------------------ rates
class _Rates extends StatefulWidget {
  const _Rates();
  @override
  State<_Rates> createState() => _RatesState();
}

class _RatesState extends State<_Rates> {
  final _c = <String, TextEditingController>{};
  AuctionRules? _loaded;
  bool _busy = false;

  static const _fields = [
    ('platformSharePercent', 'Your share of the extra over base fee', '%', 'Bids and emergency surcharge. 50 = half.'),
    ('standardCommissionPercent', 'Commission on normal bookings', '%', '0 = normal bookings are free.'),
    ('emergencySurchargePercent', 'Emergency surcharge', '%', 'Added to the provider\'s fee for urgent bookings.'),
    ('emergencyWindowHours', 'Emergency window', 'hours', 'How soon a booking counts as an emergency.'),
    ('demandThreshold', 'Requests that open bidding', 'requests', 'For the same provider, date and time.'),
    ('minRaise', 'Minimum bid raise', '₹', ''),
    ('maxMultipleOfCurrent', 'Reject bids above', '× current', 'Catches typos such as an extra zero.'),
    ('holdDepositPercent', 'Deposit to hold a slot', '%', ''),
  ];

  int _get(AuctionRules r, String k) => switch (k) {
        'platformSharePercent' => r.platformSharePercent,
        'standardCommissionPercent' => r.standardCommissionPercent,
        'emergencySurchargePercent' => r.emergencySurchargePercent,
        'emergencyWindowHours' => r.emergencyWindowHours,
        'demandThreshold' => r.demandThreshold,
        'minRaise' => r.minRaise,
        'maxMultipleOfCurrent' => r.maxMultipleOfCurrent,
        _ => r.holdDepositPercent,
      };

  void _load(AuctionRules r) {
    _loaded = r;
    for (final f in _fields) {
      (_c[f.$1] ??= TextEditingController()).text = '${_get(r, f.$1)}';
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  int _v(String k) => int.tryParse(_c[k]!.text) ?? -1;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    if (_loaded == null) _load(repo.rules);
    final edit = repo.isSuperAdmin;
    final r = repo.rules;
    final sample = CommissionSplit.calculate(baseFee: 5100, winningBid: 8100, platformShare: r.platformSharePercent / 100);
    final emergency = CommissionSplit.emergency(baseFee: 5100, surchargePercent: r.emergencySurchargePercent,
        platformShare: r.platformSharePercent / 100);
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (!edit) const EmptyNote('Only the super admin can change these.'),
      for (final f in _fields) ...[
        TextField(
          controller: _c[f.$1],
          enabled: edit,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: f.$2, suffixText: f.$3, helperText: f.$4.isEmpty ? null : f.$4),
        ),
        const SizedBox(height: 12),
      ],
      if (edit)
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => setState(() => _load(repo.rules)), child: const Text('Undo changes'))),
          const SizedBox(width: 8),
          Expanded(child: FilledButton(
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    final next = r.copyWith(
                      platformSharePercent: _v('platformSharePercent'),
                      standardCommissionPercent: _v('standardCommissionPercent'),
                      emergencySurchargePercent: _v('emergencySurchargePercent'),
                      emergencyWindowHours: _v('emergencyWindowHours'),
                      demandThreshold: _v('demandThreshold'),
                      minRaise: _v('minRaise'),
                      maxMultipleOfCurrent: _v('maxMultipleOfCurrent'),
                      holdDepositPercent: _v('holdDepositPercent'),
                    );
                    final ok = await runAction(context, () => repo.updateRules(next), success: 'Rates saved. They apply from now on.');
                    if (!mounted) return;
                    setState(() {
                      _busy = false;
                      if (ok) _load(repo.rules);
                    });
                  },
            child: const Text('Save rates'),
          )),
        ]),
      const SectionTitle('What these mean today'),
      Text('Bidding: base ${formatInr(sample.baseFee)}, won at ${formatInr(sample.total)} → '
          'you ${formatInr(sample.platformCommission)}, provider ${formatInr(sample.providerPayout)}.'),
      const SizedBox(height: 4),
      Text('Emergency: base ${formatInr(emergency.baseFee)} → family pays ${formatInr(emergency.total)}, '
          'you ${formatInr(emergency.platformCommission)}, provider ${formatInr(emergency.providerPayout)}.'),
      const SizedBox(height: 4),
      Text('Normal booking of ${formatInr(5100)} → you '
          '${formatInr(CommissionSplit.standard(price: 5100, commissionPercent: r.standardCommissionPercent).platformCommission)}.'),
    ]);
  }
}

// ------------------------------------------------------------------ users
class _Users extends StatefulWidget {
  const _Users();
  @override
  State<_Users> createState() => _UsersState();
}

class _UsersState extends State<_Users> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final q = _q.toLowerCase();
    final list = repo.users.where((u) => q.isEmpty || u.name.toLowerCase().contains(q) || (u.phone ?? '').contains(q)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(
        decoration: const InputDecoration(labelText: 'Search name or phone', prefixIcon: Icon(Icons.search)),
        onChanged: (v) => setState(() => _q = v.trim()),
      ),
      if (!repo.isSuperAdmin) const EmptyNote('Only the super admin can change roles.'),
      const SizedBox(height: 8),
      for (final u in list)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(u.name.isEmpty ? '(no name yet)' : u.name),
          subtitle: Text([u.phone, u.locality].whereType<String>().join(' · ')),
          trailing: repo.isSuperAdmin && u.id != repo.me?.id
              ? DropdownButton<UserRole>(
                  value: u.role,
                  items: [for (final r in UserRole.values) DropdownMenuItem(value: r, child: Text(r.label))],
                  onChanged: (r) {
                    if (r != null) runAction(context, () => repo.setRole(u.id, r), success: '${u.name} is now ${r.label}.');
                  },
                )
              : StatusChip(u.role.label, good: u.role.isAdmin),
        ),
    ]);
  }
}

// ------------------------------------------------------------------ earnings
class _Earnings extends StatelessWidget {
  const _Earnings();

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final t = Theme.of(context).textTheme;
    final list = repo.earnings;
    int sum(Iterable<EarningEntry> l) => l.fold(0, (s, e) => s + e.platformCommission);
    final bySource = {for (final s in EarningSource.values) s: sum(list.where((e) => e.source == s))};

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

    return ListView(padding: const EdgeInsets.all(16), children: [
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1.9,
        children: [
          kpi(formatInr(sum(list)), 'Total commission'),
          kpi(formatInr(bySource[EarningSource.auction]!), 'From bidding'),
          kpi(formatInr(bySource[EarningSource.emergency]!), 'From emergencies'),
          kpi(formatInr(bySource[EarningSource.standard]!), 'From normal bookings'),
        ],
      ),
      const SectionTitle('Bookings'),
      if (list.isEmpty) const EmptyNote('No earnings yet.'),
      for (final e in list)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(e.providerName),
          subtitle: Text('${switch (e.source) {
            EarningSource.auction => 'Bidding',
            EarningSource.emergency => 'Emergency',
            EarningSource.standard => 'Normal',
          }} · base ${formatInr(e.baseFee)} · paid ${formatInr(e.total)} · provider ${formatInr(e.providerPayout)}'),
          trailing: Text('+${formatInr(e.platformCommission)}',
              style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700)),
        ),
      if (repo.isDemo) Text('Sample data.', style: t.bodySmall),
    ]);
  }
}
