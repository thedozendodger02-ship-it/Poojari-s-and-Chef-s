import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../data/booking_repository.dart';
import '../l10n/l10n.dart';
import '../logic/commission.dart';
import '../logic/rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

// ============================================================ family: new request
/// Book a Chef in four steps: food type, menu, details, chefs. Only the
/// chefs the family selects are asked to quote.
class ChefRequestScreen extends StatefulWidget {
  const ChefRequestScreen({
    super.key,
    this.eventAt,
    this.locality,
    this.functionType,
    this.fromBookingId,
    this.preferredChefId,
  });

  /// Prefilled after a poojari booking ("Need a cook for this function?").
  final DateTime? eventAt;
  final String? locality;
  final String? functionType;
  final String? fromBookingId;

  /// Opened from a chef's page: that chef is ticked if they match.
  final String? preferredChefId;

  @override
  State<ChefRequestScreen> createState() => _ChefRequestScreenState();
}

class _ChefRequestScreenState extends State<ChefRequestScreen> {
  int _step = 0;
  FoodType? _food;
  final Set<String> _items = {};
  final List<String> _custom = [];
  String _query = '';
  final _search = TextEditingController();
  final _customC = TextEditingController();
  final _plates = TextEditingController();
  late final _function = TextEditingController(text: widget.functionType ?? '');
  final _notes = TextEditingController();
  late DateTime _when = widget.eventAt ?? _defaultWhen();
  String? _locality;
  bool _madi = true;
  bool _naivedyam = true;
  int _deadline = 24;
  List<ChefMatch>? _matches;
  final Set<String> _chefs = {};
  bool _busy = false;
  String? _error;

  static DateTime _defaultWhen() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + 7, 12);
  }

  @override
  void initState() {
    super.initState();
    // Part 4: after a pooja, start with Pure Satvik food.
    if (widget.fromBookingId != null || widget.eventAt != null) _food = FoodType.satvik;
  }

  @override
  void dispose() {
    for (final c in [_search, _customC, _plates, _function, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  ChefRequestDraft _draft({List<String>? chefs}) => ChefRequestDraft(
        foodType: _food!,
        plates: int.tryParse(_plates.text) ?? 0,
        functionType: _function.text.trim(),
        eventAt: _when,
        locality: _locality ?? '',
        notes: _notes.text.trim(),
        madi: _food == FoodType.satvik && _madi,
        naivedyamFirst: _food == FoodType.satvik && _naivedyam,
        deadlineHours: _deadline,
        itemIds: _items.toList(),
        customItems: _custom,
        chefIds: chefs ?? _chefs.toList(),
        fromBookingId: widget.fromBookingId,
      );

  Future<void> _next() async {
    final repo = RepoScope.read(context);
    final l = context.l;
    setState(() => _error = null);
    switch (_step) {
      case 0:
        if (_food == null) return;
      case 1:
        if (_items.isEmpty && _custom.isEmpty) {
          setState(() => _error = l.noneSelected);
          return;
        }
      case 2:
        // Same checks as the server, except the chefs (chosen next).
        final problem = chefRequestProblem(_draft(chefs: ['-']), DateTime.now(), repo.menuItems);
        if (problem != null) {
          setState(() => _error = localizeMessage(l, problem));
          return;
        }
        setState(() {
          _step = 3;
          _matches = null;
        });
        final m = await repo.matchingChefs(_food!, _draft().plates, _when, _items.toList());
        if (!mounted) return;
        setState(() {
          _matches = m;
          _chefs.retainWhere((id) => m.any((x) => x.providerId == id));
          final pref = widget.preferredChefId;
          if (pref != null && m.any((x) => x.providerId == pref)) _chefs.add(pref);
        });
        return;
      case 3:
        await _send(_chefs.toList());
        return;
    }
    setState(() => _step++);
  }

  Future<void> _send(List<String> chefs) async {
    final repo = RepoScope.read(context);
    final l = context.l;
    setState(() => _busy = true);
    final err = await repo.createChefRequest(_draft(chefs: chefs.take(20).toList()));
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      setState(() => _error = localizeMessage(l, err));
      return;
    }
    final mine = [...repo.myChefRequests]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final nav = Navigator.of(context);
    showMessage(context, l.requestSentChefs(chefs.length.clamp(0, 20), _deadline));
    if (mine.isEmpty) {
      nav.pop();
    } else {
      nav.pushReplacement(MaterialPageRoute(builder: (_) => ChefRequestDetailScreen(requestId: mine.first.id)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    _locality ??= kadapaLocalities.contains(widget.locality ?? repo.me?.locality)
        ? (widget.locality ?? repo.me!.locality)
        : kadapaLocalities.first;
    final names = [l.stepFood, l.stepMenu, l.stepDetails, l.stepChefs];
    final full = _matches?.where((m) => m.all).toList() ?? const <ChefMatch>[];
    final canNext = switch (_step) {
      0 => _food != null,
      3 => _chefs.isNotEmpty && !_busy,
      _ => true,
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.bookChefTitle)),
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.stepOf(_step + 1, names[_step]), style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: (_step + 1) / 4),
            ]),
          ),
          Expanded(
            child: switch (_step) {
              0 => _foodStep(l),
              1 => _menuStep(repo, l),
              2 => _detailsStep(l),
              _ => _chefStep(repo, l),
            },
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (_step == 3 && full.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.done_all),
                      label: Text(l.sendToAll),
                      onPressed: _busy ? null : () => _send([for (final m in full) m.providerId]),
                    ),
                  ),
                Row(children: [
                  if (_step > 0) ...[
                    Expanded(child: OutlinedButton(
                        onPressed: _busy ? null : () => setState(() {
                              _step--;
                              _error = null;
                            }),
                        child: Text(l.back))),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
                      onPressed: canNext ? _next : null,
                      child: Text(_step == 3 ? (_busy ? l.sending : l.sendRequest(_chefs.length)) : l.next),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  // ---------------------------------------------------------- step 1: food type
  Widget _foodStep(AppLocalizations l) => ListView(padding: const EdgeInsets.all(16), children: [
        for (final f in [FoodType.veg, FoodType.nonveg, FoodType.satvik])
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: _food == f ? AppColors.saffronLight : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: _food == f ? AppColors.saffronDark : Colors.transparent, width: 2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() {
                _food = f;
                // Items that do not suit the new food type are dropped.
                final repo = RepoScope.read(context);
                _items.removeWhere((id) => !f.allows(repo.menuItem(id)?.diet ?? FoodType.nonveg));
              }),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Icon(switch (f) {
                    FoodType.satvik => Icons.spa,
                    FoodType.veg => Icons.eco,
                    FoodType.nonveg => Icons.set_meal,
                  }, color: f == FoodType.nonveg ? AppColors.kumkum : AppColors.leaf, size: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(f.tr(l), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18,
                          color: _food == f ? Colors.black87 : null)),
                      Text(f.help(l), style: TextStyle(color: _food == f ? Colors.black87 : null)),
                    ]),
                  ),
                  if (_food == f) const Icon(Icons.check_circle, color: AppColors.leaf),
                ]),
              ),
            ),
          ),
      ]);

  // ---------------------------------------------------------- step 2: menu
  Widget _menuStep(BookingRepository repo, AppLocalizations l) {
    final q = _query.toLowerCase();
    final visible = repo.menuItems.where((i) =>
        i.active &&
        _food!.allows(i.diet) &&
        (q.isEmpty || i.nameEn.toLowerCase().contains(q) || i.nameTe.contains(_query))).toList();
    final selected = [for (final id in _items) ?repo.menuItem(id)];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
      TextField(
        controller: _search,
        decoration: InputDecoration(
          labelText: l.searchItems,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() {
                    _search.clear();
                    _query = '';
                  })),
        ),
        onChanged: (v) => setState(() => _query = v.trim()),
      ),
      const SizedBox(height: 10),
      Card(
        margin: EdgeInsets.zero,
        color: AppColors.saffronLight,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.black87),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.selectedItems(_items.length + _custom.length), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              if (_items.isEmpty && _custom.isEmpty) Text(l.noneSelected),
              Wrap(spacing: 6, runSpacing: 4, children: [
                for (final i in selected)
                  InputChip(label: Text(i.name), onDeleted: () => setState(() => _items.remove(i.id))),
                for (final c in _custom)
                  InputChip(
                    avatar: const Icon(Icons.edit_note, size: 18),
                    label: Text('$c · ${l.customTag}'),
                    onDeleted: () => setState(() => _custom.remove(c)),
                  ),
              ]),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
          child: TextField(
            controller: _customC,
            maxLength: 80,
            decoration: InputDecoration(labelText: l.addCustomItem, hintText: l.customItemHint, counterText: ''),
            onSubmitted: (_) => _addCustom(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: _addCustom, child: Text(l.add)),
      ]),
      Text(l.customItemsNote, style: Theme.of(context).textTheme.bodySmall),
      if (visible.isEmpty) EmptyNote(l.noItemsFound),
      for (final c in repo.menuCategories.where((c) => c.active))
        if (visible.where((i) => i.categoryId == c.id).toList() case final inCat when inCat.isNotEmpty) ...[
          SectionTitle(c.name),
          for (final i in inCat)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: _items.contains(i.id),
              title: Text(i.name),
              secondary: i.diet == FoodType.nonveg
                  ? const Icon(Icons.set_meal, color: AppColors.kumkum, size: 18)
                  : i.diet == FoodType.satvik
                      ? const Icon(Icons.spa, color: AppColors.leaf, size: 18)
                      : null,
              onChanged: (on) => setState(() => on == true ? _items.add(i.id) : _items.remove(i.id)),
            ),
        ],
    ]);
  }

  void _addCustom() {
    final v = _customC.text.trim();
    if (v.isEmpty || _custom.contains(v)) return;
    setState(() {
      _custom.add(v);
      _customC.clear();
    });
  }

  // ---------------------------------------------------------- step 3: details
  Widget _detailsStep(AppLocalizations l) {
    const gap = SizedBox(height: 12);
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(
        controller: _plates,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: l.platesLabel),
      ),
      gap,
      TextField(controller: _function, decoration: InputDecoration(labelText: l.functionTypeLabel, hintText: l.functionHint)),
      gap,
      OutlinedButton.icon(
        icon: const Icon(Icons.event),
        label: Text(l.eventAtLabel(formatSlot(_when))),
        onPressed: () async {
          final now = DateTime.now();
          final t = await pickDateTime(context, _when,
              first: now, last: now.add(const Duration(days: 365)), timeHelp: l.muhurthamTime);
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
      gap,
      TextField(controller: _notes, maxLines: 2,
          decoration: InputDecoration(labelText: l.notesLabel, helperText: l.noContactHelp, helperMaxLines: 2)),
      if (_food == FoodType.satvik) ...[
        SectionTitle(l.satvikExtras),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.madiLabel),
          value: _madi,
          onChanged: (v) => setState(() => _madi = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.naivedyamLabel),
          value: _naivedyam,
          onChanged: (v) => setState(() => _naivedyam = v),
        ),
      ],
      SectionTitle(l.deadlineLabel),
      SegmentedButton<int>(
        segments: [for (final h in [24, 48]) ButtonSegment(value: h, label: Text(l.hoursCount(h)))],
        selected: {_deadline},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _deadline = s.first),
      ),
    ]);
  }

  // ---------------------------------------------------------- step 4: chefs
  Widget _chefStep(BookingRepository repo, AppLocalizations l) {
    final m = _matches;
    if (m == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 12),
        Text(l.findingChefs),
      ]));
    }
    final full = m.where((x) => x.all).toList();
    final partial = m.where((x) => !x.all).toList()..sort((a, b) => b.matched.compareTo(a.matched));
    final total = _items.length;
    Widget card(ChefMatch x) {
      final p = repo.provider(x.providerId);
      if (p == null) return const SizedBox();
      return _ChefPickCard(
        provider: p,
        match: x,
        missing: [for (final id in x.missing) repo.menuItem(id)?.name ?? ''],
        selected: _chefs.contains(p.id),
        onChanged: (on) => setState(() => on ? _chefs.add(p.id) : _chefs.remove(p.id)),
      );
    }

    return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
      if (m.isEmpty) EmptyNote(l.noChefsAtAll),
      if (full.isNotEmpty) ...[
        Text(l.matchingChefsTitle(total), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        Text(l.matchingNote(_draft().plates), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        for (final x in full) card(x),
      ],
      if (partial.isNotEmpty) ...[
        if (full.isEmpty) Text(l.noFullMatch, style: const TextStyle(fontWeight: FontWeight.w700))
        else SectionTitle(l.canMakeXofY(partial.first.matched, total)),
        const SizedBox(height: 8),
        for (final x in partial) card(x),
      ],
      if (m.isNotEmpty) Text(l.quotesSealedNote, style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}

class _ChefPickCard extends StatelessWidget {
  const _ChefPickCard({required this.provider, required this.match, required this.missing,
      required this.selected, required this.onChanged});
  final ServiceProvider provider;
  final ChefMatch match;
  final List<String> missing;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final p = provider;
    final photos = repo.workPhotos(p.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? AppColors.saffronDark : Colors.transparent, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onChanged(!selected),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Checkbox(value: selected, onChanged: (v) => onChanged(v ?? false)),
              ProviderAvatar(p, radius: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  Text(trustLine(l, p), style: t.bodySmall),
                  if (p.maxPlates != null) Text(l.upToPlates(p.maxPlates!), style: t.bodySmall),
                  Wrap(spacing: 4, children: providerTags(context, p)),
                  if (!match.all) ...[
                    const SizedBox(height: 4),
                    Text(l.canMakeXofY(match.matched, match.total),
                        style: const TextStyle(color: AppColors.saffronDark, fontWeight: FontWeight.w700)),
                    Text(l.missingItems(missing.join(', ')), style: t.bodySmall),
                  ],
                ]),
              ),
            ]),
            if (photos.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: photos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox.square(dimension: 64, child: workPhotoImage(photos[i], size: 64)),
                  ),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

// ============================================================ shared: request summary
class _RequestSummary extends StatelessWidget {
  const _RequestSummary(this.r);
  final ChefRequest r;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final items = [for (final id in r.itemIds) ?repo.menuItem(id)];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(r.functionType, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
              StatusChip(r.status.tr(l), good: r.status == ChefRequestStatus.booked,
                  bad: r.status == ChefRequestStatus.cancelled || r.status == ChefRequestStatus.expired),
            ]),
            const SizedBox(height: 4),
            Text('${formatSlot(r.eventAt)} · ${areaName(context, r.locality)}'),
            Text('${l.platesCount(r.plates)} · ${r.foodType.tr(l)}', style: const TextStyle(fontWeight: FontWeight.w700)),
            if (r.foodType == FoodType.satvik)
              Text(l.satvikExtrasLine(r.madi ? l.yes : l.no, r.naivedyamFirst ? l.yes : l.no)),
            if (r.status == ChefRequestStatus.open)
              Text(r.takesQuotes(now) ? l.quotesClose(formatSlot(r.quoteDeadline)) : l.quotesClosed,
                  style: TextStyle(color: AppColors.saffronDark, fontWeight: FontWeight.w700)),
            if (r.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(l.familyNotes, style: t.bodySmall),
              Text(r.notes, style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
          ]),
        ),
      ),
      SectionTitle(l.itemsTitle(items.length + r.customItems.length)),
      for (final c in repo.menuCategories)
        if (items.where((i) => i.categoryId == c.id).toList() case final inCat when inCat.isNotEmpty) ...[
          Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final i in inCat) Chip(label: Text(i.name), visualDensity: VisualDensity.compact),
          ]),
          const SizedBox(height: 6),
        ],
      if (r.customItems.isNotEmpty)
        Wrap(spacing: 6, runSpacing: 4, children: [
          for (final c in r.customItems)
            Chip(
              avatar: const Icon(Icons.edit_note, size: 18),
              label: Text('$c · ${l.customTag}'),
              backgroundColor: AppColors.saffronLight,
              labelStyle: const TextStyle(color: Colors.black87),
              visualDensity: VisualDensity.compact,
            ),
        ]),
    ]);
  }
}

// ============================================================ family: compare quotes
enum _Sort { price, rating, done }

class ChefRequestDetailScreen extends StatefulWidget {
  const ChefRequestDetailScreen({super.key, required this.requestId});
  final String requestId;
  @override
  State<ChefRequestDetailScreen> createState() => _ChefRequestDetailScreenState();
}

class _ChefRequestDetailScreenState extends State<ChefRequestDetailScreen> {
  _Sort _sort = _Sort.price;
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final r = repo.chefRequest(widget.requestId);
    if (r == null) return Scaffold(appBar: AppBar());
    final quotes = [...repo.quotesFor(r.id)];
    double rating(ChefQuote q) => repo.provider(q.providerId)?.rating ?? 0;
    int done(ChefQuote q) => repo.provider(q.providerId)?.completedBookings ?? 0;
    quotes.sort((a, b) => switch (_sort) {
          _Sort.price => a.total.compareTo(b.total),
          _Sort.rating => rating(b).compareTo(rating(a)),
          _Sort.done => done(b).compareTo(done(a)),
        });
    final invites = repo.invitesFor(r.id);
    final waiting = invites.where((i) => i.status == InviteStatus.invited).length;
    final declined = invites.where((i) => i.status == InviteStatus.declined).length;
    final open = r.status == ChefRequestStatus.open;
    final selectedQuote = quotes.where((q) => q.id == r.selectedQuoteId).firstOrNull;
    final booking = repo.myBookings.where((b) => b.id == r.bookingId).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l.crDetailTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        if (selectedQuote != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.leafLight, borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.bookedChef(repo.provider(selectedQuote.providerId)?.name ?? ''),
                  style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w800, fontSize: 16)),
              Text(l.totalPrice(formatInr(selectedQuote.total)), style: const TextStyle(color: Colors.black87)),
              if (booking != null) SupportCallButton(note: l.chefCallNote),
            ]),
          ),
        _RequestSummary(r),
        SectionTitle(l.quotesTitle(quotes.length)),
        if (quotes.length > 1)
          SegmentedButton<_Sort>(
            segments: [
              ButtonSegment(value: _Sort.price, label: Text(l.sortPrice)),
              ButtonSegment(value: _Sort.rating, label: Text(l.sortRating)),
              ButtonSegment(value: _Sort.done, label: Text(l.sortDone)),
            ],
            selected: {_sort},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _sort = s.first),
          ),
        const SizedBox(height: 8),
        if (quotes.isEmpty) EmptyNote(l.noQuotesYet),
        RadioGroup<String>(
          groupValue: open ? _picked : r.selectedQuoteId,
          onChanged: (v) {
            if (open) setState(() => _picked = v);
          },
          child: Column(children: [
            for (final q in quotes)
              _QuoteCard(q, selectable: open, onTap: open ? () => setState(() => _picked = q.id) : null),
          ]),
        ),
        Text([
          if (waiting > 0) l.waitingChefs(waiting),
          if (declined > 0) l.declinedChefs(declined),
        ].join(' · '), style: Theme.of(context).textTheme.bodySmall),
        Text(l.quotesSealedNote, style: Theme.of(context).textTheme.bodySmall),
        if (open) ...[
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _picked == null ? null : () => _confirm(quotes.firstWhere((q) => q.id == _picked)),
            child: Text(l.selectChef),
          ),
          const SizedBox(height: 8),
          Row(children: [
            if (!r.extended)
              Expanded(child: OutlinedButton(
                onPressed: () => runAction(context, () => repo.extendDeadline(r.id), success: l.deadlineExtendedMsg),
                child: Text(l.extendDeadline),
              )),
            if (!r.extended) const SizedBox(width: 8),
            Expanded(child: TextButton(
              onPressed: () async {
                final yes = await _ask(context, l.cancelChefRequestQ, null, l.cancelRequest);
                if (yes && context.mounted) {
                  await runAction(context, () => repo.cancelChefRequest(r.id), success: l.requestCancelled);
                }
              },
              child: Text(l.cancelRequest),
            )),
          ]),
        ],
      ]),
    );
  }

  Future<void> _confirm(ChefQuote q) async {
    final repo = RepoScope.read(context);
    final l = context.l;
    final name = repo.provider(q.providerId)?.name ?? '';
    final yes = await _ask(context, l.confirmChefQ(name, formatInr(q.total)), l.confirmChefBody, l.confirmBtn);
    if (yes && mounted) {
      await runAction(context, () => repo.selectQuote(q.id), success: l.chefBookedMsg(name));
    }
  }
}

Future<bool> _ask(BuildContext context, String title, String? body, String yes) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(context.l.keep)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;

class _QuoteCard extends StatelessWidget {
  const _QuoteCard(this.q, {required this.selectable, this.onTap});
  final ChefQuote q;
  final bool selectable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final p = repo.provider(q.providerId);
    if (p == null) return const SizedBox();
    final inc = includesLabels(l, q.includes);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Radio<String>(value: q.id, enabled: selectable),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ProviderAvatar(p, radius: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    Text(trustLine(l, p), style: t.bodySmall),
                    Wrap(spacing: 4, children: providerTags(context, p)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(formatInr(q.total), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  Text(l.perPlate(formatInr(q.perPlate)), style: t.bodySmall),
                ]),
              ]),
              const SizedBox(height: 6),
              Text('${l.quoteIncludesQ}: ${inc.isEmpty ? l.cookingOnly : inc.join(', ')}', style: t.bodySmall),
              if (q.note.isNotEmpty) Text('“${q.note}”', style: const TextStyle(fontStyle: FontStyle.italic)),
            ]),
          ),
        ]),
        ),
      ),
    );
  }
}

// ============================================================ chef: quote
/// A chef sees the full request and only their own quote. Admins open it
/// with [providerId] to quote for a chef who has no app.
class ChefQuoteScreen extends StatefulWidget {
  const ChefQuoteScreen({super.key, required this.requestId, this.providerId});
  final String requestId;
  final String? providerId;
  @override
  State<ChefQuoteScreen> createState() => _ChefQuoteScreenState();
}

class _ChefQuoteScreenState extends State<ChefQuoteScreen> {
  final _per = TextEditingController();
  final _note = TextEditingController();
  var _inc = const QuoteIncludes();
  bool _loaded = false;
  bool _busy = false;

  @override
  void dispose() {
    _per.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final r = repo.chefRequest(widget.requestId);
    final chefId = widget.providerId ?? repo.myListing?.id;
    if (r == null || chefId == null) return Scaffold(appBar: AppBar());
    final chef = repo.provider(chefId);
    final mine = repo.quotesFor(r.id).where((q) => q.providerId == chefId).firstOrNull;
    final status = repo.invitesFor(r.id).where((i) => i.providerId == chefId).firstOrNull?.status ?? r.myInviteStatus;
    if (!_loaded && mine != null) {
      _loaded = true;
      _per.text = '${mine.perPlate}';
      _note.text = mine.note;
      _inc = mine.includes;
    }
    final min = repo.rules.minPerPlate(r.foodType);
    final per = int.tryParse(_per.text) ?? 0;
    final canQuote = r.takesQuotes(DateTime.now()) &&
        (status == InviteStatus.invited || status == InviteStatus.quoted);
    final booking = repo.incomingRequests.where((b) => b.chefRequestId == r.id).firstOrNull;

    Widget box(String text, Color bg, Color fg) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
          child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(widget.providerId != null && chef != null ? l.quoteForName(chef.name) : l.quoteTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        if (status == InviteStatus.selected) ...[
          box(l.invSelected, AppColors.leafLight, AppColors.leaf),
          if (booking != null) SupportCallButton(note: l.chefSideCallNote),
        ],
        if (status == InviteStatus.notSelected) box(l.invNotSelected, AppColors.saffronLight, Colors.black87),
        if (status == InviteStatus.declined) box(l.invDeclined, AppColors.saffronLight, Colors.black87),
        _RequestSummary(r),
        if (mine != null && !canQuote) ...[
          SectionTitle(l.quoteTitle),
          Text('${l.perPlate(formatInr(mine.perPlate))} · ${l.totalPrice(formatInr(mine.total))}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
        if (canQuote) ...[
          SectionTitle(l.quoteTitle),
          TextField(
            controller: _per,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l.pricePerPlateLabel,
              prefixText: '₹ ',
              helperText: l.minPerPlateHelp(formatInr(min), r.foodType.tr(l)),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text(l.totalAuto(r.plates, formatInr(per), formatInr(per * r.plates)),
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800,
                  color: per > 0 && per < min ? Theme.of(context).colorScheme.error : null)),
          if (per > 0) ...[
            Builder(builder: (_) {
              final pct = repo.rules.standardCommissionPercent;
              final split = CommissionSplit.of(price: per * r.plates, commissionPercent: pct);
              return Text(l.commissionLine(pct, formatInr(split.platformCommission), formatInr(split.providerPayout)),
                  style: t.bodySmall);
            }),
          ],
          const SizedBox(height: 8),
          Text(l.quoteIncludesQ, style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final (label, value, set) in <(String, bool, QuoteIncludes Function(bool))>[
            (l.incGroceries, _inc.groceries, (v) => _copy(groceries: v)),
            (l.incVessels, _inc.vessels, (v) => _copy(vessels: v)),
            (l.incStaff, _inc.servingStaff, (v) => _copy(servingStaff: v)),
            (l.incCleaning, _inc.cleaning, (v) => _copy(cleaning: v)),
            (l.incLeaves, _inc.leavesPlates, (v) => _copy(leavesPlates: v)),
          ])
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(label),
              value: value,
              onChanged: (v) => setState(() => _inc = set(v ?? false)),
            ),
          TextField(controller: _note, maxLines: 2, maxLength: 300,
              decoration: InputDecoration(labelText: l.quoteNote, helperText: l.noContactHelp, helperMaxLines: 2)),
          Text(l.quoteSealedChef, style: t.bodySmall),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy || per <= 0
                ? null
                : () async {
                    setState(() => _busy = true);
                    await runAction(context,
                        () => repo.submitQuote(r.id, per, _inc, _note.text, providerId: widget.providerId),
                        success: l.quoteSent);
                    if (mounted) setState(() => _busy = false);
                  },
            child: Text(_busy ? l.sending : mine == null ? l.sendQuote : l.updateQuote),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () async {
                    final yes = await _ask(context, l.declineRequestQ, null, l.decline);
                    if (yes && context.mounted) {
                      await runAction(context, () => repo.declineChefRequest(r.id, providerId: widget.providerId),
                          success: l.declinedRequestMsg);
                    }
                  },
            child: Text(l.decline),
          ),
        ],
      ]),
    );
  }

  QuoteIncludes _copy({bool? groceries, bool? vessels, bool? servingStaff, bool? cleaning, bool? leavesPlates}) =>
      QuoteIncludes(
        groceries: groceries ?? _inc.groceries,
        vessels: vessels ?? _inc.vessels,
        servingStaff: servingStaff ?? _inc.servingStaff,
        cleaning: cleaning ?? _inc.cleaning,
        leavesPlates: leavesPlates ?? _inc.leavesPlates,
      );
}
