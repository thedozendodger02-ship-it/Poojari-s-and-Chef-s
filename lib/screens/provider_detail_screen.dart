import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'chef_request_screen.dart';

class ProviderDetailScreen extends StatelessWidget {
  const ProviderDetailScreen({super.key, required this.providerId});
  final String providerId;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final p = repo.provider(providerId);
    if (p == null) return Scaffold(appBar: AppBar());
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final isChef = p.type == ProviderType.chef;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ProviderPhotoHeader(p),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(p.type.tr(l), style: const TextStyle(fontWeight: FontWeight.w600)),
              Wrap(spacing: 4, children: providerTags(context, p)),
              const SizedBox(height: 4),
              Text(trustLine(l, p), style: TextStyle(color: muted)),
              Text(p.languages, style: TextStyle(color: muted)),
              Text(areaName(context, p.city), style: TextStyle(color: muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Text(p.specialities, style: TextStyle(color: muted)),
        if (isChef) _ChefDetails(p) else _PoojariBooking(p),
        _Reviews(p),
      ]),
    );
  }
}

// ------------------------------------------------------------------ poojari
/// Fixed dakshina per pooja; the family sees one amount for the chosen day.
class _PoojariBooking extends StatefulWidget {
  const _PoojariBooking(this.p);
  final ServiceProvider p;
  @override
  State<_PoojariBooking> createState() => _PoojariBookingState();
}

class _PoojariBookingState extends State<_PoojariBooking> {
  String? _pooja;
  DateTime? _when;
  List<DateTime> _taken = [];
  bool _busy = false;
  bool _booked = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    RepoScope.read(context).takenTimes(widget.p.id).then((t) {
      if (mounted) setState(() => _taken = t);
    });
  }

  bool _clashes(DateTime t) => _taken.any((x) => x.difference(t).inMinutes.abs() < 180);

  Future<void> _pickWhen() async {
    final repo = RepoScope.read(context);
    final l = context.l;
    final now = DateTime.now();
    final blocked = repo.unavailableDays(widget.p.id);
    var initial = _when ?? DateTime(now.year, now.month, now.day + 14, 9);
    while (blocked.contains(dayKey(initial))) {
      initial = initial.add(const Duration(days: 1));
    }
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: l.unavailableHint,
      selectableDayPredicate: (day) => !blocked.contains(dayKey(day)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial), helpText: l.muhurthamTime);
    if (t == null) return;
    setState(() {
      _when = DateTime(d.year, d.month, d.day, t.hour, t.minute);
      _error = _clashes(_when!) ? l.timeTakenWarn : null;
    });
  }

  Future<void> _book() async {
    final repo = RepoScope.read(context);
    setState(() => _busy = true);
    final err = await repo.bookPoojari(widget.p.id, _when!, _pooja!);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _booked = err == null;
      _error = err == null ? null : localizeMessage(context.l, err);
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final p = widget.p;
    final list = repo.dakshinaFor(p.id);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final chosen = list.where((d) => d.poojaType == _pooja).firstOrNull;
    final muhurtham = _when != null && repo.isMuhurtham(p.id, _when!);
    final amount = chosen?.priceOn(muhurtham: muhurtham);
    final booking = !_booked
        ? null
        : repo.myBookings.where((b) => b.providerId == p.id && b.slot == _when).firstOrNull;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l.poojasAndDakshina),
      if (list.isEmpty) EmptyNote(l.noPoojasYet),
      RadioGroup<String>(
        groupValue: _pooja,
        onChanged: (v) {
          if (!_booked) setState(() => _pooja = v);
        },
        child: Column(children: [
          for (final d in list)
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: d.poojaType,
              enabled: !_booked,
              title: Text(repo.poojaName(d.poojaType)),
              subtitle: d.muhurthamDakshina == null || d.muhurthamDakshina == d.dakshina
                  ? null
                  : Text(l.muhurthamDakshinaLine(formatInr(d.muhurthamDakshina!))),
              secondary: Text(formatInr(d.dakshina), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
        ]),
      ),
      if (list.isNotEmpty) ...[
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.event),
          label: Text(_when == null ? l.chooseDateTime : formatSlot(_when!)),
          onPressed: _booked ? null : _pickWhen,
        ),
        if (amount != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.saffronLight, borderRadius: BorderRadius.circular(16)),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.black87),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.dakshinaForDay(repo.poojaName(_pooja))),
                Text(formatInr(amount), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
                if (muhurtham) Text(l.muhurthamDayNote, style: const TextStyle(fontSize: 13)),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(l.firstComeNote, style: TextStyle(color: muted, fontSize: 13)),
        const SizedBox(height: 12),
        if (!_booked)
          FilledButton(
            onPressed: _busy || _pooja == null || _when == null ? null : _book,
            child: Text(_busy ? l.booking : l.bookPoojari),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        if (_booked) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.leafLight, borderRadius: BorderRadius.circular(14)),
            child: Text(l.poojariBooked(p.name), style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 12),
          // Part 4: offer a cook for the same function.
          Card(
            color: AppColors.saffronLight,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: Colors.black87),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    const Icon(Icons.restaurant_menu, color: AppColors.kumkum),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.needCookTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                  ]),
                  const SizedBox(height: 4),
                  Text(l.needCookSub),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    icon: const Icon(Icons.restaurant),
                    label: Text(l.needCookBtn),
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ChefRequestScreen(
                        eventAt: _when,
                        locality: repo.me?.locality,
                        functionType: repo.poojaName(_pooja),
                        fromBookingId: booking?.id,
                      ),
                    )),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ],
    ]);
  }
}

// ------------------------------------------------------------------ chef
class _ChefDetails extends StatelessWidget {
  const _ChefDetails(this.p);
  final ServiceProvider p;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final menu = repo.chefMenu(p.id);
    final items = repo.menuItems.where((i) => i.active && menu.contains(i.id)).toList();
    final photos = repo.workPhotos(p.id);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text('${l.cooksLabel}:', style: const TextStyle(fontWeight: FontWeight.w700)),
        for (final f in FoodType.values)
          if (p.cooks(f)) Chip(label: Text(f.tr(l)), visualDensity: VisualDensity.compact),
      ]),
      if (p.maxPlates != null) Text(l.upToPlates(p.maxPlates!), style: const TextStyle(fontWeight: FontWeight.w600)),
      if (p.emergencyPlateRate != null) Text(l.emergencyRateLine(formatInr(p.emergencyPlateRate!))),
      const SizedBox(height: 12),
      FilledButton.icon(
        icon: const Icon(Icons.request_quote_outlined),
        label: Text(l.askQuotes),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ChefRequestScreen(preferredChefId: p.id))),
      ),
      if (photos.isNotEmpty) ...[
        SectionTitle(l.workPhotosTitle),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.square(dimension: 110, child: workPhotoImage(photos[i])),
            ),
          ),
        ),
      ],
      SectionTitle('${l.menuTitle} · ${l.menuCount(items.length)}'),
      for (final c in repo.menuCategories.where((c) => c.active))
        if (items.where((i) => i.categoryId == c.id).toList() case final inCat when inCat.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 2),
            child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final i in inCat) Chip(label: Text(i.name), visualDensity: VisualDensity.compact),
          ]),
        ],
    ]);
  }
}

class _Reviews extends StatelessWidget {
  const _Reviews(this.p);
  final ServiceProvider p;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final list = repo.reviewsFor(p.id);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l.reviewsTitle),
      if (list.isEmpty) EmptyNote(l.noReviews),
      for (final r in list.take(20))
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Stars(r.stars, size: 16),
              const SizedBox(width: 8),
              Text(formatDay(r.createdAt), style: Theme.of(context).textTheme.bodySmall),
            ]),
            if (r.comment.isNotEmpty) Text(r.comment),
          ]),
        ),
    ]);
  }
}
