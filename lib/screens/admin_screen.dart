import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/auction_rules.dart';
import '../logic/commission.dart';
import '../main.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Admins verify providers. The super admin also sets prices, rates and roles.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final pendingCount = repo.allProviders.where((p) => !p.verified).length;
    return DefaultTabController(
      length: 4,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(children: [
            Expanded(child: PageTitle(repo.isSuperAdmin ? l.superAdminTitle : l.adminTitle)),
            StatusChip(repo.role.tr(l), good: true),
          ]),
        ),
        TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
          Tab(text: pendingCount == 0 ? l.providersTab : l.providersNew(pendingCount)),
          Tab(text: l.ratesTab),
          Tab(text: l.usersTab),
          Tab(text: l.earningsTab),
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
    final l = context.l;
    final list = repo.allProviders.where((p) => !_pendingOnly || !p.verified).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: true, label: Text(l.waitingReview)),
          ButtonSegment(value: false, label: Text(l.allProviders)),
        ],
        selected: {_pendingOnly},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _pendingOnly = s.first),
      ),
      const SizedBox(height: 12),
      if (list.isEmpty) EmptyNote(l.nobodyWaiting),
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
    final l = context.l;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Unverified: a big photo to compare with the ID proof.
            if (p.verified) ProviderAvatar(p, radius: 26) else ProviderPhotoHeader(p),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('${p.type.tr(l)} · ${p.city}', style: t.bodySmall),
              const SizedBox(height: 4),
              StatusChip(p.verified ? l.verified : l.underReview, good: p.verified),
              if (!p.hasPhoto) ...[const SizedBox(height: 4), StatusChip(l.noPhoto, bad: true)],
              if (!p.verified && p.hasPhoto && p.idProofPath != null)
                Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.checkPhotoId, style: t.bodySmall)),
            ])),
          ]),
          const SizedBox(height: 8),
          Text('${p.specialities} · ${p.languages}', style: t.bodySmall),
          Text(l.daysLine(p.availableDays.isEmpty ? l.notGiven : p.availableDays.map((d) => dayLabel(l, d)).join(', ')), style: t.bodySmall),
          const SizedBox(height: 6),
          Text('${l.priceLine(formatInr(p.baseFee))}'
              '${p.expectedFee != null && p.expectedFee != p.baseFee ? ' · ${l.askedLine(formatInr(p.expectedFee!))}' : ''}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Wrap(spacing: 8, children: [
            TextButton.icon(
              icon: const Icon(Icons.badge_outlined, size: 18),
              label: Text(p.idProofPath == null ? l.noId : l.viewId),
              onPressed: p.idProofPath == null
                  ? null
                  : () async {
                      final link = await repo.idProofLink(p.id);
                      if (!context.mounted) return;
                      if (link == null) {
                        showMessage(context, repo.isDemo ? l.demoFile(p.idProofPath!) : l.couldNotOpenFile);
                      } else {
                        await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
                      }
                    },
            ),
            if (repo.isSuperAdmin)
              TextButton.icon(
                icon: const Icon(Icons.currency_rupee, size: 18),
                label: Text(l.setPrice),
                onPressed: () => _setPrice(context, p),
              ),
          ]),
          Row(children: [
            if (!p.verified)
              Expanded(child: FilledButton(
                onPressed: () => runAction(context, () => repo.setVerified(p.id, true), success: l.nowLive(p.name)),
                child: Text(l.approve),
              ))
            else
              Expanded(child: OutlinedButton(
                onPressed: () => runAction(context, () => repo.setVerified(p.id, false), success: l.nowHidden(p.name)),
                child: Text(l.suspend),
              )),
          ]),
          if (!p.verified && !repo.isSuperAdmin)
            Text(l.checkPriceFirst, style: t.bodySmall),
        ]),
      ),
    );
  }

  Future<void> _setPrice(BuildContext context, ServiceProvider p) async {
    final repo = RepoScope.of(context);
    final fee = await showDialog<int>(context: context, builder: (_) => _PriceDialog(p));
    if (fee != null && context.mounted) {
      await runAction(context, () => repo.setBaseFee(p.id, fee), success: context.l.priceSet(formatInr(fee)));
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
    final l = context.l;
    return AlertDialog(
      title: Text(l.priceFor(p.name)),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (p.expectedFee != null) Text(l.theyAsked(formatInr(p.expectedFee!))),
        const SizedBox(height: 12),
        TextField(
          controller: _c,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
              labelText: p.type == ProviderType.chef ? l.pricePer50 : l.priceLabel, prefixText: '₹ '),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(_c.text)), child: Text(l.save)),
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

  static const _keys = [
    'platformSharePercent', 'standardCommissionPercent', 'emergencySurchargePercent', 'emergencyWindowHours',
    'demandThreshold', 'minRaise', 'maxMultipleOfCurrent', 'holdDepositPercent',
  ];

  /// (key, label, unit, help) for each rate.
  static List<(String, String, String, String)> _fields(AppLocalizations l) => [
        ('platformSharePercent', l.rShare, '%', l.rShareHelp),
        ('standardCommissionPercent', l.rStandard, '%', l.rStandardHelp),
        ('emergencySurchargePercent', l.rSurcharge, '%', l.rSurchargeHelp),
        ('emergencyWindowHours', l.rWindow, l.unitHours, l.rWindowHelp),
        ('demandThreshold', l.rThreshold, l.unitRequests, l.rThresholdHelp),
        ('minRaise', l.rMinRaise, '₹', ''),
        ('maxMultipleOfCurrent', l.rMaxMultiple, l.unitTimesCurrent, l.rMaxMultipleHelp),
        ('holdDepositPercent', l.rDeposit, '%', ''),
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
    for (final k in _keys) {
      (_c[k] ??= TextEditingController()).text = '${_get(r, k)}';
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
    final l = context.l;
    final edit = repo.isSuperAdmin;
    final r = repo.rules;
    final sample = CommissionSplit.calculate(baseFee: 5100, winningBid: 8100, platformShare: r.platformSharePercent / 100);
    final emergency = CommissionSplit.emergency(baseFee: 5100, surchargePercent: r.emergencySurchargePercent,
        platformShare: r.platformSharePercent / 100);
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (!edit) EmptyNote(l.onlySuperRates),
      for (final f in _fields(l)) ...[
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
            onPressed: () => setState(() => _load(repo.rules)), child: Text(l.undoChanges))),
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
                    final ok = await runAction(context, () => repo.updateRules(next), success: l.ratesSaved);
                    if (!mounted) return;
                    setState(() {
                      _busy = false;
                      if (ok) _load(repo.rules);
                    });
                  },
            child: Text(l.saveRates),
          )),
        ]),
      SectionTitle(l.whatTheseMean),
      Text(l.sampleBidding(formatInr(sample.baseFee), formatInr(sample.total),
          formatInr(sample.platformCommission), formatInr(sample.providerPayout))),
      const SizedBox(height: 4),
      Text(l.sampleEmergency(formatInr(emergency.baseFee), formatInr(emergency.total),
          formatInr(emergency.platformCommission), formatInr(emergency.providerPayout))),
      const SizedBox(height: 4),
      Text(l.sampleNormal(formatInr(5100),
          formatInr(CommissionSplit.standard(price: 5100, commissionPercent: r.standardCommissionPercent).platformCommission))),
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
    final l = context.l;
    final q = _q.toLowerCase();
    final list = repo.users.where((u) => q.isEmpty || u.name.toLowerCase().contains(q) || (u.phone ?? '').contains(q)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(
        decoration: InputDecoration(labelText: l.searchUsers, prefixIcon: const Icon(Icons.search)),
        onChanged: (v) => setState(() => _q = v.trim()),
      ),
      if (!repo.isSuperAdmin) EmptyNote(l.onlySuperRoles),
      const SizedBox(height: 8),
      for (final u in list)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(u.name.isEmpty ? l.noNameYet : u.name),
          subtitle: Text([u.phone, if (u.locality != null) areaName(context, u.locality!)].whereType<String>().join(' · ')),
          trailing: repo.isSuperAdmin && u.id != repo.me?.id
              ? DropdownButton<UserRole>(
                  value: u.role,
                  items: [for (final r in UserRole.values) DropdownMenuItem(value: r, child: Text(r.tr(l)))],
                  onChanged: (r) {
                    if (r != null) runAction(context, () => repo.setRole(u.id, r), success: l.nowRole(u.name, r.tr(l)));
                  },
                )
              : StatusChip(u.role.tr(l), good: u.role.isAdmin),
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
    final l = context.l;
    final list = repo.earnings;
    int sum(Iterable<EarningEntry> xs) => xs.fold(0, (s, e) => s + e.platformCommission);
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
          kpi(formatInr(sum(list)), l.totalCommission),
          kpi(formatInr(bySource[EarningSource.auction]!), l.fromBidding),
          kpi(formatInr(bySource[EarningSource.emergency]!), l.fromEmergencies),
          kpi(formatInr(bySource[EarningSource.standard]!), l.fromNormal),
        ],
      ),
      SectionTitle(l.bookingsHeading),
      if (list.isEmpty) EmptyNote(l.noEarnings),
      for (final e in list)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(e.providerName),
          subtitle: Text(l.earningLine(switch (e.source) {
            EarningSource.auction => l.srcBidding,
            EarningSource.emergency => l.srcEmergency,
            EarningSource.standard => l.srcNormal,
          }, formatInr(e.baseFee), formatInr(e.total), formatInr(e.providerPayout))),
          trailing: Text('+${formatInr(e.platformCommission)}',
              style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700)),
        ),
      if (repo.isDemo) Text(l.sampleData, style: t.bodySmall),
    ]);
  }
}
