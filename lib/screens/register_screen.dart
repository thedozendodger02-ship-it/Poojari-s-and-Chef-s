import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/rules.dart';
import '../logic/location.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'legal_screen.dart';

/// Register as a provider, edit your listing, or ([forSomeoneElse]) register
/// a poojari or chef you know for a referral reward. A face photo, an ID
/// proof and the location are always required: families recognise the
/// photo, staff check it against the ID, and the location is where the
/// provider lives.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.standalone = false, this.forSomeoneElse = false});

  /// Opened as its own page (with a back button).
  final bool standalone;

  /// Referral: the details are someone else's, entered on the spot.
  final bool forSomeoneElse;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

enum _Result { submitted, updated, review, referred }

class _RegisterScreenState extends State<RegisterScreen> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController(text: 'Kadapa');
  final _spec = TextEditingController();
  final _lang = TextEditingController();
  final _fee = TextEditingController(text: '4000');
  final _exp = TextEditingController();
  // A poojari's own dakshina for each pooja he does (new listings only;
  // afterwards he changes it in "Poojas and dakshina").
  final Map<String, TextEditingController> _dakshina = {};
  ProviderType _type = ProviderType.poojari;
  final Set<String> _available = {'Sat', 'Sun'};
  String? _idFile;
  bool _wasVerified = false;
  bool _proofChanged = false; // new photo, ID or location on this visit
  String? _doneName;
  int _doneReward = 0;
  _Result? _result;
  String? _error;
  bool _busy = false;
  bool _locating = false;
  bool _prefilled = false;

  // Referral only: kept here until submit.
  Uint8List? _refPhoto;
  String _refPhotoName = 'photo.jpg';
  Uint8List? _refId;
  GeoPoint? _refLocation;
  bool _consent = false;

  bool get _refer => widget.forSomeoneElse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    if (_refer) return;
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
    _exp.text = '${l.experienceYears ?? ''}';
    _type = l.type;
    _available..clear()..addAll(l.availableDays);
    if (l.idProofPath != null) _idFile = context.l.idUploadedShort;
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _city, _spec, _lang, _fee, _exp, ..._dakshina.values]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------- photo, ID, location
  Future<void> _pickPhoto(ImageSource source) async {
    final repo = RepoScope.of(context);
    final l = context.l;
    final XFile? f;
    try {
      f = await ImagePicker().pickImage(source: source, maxWidth: 800, imageQuality: 80,
          preferredCameraDevice: _refer ? CameraDevice.rear : CameraDevice.front);
    } on PlatformException {
      if (mounted) showMessage(context, l.genericError);
      return;
    }
    if (f == null || !mounted) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    if (_refer) {
      setState(() {
        _refPhoto = bytes;
        _refPhotoName = f!.name;
      });
      return;
    }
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
    if (_refer) {
      setState(() {
        _refId = bytes;
        _idFile = f.name;
      });
      return;
    }
    if (await _upload(() => repo.uploadIdProof(bytes, f.name), l.idUploadedMsg)) {
      setState(() => _idFile = f.name);
    }
  }

  Future<void> _takeLocation() async {
    final repo = RepoScope.of(context);
    final l = context.l;
    setState(() => _locating = true);
    GeoPoint? point;
    String? problem;
    try {
      point = await captureLocation();
      if (point.mocked) problem = l.locMocked;
    } on LocationException catch (e) {
      problem = locationMessage(l, e.problem);
    } catch (_) {
      problem = l.locFailed;
    }
    if (!mounted) return;
    setState(() => _locating = false);
    if (problem != null || point == null) {
      showMessage(context, problem ?? l.locFailed);
      return;
    }
    final p = point;
    if ((p.accuracyM ?? 0) > 100) showMessage(context, l.locationRough(p.accuracyM!));
    if (_refer) {
      if (!p.inIndia) {
        showMessage(context, l.msgLocationIndia);
        return;
      }
      setState(() => _refLocation = p);
      return;
    }
    await _upload(() => repo.setMyLocation(p), null);
  }

  Future<bool> _upload(Future<String?> Function() job, String? success) async {
    setState(() => _busy = true);
    final ok = await runAction(context, job, success: success);
    if (!mounted) return ok;
    setState(() {
      _busy = false;
      if (ok) _proofChanged = true;
    });
    return ok;
  }

  GeoPoint? _location() {
    if (_refer) return _refLocation;
    final repo = RepoScope.of(context);
    final listing = repo.myListing;
    return repo.pendingLocation ?? (listing == null ? null : repo.privateInfo[listing.id]?.location);
  }

  // ---------------------------------------------------------------- dakshina
  /// Asked when a poojari listing is new (his own, or one referred).
  bool _asksDakshina(ServiceProvider? listing) =>
      _type == ProviderType.poojari && (_refer || listing == null || listing.type != ProviderType.poojari);

  Map<String, int> get _poojaDakshina => {
        for (final e in _dakshina.entries)
          if ((int.tryParse(e.value.text) ?? 0) > 0) e.key: int.parse(e.value.text),
      };

  List<Widget> _dakshinaFields(TextTheme t, AppLocalizations l) {
    final repo = RepoScope.of(context);
    return [
      Text(_refer ? l.theirDakshinaTitle : l.yourDakshinaTitle, style: t.titleSmall),
      Text(l.dakshinaRegisterHelp, style: t.bodySmall),
      const SizedBox(height: 6),
      for (final p in repo.poojaTypes)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Expanded(child: Text(p.name)),
            SizedBox(
              width: 120,
              child: TextField(
                key: ValueKey('dakshina-${p.key}'),
                controller: _dakshina.putIfAbsent(p.key, TextEditingController.new),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(prefixText: '₹ ', isDense: true),
              ),
            ),
          ]),
        ),
    ];
  }

  // ---------------------------------------------------------------- submit
  Future<void> _submit() async {
    final repo = RepoScope.of(context);
    final l = context.l;
    final listing = repo.myListing;
    final formOk = _form.currentState!.validate();
    final hasPhoto = _refer ? _refPhoto != null : repo.pendingPhoto != null || (listing?.hasPhoto ?? false);
    final hasId = _refer ? _refId != null : repo.hasPendingIdProof || listing?.idProofPath != null;
    setState(() => _error = !hasPhoto
        ? l.photoRequired
        : !hasId
            ? l.idRequired
            : _location() == null
                ? l.locationRequired
                : (_refer || listing == null) && !_consent
                    ? (_refer ? l.consentRequired : l.providerTermsRequired)
                    : null);
    if (!formOk || _error != null) return;
    final poojaDakshina = _poojaDakshina;
    if (_asksDakshina(listing) && poojaDakshina.isEmpty) {
      setState(() => _error = l.msgDakshinaOnePooja);
      return;
    }

    var name = _name.text.trim();
    if (_type == ProviderType.chef && !name.startsWith('Chef')) name = 'Chef $name';
    final fee = _asksDakshina(listing)
        ? poojaDakshina.values.reduce((a, b) => a < b ? a : b)
        : _type == ProviderType.poojari
            ? listing!.baseFee
            : int.parse(_fee.text);
    final specialities = _spec.text.trim().isEmpty ? 'General' : _spec.text.trim();
    final languages = _lang.text.trim().isEmpty ? 'Telugu' : _lang.text.trim();
    setState(() => _busy = true);
    final String? err;
    if (_refer) {
      err = await repo.referProvider(ReferralDraft(
        type: _type, name: name, phone: digits10(_phone.text), specialities: specialities, languages: languages,
        expectedFee: fee, availableDays: {..._available}, photo: _refPhoto!, photoName: _refPhotoName,
        idProof: _refId!, idProofName: _idFile ?? 'id.jpg', location: _refLocation!,
        dakshina: poojaDakshina,
      ));
    } else {
      err = await repo.registerProvider(ServiceProvider(
        id: repo.me?.id ?? '', type: _type, name: name, specialities: specialities, languages: languages,
        city: _city.text.trim(), baseFee: fee, expectedFee: fee, availableDays: {..._available},
        experienceYears: int.tryParse(_exp.text),
      ));
      if (err == null && listing == null) await repo.acceptTerms(provider: true);
      final id = repo.myListing?.id;
      if (err == null && id != null && _asksDakshina(listing)) {
        for (final e in poojaDakshina.entries) {
          await repo.setDakshina(id, e.key, e.value, null);
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err != null) {
        _error = localizeMessage(l, err);
        return;
      }
      _doneName = name;
      _doneReward = repo.rules.referralReward(_type);
      _result = _refer
          ? _Result.referred
          : !_wasVerified
              ? _Result.submitted
              : _proofChanged ? _Result.review : _Result.updated;
    });
  }

  void _reset() => setState(() {
        _result = null;
        _error = null;
        for (final c in [_name, _phone, _spec, _lang]) {
          c.clear();
        }
        _refPhoto = null;
        _refId = null;
        _idFile = null;
        _refLocation = null;
        _consent = false;
      });

  // ---------------------------------------------------------------- views
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final editing = !_refer && RepoScope.of(context).myListing != null;
    final body = _result != null ? _doneView(l) : _formView(t, l, editing);
    if (!widget.standalone) return body;
    final title = _refer ? l.referScreenTitle : editing ? l.myListing : l.joinProvider;
    return Scaffold(appBar: AppBar(title: Text(title)), body: body);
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
                _Result.referred => _doneReward > 0
                    ? l.referDone(_doneName!, formatInr(_doneReward))
                    : l.referDoneNoReward(_doneName!),
              },
              style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),
        if (_result == _Result.referred)
          OutlinedButton(onPressed: _reset, child: Text(l.registerAnother)),
        const SizedBox(height: 8),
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

  Widget _locationSection(TextTheme t, AppLocalizations l) {
    final loc = _location();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.locationTitle, style: t.titleSmall),
      const SizedBox(height: 4),
      Text(_refer ? l.locationNoteRefer : l.locationNoteSelf, style: t.bodySmall),
      const SizedBox(height: 6),
      if (loc != null)
        Row(children: [
          const Icon(Icons.location_on, color: AppColors.leaf),
          const SizedBox(width: 6),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.locationSaved(loc.accuracyM ?? 0),
                style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w700)),
            Text(loc.label, style: t.bodySmall),
          ])),
          TextButton(
            onPressed: () => launchUrl(loc.mapLink, mode: LaunchMode.externalApplication),
            child: Text(l.openMap),
          ),
        ]),
      OutlinedButton.icon(
        onPressed: _busy || _locating ? null : _takeLocation,
        icon: _locating
            ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.my_location),
        label: Text(_locating ? l.gettingLocation : loc == null ? l.takeLocation : l.retakeLocation),
      ),
    ]);
  }

  Widget _formView(TextTheme t, AppLocalizations l, bool editing) {
    const gap = SizedBox(height: 12);
    final repo = RepoScope.of(context);
    final listing = _refer ? null : repo.myListing;
    final reward = repo.rules.referralReward(_type);
    return Form(
      key: _form,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
        if (!widget.standalone) ...[PageTitle(_refer ? l.referScreenTitle : l.joinProvider), gap],
        if (_refer) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.saffronLight, borderRadius: BorderRadius.circular(12)),
            child: Text(reward > 0 ? l.referBanner(formatInr(reward)) : l.referBannerNoReward,
                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
          ),
          gap,
        ],
        SegmentedButton<ProviderType>(
          segments: [
            ButtonSegment(value: ProviderType.poojari, label: Text(l.typePoojari)),
            ButtonSegment(value: ProviderType.chef, label: Text(l.typeChef)),
          ],
          selected: {_type},
          onSelectionChanged: editing ? null : (s) => setState(() => _type = s.first),
        ),
        const SizedBox(height: 16),
        Text(_refer ? l.theirPhoto : l.yourPhoto, style: t.titleSmall),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _photoPreview(listing, _refer ? _refPhoto : repo.pendingPhoto),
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
            Text(_refer ? l.theirPhotoNote : l.photoNote, style: t.bodySmall),
          ])),
        ]),
        const SizedBox(height: 16),
        TextFormField(controller: _name, decoration: InputDecoration(labelText: _refer ? l.theirName : l.fullName),
            autofillHints: _refer ? null : const [AutofillHints.name],
            onChanged: (_) => setState(() {}), // initials in the preview
            validator: (v) => (v ?? '').trim().isEmpty ? l.enterName : null),
        gap,
        if (_refer) ...[
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
            decoration: InputDecoration(labelText: l.theirPhone, prefixText: '+91 ', helperText: l.theirPhoneHelp),
            validator: (v) => isValidMobile(v ?? '') ? null : l.invalidPhone,
          ),
          gap,
        ] else ...[
          TextFormField(controller: _city, decoration: InputDecoration(labelText: l.cityArea)),
          gap,
        ],
        TextFormField(controller: _spec, decoration: InputDecoration(
            labelText: l.specialities,
            hintText: _type == ProviderType.poojari ? l.specHintPoojari : l.specHintChef)),
        gap,
        TextFormField(controller: _lang, decoration: InputDecoration(labelText: l.languagesLabel, hintText: l.languagesHint)),
        gap,
        if (_type == ProviderType.chef) ...[
          TextFormField(controller: _fee, keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l.usualPerPlate, prefixText: '₹ '),
              validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : l.feeRequired),
          if (listing != null) ...[
            const SizedBox(height: 6),
            Text(l.currentPriceNote(formatInr(listing.baseFee)), style: t.bodySmall),
          ],
        ] else if (_asksDakshina(listing))
          ..._dakshinaFields(t, l)
        else
          Text(l.changeDakshinaLater, style: t.bodySmall),
        gap,
        if (!_refer) ...[
          TextFormField(controller: _exp, keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
              decoration: InputDecoration(labelText: l.experienceLabel)),
          gap,
        ],
        Text(l.availableOn, style: t.titleSmall),
        Wrap(spacing: 6, children: [
          for (final d in _days)
            FilterChip(label: Text(dayLabel(l, d)), selected: _available.contains(d),
                onSelected: (on) => setState(() => on ? _available.add(d) : _available.remove(d))),
        ]),
        gap,
        _locationSection(t, l),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickId,
          icon: Icon(_idFile == null ? Icons.upload_file : Icons.check_circle, color: _idFile == null ? null : AppColors.leaf),
          label: Text(_idFile == null ? l.uploadId : l.idUploadedFile(_idFile!)),
        ),
        Text(l.idNote, style: t.bodySmall),
        // Referral: the person agreed to be listed. Own new listing: the
        // provider terms (commission on chef bookings, conduct).
        if (_refer || listing == null) ...[
          gap,
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _consent,
            onChanged: (v) => setState(() => _consent = v ?? false),
            title: Text(_refer ? l.consentLabel : l.providerTermsLabel),
            subtitle: _refer
                ? null
                : Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 36)),
                      onPressed: () => openLegal(context, LegalDoc.terms),
                      child: Text(l.termsTitle),
                    ),
                  ),
          ),
        ],
        const SizedBox(height: 20),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        FilledButton(onPressed: _busy ? null : _submit,
            child: Text(_busy
                ? l.saving
                : _refer ? l.submitReferral : editing ? l.saveChanges : l.submitVerify)),
      ]),
    );
  }
}
