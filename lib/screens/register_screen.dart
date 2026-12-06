import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Register as a provider, or edit an existing listing.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.standalone = false});

  /// Opened as its own page (with a back button).
  final bool standalone;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController(text: 'Kadapa');
  final _spec = TextEditingController();
  final _lang = TextEditingController();
  final _fee = TextEditingController(text: '4000');
  ProviderType _type = ProviderType.poojari;
  final Set<String> _available = {'Sat', 'Sun'};
  String? _idFile;
  String? _done;
  String? _error;
  bool _busy = false;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final l = RepoScope.of(context).myListing;
    if (l == null) return;
    _name.text = l.name;
    _city.text = l.city;
    _spec.text = l.specialities;
    _lang.text = l.languages;
    _fee.text = '${l.expectedFee ?? l.baseFee}';
    _type = l.type;
    _available..clear()..addAll(l.availableDays);
    if (l.idProofPath != null) _idFile = 'Uploaded';
  }

  @override
  void dispose() {
    for (final c in [_name, _city, _spec, _lang, _fee]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickId() async {
    final repo = RepoScope.of(context);
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf']);
    if (f == null || !mounted) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 5 * 1024 * 1024) {
      showMessage(context, 'Choose a file under 5 MB.');
      return;
    }
    setState(() => _busy = true);
    final ok = await runAction(context, () => repo.uploadIdProof(bytes, f.name), success: 'ID proof uploaded.');
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _idFile = f.name;
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final repo = RepoScope.of(context);
    var name = _name.text.trim();
    if (_type == ProviderType.chef && !name.startsWith('Chef')) name = 'Chef $name';
    final fee = int.parse(_fee.text);
    setState(() { _busy = true; _error = null; });
    final err = await repo.registerProvider(ServiceProvider(
      id: repo.me?.id ?? '',
      type: _type,
      name: name,
      specialities: _spec.text.trim().isEmpty ? 'General' : _spec.text.trim(),
      languages: _lang.text.trim().isEmpty ? 'Telugu' : _lang.text.trim(),
      city: _city.text.trim(),
      baseFee: fee,
      expectedFee: fee,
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
    final editing = RepoScope.of(context).myListing != null;
    final body = _done != null ? _doneView(t, editing) : _formView(t, editing);
    if (!widget.standalone) return body;
    return Scaffold(appBar: AppBar(title: Text(editing ? 'My listing' : 'Join as a provider')), body: body);
  }

  Widget _doneView(TextTheme t, bool editing) => ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.leafLight, borderRadius: BorderRadius.circular(14)),
          child: Text(
              editing && RepoScope.of(context).myListing!.verified
                  ? 'Saved. Your listing is updated.'
                  : '$_done is submitted for verification. We check your ID and set your price with you, '
                      'usually within 48 hours. Your listing goes live after that.',
              style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),
        if (widget.standalone)
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
      ]);

  Widget _formView(TextTheme t, bool editing) {
    const gap = SizedBox(height: 12);
    final listing = RepoScope.of(context).myListing;
    return Form(
      key: _form,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
        if (!widget.standalone) ...[const PageTitle('Join as a provider'), gap],
        SegmentedButton<ProviderType>(
          segments: const [
            ButtonSegment(value: ProviderType.poojari, label: Text('Poojari')),
            ButtonSegment(value: ProviderType.chef, label: Text('Chef')),
          ],
          selected: {_type},
          onSelectionChanged: editing ? null : (s) => setState(() => _type = s.first),
        ),
        gap,
        TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full name'),
            autofillHints: const [AutofillHints.name],
            validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name.' : null),
        gap,
        TextFormField(controller: _city, decoration: const InputDecoration(labelText: 'City and service area')),
        gap,
        TextFormField(controller: _spec, decoration: InputDecoration(
            labelText: 'Specialities',
            hintText: _type == ProviderType.poojari ? 'Griha pravesham, Rudrabhishekam' : 'Rayalaseema meals, tiffins')),
        gap,
        TextFormField(controller: _lang, decoration: const InputDecoration(labelText: 'Languages', hintText: 'Telugu, Sanskrit')),
        gap,
        TextFormField(controller: _fee, keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
                labelText: _type == ProviderType.chef ? 'Your expected fee per 50 guests' : 'Your expected fee',
                prefixText: '₹ '),
            validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Enter your expected fee.'),
        const SizedBox(height: 6),
        Text(
            listing != null
                ? 'Your current price is ${formatInr(listing.baseFee)}, set by Shubhakaryam. Changing the expected fee asks for a review.'
                : 'Shubhakaryam confirms the final price with you. In high demand your slot is auctioned and you also get half of anything bid above it.',
            style: t.bodySmall),
        gap,
        Text('Available on', style: t.titleSmall),
        Wrap(spacing: 6, children: [
          for (final d in _days)
            FilterChip(label: Text(d), selected: _available.contains(d),
                onSelected: (on) => setState(() => on ? _available.add(d) : _available.remove(d))),
        ]),
        gap,
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickId,
          icon: Icon(_idFile == null ? Icons.upload_file : Icons.check_circle, color: _idFile == null ? null : AppColors.leaf),
          label: Text(_idFile == null ? 'Upload ID proof (Aadhaar or PAN)' : 'ID proof: $_idFile · replace'),
        ),
        Text('JPG, PNG or PDF, up to 5 MB. Only Shubhakaryam staff can see it.', style: t.bodySmall),
        const SizedBox(height: 20),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        FilledButton(onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Saving…' : editing ? 'Save changes' : 'Submit for verification')),
      ]),
    );
  }
}
