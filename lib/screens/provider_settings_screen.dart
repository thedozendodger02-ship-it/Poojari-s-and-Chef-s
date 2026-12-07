import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Buttons to a listing's settings. Providers see their own; admins open
/// them for listings of people without the app. A poojari's dakshina and
/// muhurtham days are his alone: admins never get those buttons.
List<Widget> listingSettingsButtons(BuildContext context, ServiceProvider p) {
  final l = context.l;
  final repo = RepoScope.read(context);
  void open(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
  return [
    if (p.type == ProviderType.poojari) ...[
      if (repo.maySetDakshina(p)) ...[
        OutlinedButton.icon(
          icon: const Icon(Icons.temple_hindu_outlined),
          label: Text(l.poojasAndDakshina),
          onPressed: () => open(DakshinaEditorScreen(providerId: p.id)),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.auto_awesome_outlined),
          label: Text(l.myMuhurthamDays),
          onPressed: () => open(MuhurthamDaysScreen(providerId: p.id)),
        ),
      ] else
        Text(l.poojariOwnDakshinaNote, style: Theme.of(context).textTheme.bodySmall),
    ] else ...[
      OutlinedButton.icon(
        icon: const Icon(Icons.restaurant_menu),
        label: Text(l.myMenu),
        onPressed: () => open(ChefMenuScreen(providerId: p.id)),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(l.workPhotos),
        onPressed: () => open(WorkPhotosScreen(providerId: p.id)),
      ),
    ],
    const SizedBox(height: 8),
    OutlinedButton.icon(
      icon: const Icon(Icons.event_busy),
      label: Text(l.unavailableDates),
      onPressed: () => open(UnavailableDaysScreen(providerId: p.id)),
    ),
  ];
}

// ------------------------------------------------------------------ dakshina
class DakshinaEditorScreen extends StatelessWidget {
  const DakshinaEditorScreen({super.key, required this.providerId});
  final String providerId;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final set = {for (final d in repo.dakshinaFor(providerId)) d.poojaType: d};
    return Scaffold(
      appBar: AppBar(title: Text(l.poojasAndDakshina)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Text(l.dakshinaFamilyNote, style: Theme.of(context).textTheme.bodySmall),
        if (repo.myListing?.id == providerId) _EmergencyDakshinaBox(repo.myListing!),
        const SizedBox(height: 8),
        for (final t in repo.poojaTypes) _DakshinaRow(providerId: providerId, type: t, current: set[t.key]),
      ]),
    );
  }
}

class _DakshinaRow extends StatefulWidget {
  const _DakshinaRow({required this.providerId, required this.type, required this.current});
  final String providerId;
  final PoojaType type;
  final PoojaDakshina? current;
  @override
  State<_DakshinaRow> createState() => _DakshinaRowState();
}

class _DakshinaRowState extends State<_DakshinaRow> {
  late bool _on = widget.current != null;
  late final _d = TextEditingController(text: widget.current == null ? '' : '${widget.current!.dakshina}');
  late final _m = TextEditingController(text: '${widget.current?.muhurthamDakshina ?? ''}');
  bool _busy = false;

  @override
  void dispose() {
    _d.dispose();
    _m.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = RepoScope.read(context);
    final l = context.l;
    final d = int.tryParse(_d.text);
    if (d == null || d <= 0) {
      showMessage(context, l.feeRequired);
      return;
    }
    setState(() => _busy = true);
    await runAction(context, () => repo.setDakshina(widget.providerId, widget.type.key, d, int.tryParse(_m.text)),
        success: l.savedShort);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(widget.type.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: widget.current == null ? null : Text(formatInr(widget.current!.dakshina)),
            value: _on,
            onChanged: (v) async {
              setState(() => _on = v);
              if (!v && widget.current != null) {
                await runAction(context, () => repo.setDakshina(widget.providerId, widget.type.key, null, null),
                    success: l.savedShort);
                _d.clear();
                _m.clear();
              }
            },
          ),
          if (_on) ...[
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextField(
                  controller: _d,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.dakshinaLabel, prefixText: '₹ '),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _m,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.muhurthamDakshinaLabel, prefixText: '₹ '),
                ),
              ),
            ]),
            Text(l.muhurthamDakshinaHelp, style: Theme.of(context).textTheme.bodySmall),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                onPressed: _busy ? null : _save,
                child: Text(l.save),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ dates
/// The poojari's own emergency dakshina (for urgent requests).
class _EmergencyDakshinaBox extends StatefulWidget {
  const _EmergencyDakshinaBox(this.p);
  final ServiceProvider p;
  @override
  State<_EmergencyDakshinaBox> createState() => _EmergencyDakshinaBoxState();
}

class _EmergencyDakshinaBoxState extends State<_EmergencyDakshinaBox> {
  late final _c = TextEditingController(text: widget.p.emergencyDakshina?.toString() ?? '');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final repo = RepoScope.read(context);
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.emergencyDakshinaTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(l.emergencyDakshinaHelp, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _c,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l.dakshinaLabel, prefixText: '₹ '),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
              onPressed: () => runAction(context, () => repo.setEmergencyDakshina(int.tryParse(_c.text)), success: l.savedShort),
              child: Text(l.save),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Days the poojari marks himself, when his muhurtham-day dakshina applies.
class MuhurthamDaysScreen extends StatelessWidget {
  const MuhurthamDaysScreen({super.key, required this.providerId});
  final String providerId;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final today = dayKey(DateTime.now());
    final days = repo.muhurthamDays(providerId).where((d) => d.compareTo(today) >= 0).toList()..sort();
    return Scaffold(
      appBar: AppBar(title: Text(l.myMuhurthamDays)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.myMuhurthamDaysNote),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.addDate),
          onPressed: () async {
            final now = DateTime.now();
            final d = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days: 365)),
                selectableDayPredicate: (x) => !days.contains(dayKey(x)));
            if (d != null && context.mounted) {
              await runAction(context, () => repo.setMuhurthamDay(providerId, d, true));
            }
          },
        ),
        const SizedBox(height: 12),
        if (days.isEmpty) EmptyNote(l.noneYet),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final d in days)
            InputChip(
              label: Text(formatDay(DateTime.parse(d))),
              onDeleted: () => runAction(context, () => repo.setMuhurthamDay(providerId, DateTime.parse(d), false)),
            ),
        ]),
      ]),
    );
  }
}

class UnavailableDaysScreen extends StatelessWidget {
  const UnavailableDaysScreen({super.key, required this.providerId});
  final String providerId;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final today = dayKey(DateTime.now());
    final days = repo.unavailableDays(providerId).where((d) => d.compareTo(today) >= 0).toList()..sort();
    return Scaffold(
      appBar: AppBar(title: Text(l.unavailableDates)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.unavailableNote),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.addDate),
          onPressed: () async {
            final now = DateTime.now();
            final d = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days: 365)),
                selectableDayPredicate: (x) => !days.contains(dayKey(x)));
            if (d != null && context.mounted) {
              await runAction(context, () => repo.setUnavailable(providerId, d, true));
            }
          },
        ),
        const SizedBox(height: 12),
        if (days.isEmpty) EmptyNote(l.noneYet),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final d in days)
            InputChip(
              label: Text(formatDay(DateTime.parse(d))),
              onDeleted: () => runAction(context, () => repo.setUnavailable(providerId, DateTime.parse(d), false)),
            ),
        ]),
      ]),
    );
  }
}

// ------------------------------------------------------------------ chef menu
/// Food types, maximum plates, emergency rate and the items a chef cooks.
class ChefMenuScreen extends StatefulWidget {
  const ChefMenuScreen({super.key, required this.providerId});
  final String providerId;
  @override
  State<ChefMenuScreen> createState() => _ChefMenuScreenState();
}

class _ChefMenuScreenState extends State<ChefMenuScreen> {
  late final Set<String> _items;
  final _plates = TextEditingController();
  final _rate = TextEditingController();
  bool _veg = true, _nonveg = false, _satvik = false;
  bool _busy = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    final repo = RepoScope.read(context);
    final p = repo.provider(widget.providerId)!;
    _items = {...repo.chefMenu(p.id)};
    _plates.text = '${p.maxPlates ?? ''}';
    _rate.text = '${p.emergencyPlateRate ?? ''}';
    _veg = p.servesVeg;
    _nonveg = p.servesNonveg;
    _satvik = p.pureSatvik;
  }

  @override
  void dispose() {
    _plates.dispose();
    _rate.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = RepoScope.read(context);
    final l = context.l;
    setState(() => _busy = true);
    final ok = await runAction(context, () => repo.setChefDetails(widget.providerId,
        maxPlates: int.tryParse(_plates.text), veg: _veg, nonveg: _nonveg, satvik: _satvik,
        emergencyPlateRate: int.tryParse(_rate.text)));
    if (ok && mounted) {
      await runAction(context, () => repo.setChefMenu(widget.providerId, _items), success: l.savedShort);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final p = repo.provider(widget.providerId);
    final q = _query.toLowerCase();
    // Only items of the food types this chef cooks.
    bool suits(MenuItem i) => switch (i.diet) {
          FoodType.satvik => _satvik || _veg,
          FoodType.veg => _veg,
          FoodType.nonveg => _nonveg,
        };
    final items = repo.menuItems.where((i) => i.active && suits(i) &&
        (q.isEmpty || i.nameEn.toLowerCase().contains(q) || i.nameTe.contains(_query))).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.myMenu)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? l.saving : l.saveChanges)),
        ),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Text(l.foodTypesLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
        Wrap(spacing: 6, children: [
          FilterChip(label: Text(l.foodVeg), selected: _veg, onSelected: (v) => setState(() => _veg = v)),
          FilterChip(label: Text(l.foodNonveg), selected: _nonveg, onSelected: (v) => setState(() => _nonveg = v)),
          FilterChip(label: Text(l.foodSatvik), selected: _satvik, onSelected: (v) => setState(() => _satvik = v)),
        ]),
        if (_satvik && !(p?.pureSatvik ?? false))
          Text(l.satvikReviewNote, style: const TextStyle(color: AppColors.saffronDark, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        TextField(
          controller: _plates,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l.maxPlatesLabel),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _rate,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l.emergencyRateLabel, prefixText: '₹ '),
        ),
        SectionTitle('${l.tickItems} · ${l.menuCount(_items.length)}'),
        TextField(
          decoration: InputDecoration(labelText: l.searchItems, prefixIcon: const Icon(Icons.search)),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        for (final c in repo.menuCategories.where((c) => c.active))
          if (items.where((i) => i.categoryId == c.id).toList() case final inCat when inCat.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            for (final i in inCat)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(i.name),
                value: _items.contains(i.id),
                onChanged: (v) => setState(() => v == true ? _items.add(i.id) : _items.remove(i.id)),
              ),
          ],
      ]),
    );
  }
}

// ------------------------------------------------------------------ photos
class WorkPhotosScreen extends StatelessWidget {
  const WorkPhotosScreen({super.key, required this.providerId});
  final String providerId;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final photos = repo.workPhotos(providerId);
    return Scaffold(
      appBar: AppBar(title: Text(l.workPhotos)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.photosCount(photos.length)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(l.addPhoto),
          onPressed: photos.length >= 12
              ? null
              : () async {
                  final XFile? f;
                  try {
                    f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 80);
                  } on PlatformException {
                    if (context.mounted) showMessage(context, l.genericError);
                    return;
                  }
                  if (f == null) return;
                  final bytes = await f.readAsBytes();
                  if (context.mounted) await runAction(context, () => repo.addWorkPhoto(providerId, bytes, f!.name));
                },
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: [
            for (final w in photos)
              GestureDetector(
                onLongPress: () => _remove(context, w),
                child: Stack(fit: StackFit.expand, children: [
                  ClipRRect(borderRadius: BorderRadius.circular(10), child: workPhotoImage(w)),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: IconButton.filledTonal(
                      tooltip: l.remove,
                      iconSize: 18,
                      icon: const Icon(Icons.close),
                      onPressed: () => _remove(context, w),
                    ),
                  ),
                ]),
              ),
          ],
        ),
      ]),
    );
  }

  Future<void> _remove(BuildContext context, WorkPhoto w) async {
    final l = context.l;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.removePhotoQ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keep)),
          FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
              onPressed: () => Navigator.pop(c, true),
              child: Text(l.remove)),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await runAction(context, () => RepoScope.read(context).removeWorkPhoto(w));
    }
  }
}
