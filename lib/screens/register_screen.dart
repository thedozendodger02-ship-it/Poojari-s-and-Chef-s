import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../models/models.dart';
import '../theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController(text: 'Kadapa');
  final _spec = TextEditingController();
  final _lang = TextEditingController();
  final _fee = TextEditingController(text: '4000');
  ProviderType _type = ProviderType.poojari;
  final Set<String> _available = {'Sat', 'Sun'};
  String? _done;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _city, _spec, _lang, _fee]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final repo = RepoScope.of(context);
    var name = _name.text.trim();
    if (_type == ProviderType.chef && !name.startsWith('Chef')) name = 'Chef $name';
    setState(() { _busy = true; _error = null; });
    final err = await repo.registerProvider(ServiceProvider(
      id: 'new${DateTime.now().microsecondsSinceEpoch}',
      type: _type,
      name: name,
      specialities: _spec.text.trim().isEmpty ? 'General' : _spec.text.trim(),
      languages: _lang.text.trim().isEmpty ? '—' : _lang.text.trim(),
      city: _city.text.trim(),
      baseFee: int.parse(_fee.text),
      availableDays: {..._available},
    ));
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err == null) { _done = name; } else { _error = err; }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (_done != null) {
      return ListView(padding: const EdgeInsets.all(16), children: [
        Text('Registered', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.leafLight, borderRadius: BorderRadius.circular(14)),
          child: Text('$_done is submitted for verification. Profiles go live after an ID and reference check, '
              'usually within 48 hours.', style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: () {
          _form.currentState?.reset();
          _name.clear(); _phone.clear(); _spec.clear(); _lang.clear();
          setState(() => _done = null);
        }, child: const Text('Register another')),
      ]);
    }
    const gap = SizedBox(height: 12);
    return Form(
      key: _form,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
        Text('Join as a provider', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        gap,
        SegmentedButton<ProviderType>(
          segments: const [
            ButtonSegment(value: ProviderType.poojari, label: Text('Poojari')),
            ButtonSegment(value: ProviderType.chef, label: Text('Chef')),
          ],
          selected: {_type},
          onSelectionChanged: (s) => setState(() => _type = s.first),
        ),
        gap,
        TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full name'),
            autofillHints: const [AutofillHints.name],
            validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name.' : null),
        gap,
        TextFormField(controller: _phone, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
            validator: (v) => RegExp(r'^[6-9]\d{9}$').hasMatch(v ?? '') ? null : 'Enter a valid 10-digit mobile number.'),
        gap,
        TextFormField(controller: _city, decoration: const InputDecoration(labelText: 'City and service area')),
        gap,
        TextFormField(controller: _spec, decoration: InputDecoration(
            labelText: 'Specialities',
            hintText: _type == ProviderType.poojari ? 'Griha pravesh, Rudrabhishekam' : 'South Indian, Jain menus')),
        gap,
        TextFormField(controller: _lang, decoration: const InputDecoration(labelText: 'Languages', hintText: 'Telugu, Sanskrit')),
        gap,
        TextFormField(controller: _fee, keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
                labelText: _type == ProviderType.chef ? 'Base fee per 50 guests' : 'Base fee', prefixText: '₹ '),
            validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Enter a base fee.'),
        const SizedBox(height: 6),
        Text('In high demand your slot is auctioned. You get the base fee plus 50% of anything bid above it.',
            style: t.bodySmall),
        gap,
        Text('Available on', style: t.titleSmall),
        Wrap(spacing: 6, children: [
          for (final d in _days)
            FilterChip(label: Text(d), selected: _available.contains(d),
                onSelected: (on) => setState(() => on ? _available.add(d) : _available.remove(d))),
        ]),
        gap,
        // TODO: pick and upload ID proof (Aadhaar/PAN) once storage is connected,
        // e.g. with the file_picker package and the backend's file storage.
        OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.upload_file),
            label: const Text('ID proof upload (needs backend)')),
        const SizedBox(height: 20),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        FilledButton(onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Submitting…' : 'Submit for verification')),
      ]),
    );
  }
}
