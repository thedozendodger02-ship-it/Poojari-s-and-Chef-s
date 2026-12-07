import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/rules.dart';
import '../logic/commission.dart';
import '../logic/location.dart';
import '../main.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'chef_request_screen.dart';
import 'provider_settings_screen.dart';

/// Admins verify providers. The super admin also sets prices, rates and roles.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final pendingCount = repo.allProviders.where((p) => !p.verified).length;
    return DefaultTabController(
      length: 6,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(child: PageTitle(repo.isSuperAdmin ? l.superAdminTitle : l.adminTitle)),
                StatusChip(repo.role.tr(l), good: true),
              ],
            ),
          ),
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: pendingCount == 0 ? l.providersTab : l.providersNew(pendingCount)),
              Tab(text: l.menuTab),
              Tab(text: l.ratesTab),
              Tab(text: l.usersTab),
              Tab(text: l.referralsTab),
              Tab(text: l.earningsTab),
            ],
          ),
          const Expanded(
            child: TabBarView(children: [_Providers(), _Menu(), _Rates(), _Users(), _Referrals(), _Earnings()]),
          ),
        ],
      ),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
        if (repo.requestsForProvidersWithoutApp.isNotEmpty) const _AnswerForNoApp(),
        if (repo.chefInvitesWithoutApp.isNotEmpty) const _QuoteForNoApp(),
        if (list.isEmpty) EmptyNote(l.nobodyWaiting),
        for (final p in list) _ProviderAdminCard(p),
      ],
    );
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
    final info = repo.privateInfo[p.id];
    final reward = repo.allRewards.where((r) => r.providerId == p.id).firstOrNull;
    final referrer = p.addedBy == null ? null : repo.users.where((u) => u.id == p.addedBy).firstOrNull;
    final needsCall = p.addedBy != null && !(info?.callConfirmed ?? false);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Unverified: a big photo to compare with the ID proof.
                if (p.verified) ProviderAvatar(p, radius: 26) else ProviderPhotoHeader(p),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('${p.type.tr(l)} · ${p.city}', style: t.bodySmall),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          StatusChip(p.verified ? l.verified : l.underReview, good: p.verified),
                          if (!p.hasApp) StatusChip(l.noAppChip),
                          if (!p.hasPhoto) StatusChip(l.noPhoto, bad: true),
                          if (needsCall && !p.verified) StatusChip(l.flagNoCall, bad: true),
                        ],
                      ),
                      if (!p.verified && p.hasPhoto && p.idProofPath != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(l.checkPhotoId, style: t.bodySmall),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (p.addedBy != null)
              Text(
                reward != null
                    ? l.addedByLine(referrer?.name ?? '?', formatInr(reward.amount))
                    : l.addedByNoReward(referrer?.name ?? '?'),
                style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            if (info?.phone != null) PhoneButton(info!.phone!, label: l.callProvider),
            _LocationLine(p, info),
            Text('${p.specialities} · ${p.languages}', style: t.bodySmall),
            Text(
              l.daysLine(p.availableDays.isEmpty ? l.notGiven : p.availableDays.map((d) => dayLabel(l, d)).join(', ')),
              style: t.bodySmall,
            ),
            const SizedBox(height: 6),
            Text(
              '${l.priceLine(formatInr(p.baseFee))}'
              '${p.expectedFee != null && p.expectedFee != p.baseFee ? ' · ${l.askedLine(formatInr(p.expectedFee!))}' : ''}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Wrap(
              spacing: 8,
              children: [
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
                TextButton.icon(
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(l.editListingFor),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(p.name, style: t.titleMedium),
                            const SizedBox(height: 12),
                            ...listingSettingsButtons(context, p),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (repo.isSuperAdmin)
                  TextButton.icon(
                    icon: const Icon(Icons.currency_rupee, size: 18),
                    label: Text(l.setPrice),
                    onPressed: () => _setPrice(context, p),
                  ),
              ],
            ),
            Row(
              children: [
                if (!p.verified)
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _approve(context, p, needsCall ? info?.phone : null, needsCall),
                      child: Text(l.approve),
                    ),
                  )
                else
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          runAction(context, () => repo.setVerified(p.id, false), success: l.nowHidden(p.name)),
                      child: Text(l.suspend),
                    ),
                  ),
              ],
            ),
            if (!p.verified && !repo.isSuperAdmin) Text(l.checkPriceFirst, style: t.bodySmall),
          ],
        ),
      ),
    );
  }

  /// Someone else registered this provider: call them before approving.
  Future<void> _approve(BuildContext context, ServiceProvider p, String? phone, bool needsCall) async {
    final repo = RepoScope.of(context);
    final l = context.l;
    if (needsCall) {
      final called = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.callFirstTitle(p.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.callFirstBody),
              if (phone != null) PhoneButton(phone, label: l.callProvider),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.calledAgreed)),
          ],
        ),
      );
      if (called != true || !context.mounted) return;
      if (!await runAction(context, () => repo.confirmProviderCall(p.id))) return;
      if (!context.mounted) return;
    }
    await runAction(context, () => repo.setVerified(p.id, true), success: l.nowLive(p.name));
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
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (p.expectedFee != null) Text(l.theyAsked(formatInr(p.expectedFee!))),
          const SizedBox(height: 12),
          TextField(
            controller: _c,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: p.type == ProviderType.chef ? l.usualPerPlate : l.expectedFee,
              prefixText: '₹ ',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(_c.text)), child: Text(l.save)),
      ],
    );
  }
}

/// Distance from Kadapa, GPS accuracy, map link and warning signs.
class _LocationLine extends StatelessWidget {
  const _LocationLine(this.p, this.info);
  final ServiceProvider p;
  final ProviderPrivate? info;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final loc = info?.location;
    if (loc == null) {
      return Text(
        l.flagNoLocation,
        style: t.bodySmall?.copyWith(color: AppColors.kumkum, fontWeight: FontWeight.w700),
      );
    }
    final km = loc.distanceKm(kadapaCentre);
    // Nearest other listing: many listings from one spot can mean fake entries.
    (ServiceProvider, double)? nearest;
    for (final o in repo.allProviders) {
      final ol = repo.privateInfo[o.id]?.location;
      if (o.id == p.id || ol == null) continue;
      final d = loc.distanceKm(ol) * 1000;
      if (nearest == null || d < nearest.$2) nearest = (o, d);
    }
    final flags = [
      if (loc.mocked) l.flagMocked,
      if (km > farFromKadapaKm) l.flagFar(km.toStringAsFixed(0)),
      if (nearest != null && nearest.$2 < 100) l.flagNear(nearest.$1.name, nearest.$2.round()),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on_outlined, size: 18),
            const SizedBox(width: 4),
            Expanded(child: Text(l.distanceLine(km.toStringAsFixed(1), loc.accuracyM ?? 0), style: t.bodySmall)),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(44, 36)),
              onPressed: () => launchUrl(loc.mapLink, mode: LaunchMode.externalApplication),
              child: Text(l.openMap),
            ),
          ],
        ),
        for (final f in flags)
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.kumkum),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  f,
                  style: t.bodySmall?.copyWith(color: AppColors.kumkum, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Booking requests for providers who do not have the app yet: an admin
/// calls the provider and answers for them.
class _AnswerForNoApp extends StatelessWidget {
  const _AnswerForNoApp();

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final list = repo.requestsForProvidersWithoutApp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${l.answerForNoApp} (${list.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(l.answerForNoAppNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        for (final b in list)
          Card(
            color: AppColors.saffronLight,
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: Colors.black87),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.providerName, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                      '${b.customerName}${b.customerLocality != null ? ' · ${areaName(context, b.customerLocality!)}' : ''}',
                    ),
                    Text('${formatSlot(b.slot)} · ${formatInr(b.price)}'),
                    if (repo.privateInfo[b.providerId]?.phone case final phone?)
                      PhoneButton(phone, label: l.callProvider),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                runAction(context, () => repo.respondToRequest(b.id, false), success: l.declinedMsg),
                            child: Text(l.decline),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => runAction(
                              context,
                              () => repo.respondToRequest(b.id, true),
                              success: l.confirmedCanCall,
                            ),
                            child: Text(l.accept),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Cooking requests sent to chefs who have no app: an admin calls the chef
/// and enters their quote.
class _QuoteForNoApp extends StatelessWidget {
  const _QuoteForNoApp();

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final list = repo.chefInvitesWithoutApp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${l.quoteForNoApp} (${list.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(l.quoteForNoAppNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        for (final i in list)
          if ((repo.chefRequest(i.requestId), repo.provider(i.providerId)) case (final r?, final p?))
            Card(
              color: AppColors.saffronLight,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  p.name,
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${r.functionType} · ${l.platesCount(r.plates)} · ${formatSlot(r.eventAt)} · ${i.status.tr(l)}',
                  style: const TextStyle(color: Colors.black87),
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.black87),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChefQuoteScreen(requestId: r.id, providerId: p.id),
                  ),
                ),
              ),
            ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ------------------------------------------------------------------ menu
/// Menu categories and items (each Satvik / Veg / Non-Veg), and muhurtham days.
class _Menu extends StatefulWidget {
  const _Menu();
  @override
  State<_Menu> createState() => _MenuState();
}

class _MenuState extends State<_Menu> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final q = _q.toLowerCase();
    final today = dayKey(DateTime.now());
    final days = repo.muhurthamDays.where((d) => d.compareTo(today) >= 0).toList()..sort();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.muhurthamDaysTitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(l.muhurthamDaysNote, style: Theme.of(context).textTheme.bodySmall),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final d in days)
              InputChip(
                label: Text(formatDay(DateTime.parse(d))),
                onDeleted: () => runAction(context, () => repo.setMuhurthamDay(DateTime.parse(d), false)),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: Text(l.addDate),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  firstDate: now,
                  lastDate: now.add(const Duration(days: 730)),
                );
                if (d != null && context.mounted) await runAction(context, () => repo.setMuhurthamDay(d, true));
              },
            ),
          ],
        ),
        const Divider(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.create_new_folder_outlined),
                label: Text(l.addCategory),
                onPressed: () => _editCategory(context, const MenuCategory(id: '', nameEn: '')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l.addItem),
                onPressed: repo.menuCategories.isEmpty
                    ? null
                    : () => _editItem(
                        context,
                        MenuItem(id: '', categoryId: repo.menuCategories.first.id, nameEn: '', diet: FoodType.veg),
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(labelText: l.searchItems, prefixIcon: const Icon(Icons.search)),
          onChanged: (v) => setState(() => _q = v.trim()),
        ),
        for (final c in repo.menuCategories) ...[
          SectionTitle(
            c.name,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!c.active) StatusChip(l.hiddenChip, bad: true),
                IconButton(
                  tooltip: l.editCategory,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editCategory(context, c),
                ),
              ],
            ),
          ),
          for (final i in repo.menuItems.where(
            (i) => i.categoryId == c.id && (q.isEmpty || i.nameEn.toLowerCase().contains(q) || i.nameTe.contains(_q)),
          ))
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                i.nameTe.isEmpty ? i.nameEn : '${i.nameEn} · ${i.nameTe}',
                style: TextStyle(decoration: i.active ? null : TextDecoration.lineThrough),
              ),
              subtitle: Text(i.diet.tr(l)),
              trailing: const Icon(Icons.edit_outlined, size: 20),
              onTap: () => _editItem(context, i),
            ),
        ],
      ],
    );
  }

  Future<void> _editCategory(BuildContext context, MenuCategory c) async {
    final repo = RepoScope.read(context);
    final l = context.l;
    final res = await showDialog<MenuCategory>(
      context: context,
      builder: (_) => _MenuDialog(category: c),
    );
    if (res != null && context.mounted) {
      await runAction(context, () => repo.saveMenuCategory(res), success: l.savedShort);
    }
  }

  Future<void> _editItem(BuildContext context, MenuItem i) async {
    final repo = RepoScope.read(context);
    final l = context.l;
    final res = await showDialog<MenuItem>(
      context: context,
      builder: (_) => _MenuDialog(item: i),
    );
    if (res != null && context.mounted) await runAction(context, () => repo.saveMenuItem(res), success: l.savedShort);
  }
}

/// Edits a category ([category]) or an item ([item]).
class _MenuDialog extends StatefulWidget {
  const _MenuDialog({this.category, this.item});
  final MenuCategory? category;
  final MenuItem? item;
  @override
  State<_MenuDialog> createState() => _MenuDialogState();
}

class _MenuDialogState extends State<_MenuDialog> {
  late final _en = TextEditingController(text: widget.item?.nameEn ?? widget.category!.nameEn);
  late final _te = TextEditingController(text: widget.item?.nameTe ?? widget.category!.nameTe);
  late bool _active = widget.item?.active ?? widget.category!.active;
  late FoodType _diet = widget.item?.diet ?? FoodType.veg;
  late String? _cat = widget.item?.categoryId;

  @override
  void dispose() {
    _en.dispose();
    _te.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final isItem = widget.item != null;
    final isNew = (widget.item?.id ?? widget.category!.id).isEmpty;
    return AlertDialog(
      title: Text(isItem ? (isNew ? l.addItem : l.editItem) : (isNew ? l.addCategory : l.editCategory)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _en,
              decoration: InputDecoration(labelText: l.nameEnLabel, helperText: l.nameEnHelp),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _te,
              decoration: InputDecoration(labelText: l.nameTeLabel),
            ),
            if (isItem) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _cat,
              isExpanded: true,
                decoration: InputDecoration(labelText: l.categoryLabel),
                items: [for (final c in repo.menuCategories) DropdownMenuItem(value: c.id, child: Text(c.name))],
                onChanged: (v) => setState(() => _cat = v),
              ),
              const SizedBox(height: 8),
              SegmentedButton<FoodType>(
                segments: [for (final f in FoodType.values) ButtonSegment(value: f, label: Text(f.tr(l)))],
                selected: {_diet},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _diet = s.first),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.activeLabel),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () {
            if (_en.text.trim().isEmpty) return;
            Navigator.pop(
              context,
              isItem
                  ? widget.item!.copyWith(
                      nameEn: _en.text.trim(),
                      nameTe: _te.text.trim(),
                      diet: _diet,
                      categoryId: _cat,
                      active: _active,
                    )
                  : widget.category!.copyWith(nameEn: _en.text.trim(), nameTe: _te.text.trim(), active: _active),
            );
          },
          child: Text(l.save),
        ),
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
  AppRules? _loaded;
  bool _busy = false;

  static const _keys = [
    'poojariCommissionPercent',
    'standardCommissionPercent',
    'minPlateVeg',
    'minPlateNonveg',
    'minPlateSatvik',
    'emergencySurchargePercent',
    'emergencyWindowHours',
    'holdDepositPercent',
    'referralRewardPoojari',
    'referralRewardChef',
  ];

  /// (key, label, unit, help) for each rate.
  static List<(String, String, String, String)> _fields(AppLocalizations l) => [
    ('poojariCommissionPercent', l.rPoojariCommission, '%', l.rPoojariCommissionHelp),
    ('standardCommissionPercent', l.rStandard, '%', l.rStandardHelp),
    ('minPlateVeg', l.rMinVeg, '₹', l.rMinHelp),
    ('minPlateNonveg', l.rMinNonveg, '₹', l.rMinHelp),
    ('minPlateSatvik', l.rMinSatvik, '₹', l.rMinHelp),
    ('emergencySurchargePercent', l.rSurcharge, '%', l.rSurchargeHelp),
    ('emergencyWindowHours', l.rWindow, l.unitHours, l.rWindowHelp),
    ('holdDepositPercent', l.rDeposit, '%', ''),
    ('referralRewardPoojari', l.rRewardPoojari, '₹', l.rRewardHelp),
    ('referralRewardChef', l.rRewardChef, '₹', l.rRewardHelp),
  ];

  int _get(AppRules r, String k) => switch (k) {
    'poojariCommissionPercent' => r.poojariCommissionPercent,
    'standardCommissionPercent' => r.standardCommissionPercent,
    'minPlateVeg' => r.minPlateVeg,
    'minPlateNonveg' => r.minPlateNonveg,
    'minPlateSatvik' => r.minPlateSatvik,
    'emergencySurchargePercent' => r.emergencySurchargePercent,
    'emergencyWindowHours' => r.emergencyWindowHours,
    'referralRewardPoojari' => r.referralRewardPoojari,
    'referralRewardChef' => r.referralRewardChef,
    _ => r.holdDepositPercent,
  };

  void _load(AppRules r) {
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
    final poojari = CommissionSplit.of(price: 5116, commissionPercent: r.poojariCommissionPercent);
    final chef = CommissionSplit.of(price: 300 * 200, commissionPercent: r.standardCommissionPercent);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () => setState(() => _load(repo.rules)), child: Text(l.undoChanges)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          final next = r.copyWith(
                            poojariCommissionPercent: _v('poojariCommissionPercent'),
                            standardCommissionPercent: _v('standardCommissionPercent'),
                            minPlateVeg: _v('minPlateVeg'),
                            minPlateNonveg: _v('minPlateNonveg'),
                            minPlateSatvik: _v('minPlateSatvik'),
                            emergencySurchargePercent: _v('emergencySurchargePercent'),
                            emergencyWindowHours: _v('emergencyWindowHours'),
                            holdDepositPercent: _v('holdDepositPercent'),
                            referralRewardPoojari: _v('referralRewardPoojari'),
                            referralRewardChef: _v('referralRewardChef'),
                          );
                          final ok = await runAction(context, () => repo.updateRules(next), success: l.ratesSaved);
                          if (!mounted) return;
                          setState(() {
                            _busy = false;
                            if (ok) _load(repo.rules);
                          });
                        },
                  child: Text(l.saveRates),
                ),
              ),
            ],
          ),
        SectionTitle(l.whatTheseMean),
        Text(
          l.samplePoojari(
            formatInr(poojari.total),
            formatInr(poojari.platformCommission),
            formatInr(poojari.providerPayout),
          ),
        ),
        const SizedBox(height: 4),
        Text(l.sampleChef(formatInr(chef.total), formatInr(chef.platformCommission), formatInr(chef.providerPayout))),
      ],
    );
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
    final list = repo.users
        .where((u) => q.isEmpty || u.name.toLowerCase().contains(q) || (u.phone ?? '').contains(q))
        .toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
            subtitle: Text(
              [u.phone, if (u.locality != null) areaName(context, u.locality!)].whereType<String>().join(' · '),
            ),
            trailing: repo.isSuperAdmin && u.id != repo.me?.id
                ? DropdownButton<UserRole>(
                    value: u.role,
                    items: [for (final r in UserRole.values) DropdownMenuItem(value: r, child: Text(r.tr(l)))],
                    onChanged: (r) {
                      if (r != null) {
                        runAction(context, () => repo.setRole(u.id, r), success: l.nowRole(u.name, r.tr(l)));
                      }
                    },
                  )
                : StatusChip(u.role.tr(l), good: u.role.isAdmin),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------ referrals
/// Rewards for registering providers. Earned after the provider's first
/// booking; the super admin sends the money by UPI and marks it paid.
class _Referrals extends StatelessWidget {
  const _Referrals();

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final list = [...repo.allRewards]
      ..sort((a, b) {
        int rank(ReferralStatus s) => switch (s) {
          ReferralStatus.earned => 0,
          ReferralStatus.pending => 1,
          ReferralStatus.paid => 2,
          ReferralStatus.cancelled => 3,
        };
        return rank(a.status).compareTo(rank(b.status));
      });
    int sum(ReferralStatus s) => list.where((r) => r.status == s).fold(0, (a, r) => a + r.amount);

    Widget kpi(String value, String label) => Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                child: Text(value, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
              Text(label, style: t.bodySmall),
            ],
          ),
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            kpi(formatInr(sum(ReferralStatus.earned)), l.toPay),
            const SizedBox(width: 8),
            kpi(formatInr(sum(ReferralStatus.paid)), l.paidTotal),
            const SizedBox(width: 8),
            kpi('${list.where((r) => r.status == ReferralStatus.pending).length}', l.waitingCount),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty) EmptyNote(l.noReferrals),
        for (final r in list) _RewardCard(r),
      ],
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard(this.r);
  final ReferralReward r;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final p = repo.allProviders.where((x) => x.id == r.providerId).firstOrNull;
    final who = repo.users.where((u) => u.id == r.referrerId).firstOrNull;
    final canAct = repo.isSuperAdmin && (r.status == ReferralStatus.earned || r.status == ReferralStatus.pending);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (p != null) ...[ProviderAvatar(p, radius: 20), const SizedBox(width: 10)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p?.name ?? '—', style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(l.rewardFor(who?.name ?? '?'), style: t.bodySmall),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatInr(r.amount), style: const TextStyle(fontWeight: FontWeight.w800)),
                    StatusChip(
                      r.status.tr(l),
                      good: r.status == ReferralStatus.paid,
                      bad: r.status == ReferralStatus.earned,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [who?.phone, who?.upiId == null ? l.noUpi : 'UPI ${who!.upiId}'].whereType<String>().join(' · '),
              style: t.bodySmall,
            ),
            if (r.note.isNotEmpty) Text(r.note, style: t.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            if (canAct)
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () async {
                      final note = await _askNote(context, l.cancelReward, l.cancelReasonLabel);
                      if (note != null && context.mounted) {
                        await runAction(context, () => repo.cancelReferral(r.id, note), success: l.rewardCancelled);
                      }
                    },
                    child: Text(l.cancelReward),
                  ),
                  if (r.status == ReferralStatus.earned)
                    FilledButton(
                      // the theme's full-width size cannot be used inside a Row
                      style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                      onPressed: () async {
                        final note = await _askNote(context, l.markPaid, l.paidNoteLabel);
                        if (note != null && context.mounted) {
                          await runAction(context, () => repo.markReferralPaid(r.id, note), success: l.markedPaid);
                        }
                      },
                      child: Text(l.markPaid),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<String?> _askNote(BuildContext context, String title, String label) => showDialog<String>(
    context: context,
    builder: (_) => _NoteDialog(title: title, label: label),
  );
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.title, required this.label});
  final String title;
  final String label;
  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _c,
      autofocus: true,
      decoration: InputDecoration(labelText: widget.label),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l.cancel)),
      FilledButton(onPressed: () => Navigator.pop(context, _c.text.trim()), child: Text(context.l.save)),
    ],
  );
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              child: Text(value, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Text(label, style: t.bodySmall),
          ],
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.9,
          children: [
            kpi(formatInr(sum(list)), l.totalCommission),
            kpi(formatInr(bySource[EarningSource.chef]!), l.fromChefs),
            kpi(formatInr(bySource[EarningSource.standard]!), l.fromNormal),
            kpi(formatInr(bySource[EarningSource.emergency]!), l.fromEmergencies),
            kpi(formatInr(bySource[EarningSource.auction]!), l.fromBidding),
          ],
        ),
        SectionTitle(l.bookingsHeading),
        if (list.isEmpty) EmptyNote(l.noEarnings),
        for (final e in list)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(e.providerName),
            subtitle: Text(
              l.earningLine(
                switch (e.source) {
                  EarningSource.auction => l.srcBidding,
                  EarningSource.emergency => l.srcEmergency,
                  EarningSource.standard => l.srcNormal,
                  EarningSource.chef => l.srcChef,
                },
                formatInr(e.baseFee),
                formatInr(e.total),
                formatInr(e.providerPayout),
              ),
            ),
            trailing: Text(
              '+${formatInr(e.platformCommission)}',
              style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700),
            ),
          ),
        if (repo.isDemo) Text(l.sampleData, style: t.bodySmall),
      ],
    );
  }
}
