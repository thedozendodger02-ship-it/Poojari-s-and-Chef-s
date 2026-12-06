import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Register as a provider, or edit an existing listing. A face photo and an
/// ID proof are required: families recognise the photo, staff check it
/// against the ID.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.standalone = false});

  /// Opened as its own page (with a back button).
  final bool standalone;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

enum _Result { submitted, updated, review }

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
  bool _wasVerified = false;
  bool _proofChanged = false; // new photo or ID on this visit
  String? _doneName;
  _Result? _result;
  String? _error;
  bool _busy = false;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final repo = RepoScope.of(context);
    final l = repo.myListing;
    if (repo.hasPendingIdProof) _idFile = context.l.idUploadedShort;
    if (l == null) return;
    _wasVerified = l.verified;
    _name.text = l.name;
    _city.text = l.city;
    _spec.text = l.specialities;
    _lang.text = l.languages;
    _fee.text = '${l.expectedFee ?? l.baseFee}';
    _type = l.type;
    _available..clear()..addAll(l.availableDays);
    if (l.idProofPath != null) _idFile = context.l.idUploadedShort;
  }

  @override
  void dispose() {
    for (final c in [_name, _city, _spec, _lang, _fee]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final repo = RepoScope.of(context);
    final l = context.l;
    final XFile? f;
    try {
      f = await ImagePicker().pickImage(
          source: source, maxWidth: 800, imageQuality: 80, preferredCameraDevice: CameraDevice.front);
    } on PlatformException {
      if (mounted) showMessage(context, l.genericError);
      return;
    }
    if (f == null || !mounted) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    await _upload(() => repo.uploadPhoto(bytes, f!.name), l.photoUploaded);
  }

  Future<void> _pickId() async {
    final repo = RepoScope.of(context);
    final l = context.l;
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf']);
    if (f == null || !mounted) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 5 * 1024 * 1024) {
      showMessage(context, l.fileTooBig);
      return;
    }
    if (await _upload(() => repo.uploadIdProof(bytes, f.name), l.idUploadedMsg)) {
      setState(() => _idFile = f.name);
    }
  }

  Future<bool> _upload(Future<String?> Function() job, String success) async {
    setState(() => _busy = true);
    final ok = await runAction(context, job, success: success);
    if (!mounted) return ok;
    setState(() {
      _busy = false;
      if (ok) _proofChanged = true;
    });
    return ok;
  }

  Future<void> _submit() async {
    final repo = RepoScope.of(context);
    final l = context.l;
    final listing = repo.myListing;
    final formOk = _form.currentState!.validate();
    final hasPhoto = repo.pendingPhoto != null || (listing?.hasPhoto ?? false);
    final hasId = repo.hasPendingIdProof || listing?.idProofPath != null;
    setState(() => _error = !hasPhoto ? l.photoRequired : !hasId ? l.idRequired : null);
    if (!formOk || _error != null) return;

    var name = _name.text.trim();
    if (_type == ProviderType.chef && !name.startsWith('Chef')) name = 'Chef $name';
    final fee = int.parse(_fee.text);
    setState(() => _busy = true);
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
      if (err != null) {
        _error = localizeMessage(l, err);
        return;
      }
      _doneName = name;
      _result = !_wasVerified
          ? _Result.submitted
          : _proofChanged ? _Result.review : _Result.updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final editing = RepoScope.of(context).myListing != null;
    final body = _result != null ? _doneView(l) : _formView(t, l, editing);
    if (!widget.standalone) return body;
    return Scaffold(appBar: AppBar(title: Text(editing ? l.myListing : l.joinProvider)), body: body);
  }

  Widget _doneView(AppLocalizations l) => ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.leafLight, borderRadius: BorderRadius.circular(14)),
          child: Text(
              switch (_result!) {
                _Result.updated => l.savedUpdated,
                _Result.review => l.savedReview,
                _Result.submitted => l.submittedNote(_doneName!),
              },
              style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),
        if (widget.standalone)
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.done)),
      ]);

  /// The photo as families will see it, before and after the listing exists.
  Widget _photoPreview(ServiceProvider? listing, Uint8List? pending) {
    final preview = ServiceProvider(
      id: listing?.id ?? 'new',
      type: _type,
      name: _name.text.trim().isEmpty ? '?' : _name.text.trim(),
      specialities: '', languages: '', city: '', baseFee: 0,
      photoUrl: listing?.photoUrl,
      photoBytes: pending ?? listing?.photoBytes,
    );
    return ProviderPhotoHeader(preview);
  }

  Widget _formView(TextTheme t, AppLocalizations l, bool editing) {
    const gap = SizedBox(height: 12);
    final repo = RepoScope.of(context);
    final listing = repo.myListing;
    return Form(
      key: _form,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
        if (!widget.standalone) ...[PageTitle(l.joinProvider), gap],
        SegmentedButton<ProviderType>(
          segments: [
            ButtonSegment(value: ProviderType.poojari, label: Text(l.typePoojari)),
            ButtonSegment(value: ProviderType.chef, label: Text(l.typeChef)),
          ],
          selected: {_type},
          onSelectionChanged: editing ? null : (s) => setState(() => _type = s.first),
        ),
        const SizedBox(height: 16),
        Text(l.yourPhoto, style: t.titleSmall),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _photoPreview(listing, repo.pendingPhoto),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _pickPhoto(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l.takePhoto),
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _pickPhoto(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l.chooseFromGallery),
            ),
            const SizedBox(height: 6),
            Text(l.photoNote, style: t.bodySmall),
          ])),
        ]),
        const SizedBox(height: 16),
        TextFormField(controller: _name, decoration: InputDecoration(labelText: l.fullName),
            autofillHints: const [AutofillHints.name],
            onChanged: (_) => setState(() {}), // initials in the preview
            validator: (v) => (v ?? '').trim().isEmpty ? l.enterName : null),
        gap,
        TextFormField(controller: _city, decoration: InputDecoration(labelText: l.cityArea)),
        gap,
        TextFormField(controller: _spec, decoration: InputDecoration(
            labelText: l.specialities,
            hintText: _type == ProviderType.poojari ? l.specHintPoojari : l.specHintChef)),
        gap,
        TextFormField(controller: _lang, decoration: InputDecoration(labelText: l.languagesLabel, hintText: l.languagesHint)),
        gap,
        TextFormField(controller: _fee, keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
                labelText: _type == ProviderType.chef ? l.expectedFeePer50 : l.expectedFee,
                prefixText: '₹ '),
            validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : l.feeRequired),
        const SizedBox(height: 6),
        Text(
            listing != null
                ? l.currentPriceNote(formatInr(listing.baseFee))
                : l.newPriceNote(100 - repo.rules.platformSharePercent),
            style: t.bodySmall),
        gap,
        Text(l.availableOn, style: t.titleSmall),
        Wrap(spacing: 6, children: [
          for (final d in _days)
            FilterChip(label: Text(dayLabel(l, d)), selected: _available.contains(d),
                onSelected: (on) => setState(() => on ? _available.add(d) : _available.remove(d))),
        ]),
        gap,
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickId,
          icon: Icon(_idFile == null ? Icons.upload_file : Icons.check_circle, color: _idFile == null ? null : AppColors.leaf),
          label: Text(_idFile == null ? l.uploadId : l.idUploadedFile(_idFile!)),
        ),
        Text(l.idNote, style: t.bodySmall),
        const SizedBox(height: 20),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        FilledButton(onPressed: _busy ? null : _submit,
            child: Text(_busy ? l.saving : editing ? l.saveChanges : l.submitVerify)),
      ]),
    );
  }
}
