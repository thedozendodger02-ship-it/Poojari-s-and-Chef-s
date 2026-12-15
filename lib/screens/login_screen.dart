import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import 'legal_screen.dart';

/// Phone number + SMS code sign-in, then name and locality once.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum _Step { phone, code, details }

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();
  String _locality = kadapaLocalities.first;
  _Step _step = _Step.phone;
  bool _busy = false;
  String? _error;

  SupabaseClient get _db => Supabase.instance.client;
  String get _e164 => '+91${_phone.text}';

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() job) async {
    setState(() { _busy = true; _error = null; });
    try {
      await job();
    } on AuthException catch (e) {
      _error = e.message;
    } on PostgrestException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'genericError';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _sendCode() => _run(() async {
        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_phone.text)) {
          throw const AuthException('invalidPhone');
        }
        await _db.auth.signInWithOtp(phone: _e164);
        _step = _Step.code;
      });

  Future<void> _verify() => _run(() async {
        await _db.auth.verifyOTP(type: OtpType.sms, phone: _e164, token: _code.text.trim());
        final me = await _db.from('profiles').select('full_name').eq('id', _db.auth.currentUser!.id).maybeSingle();
        if ((me?['full_name'] as String? ?? '').isEmpty) _step = _Step.details;
        // Otherwise the auth listener in main.dart opens the app.
      });

  Future<void> _saveDetails() => _run(() async {
        if (_name.text.trim().isEmpty) throw const AuthException('enterName');
        await _db.from('profiles').update({
          'full_name': _name.text.trim(),
          'phone': _e164,
          'locality': _locality,
          'language': appLanguage, // fixed from now on
        }).eq('id', _db.auth.currentUser!.id);
        if (mounted) ProfileCompleted().dispatch(context);
      });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = context.l;
    const gap = SizedBox(height: 14);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 32),
          Text(l.appName, style: t.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
          Text(l.tagline, style: t.titleMedium),
          const SizedBox(height: 32),
          if (_step == _Step.phone) ...[
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              decoration: InputDecoration(labelText: l.mobileNumber, prefixText: '+91 '),
            ),
            gap,
            FilledButton(onPressed: _busy ? null : _sendCode, child: Text(l.sendCode)),
            const SizedBox(height: 8),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(l.loginAgreePrefix, style: t.bodySmall),
              TextButton(
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), minimumSize: const Size(44, 36)),
                onPressed: () => openLegal(context, LegalDoc.terms),
                child: Text(l.termsTitle),
              ),
              Text(l.andWord, style: t.bodySmall),
              TextButton(
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), minimumSize: const Size(44, 36)),
                onPressed: () => openLegal(context, LegalDoc.privacy),
                child: Text(l.privacyTitle),
              ),
            ]),
          ],
          if (_step == _Step.code) ...[
            Text(l.enterCode(_phone.text)),
            gap,
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              decoration: InputDecoration(labelText: l.code),
            ),
            gap,
            FilledButton(onPressed: _busy ? null : _verify, child: Text(l.verify)),
            TextButton(
              onPressed: _busy ? null : () => setState(() { _step = _Step.phone; _code.clear(); }),
              child: Text(l.changeNumber),
            ),
          ],
          if (_step == _Step.details) ...[
            TextField(controller: _name, decoration: InputDecoration(labelText: l.yourName)),
            gap,
            DropdownButtonFormField<String>(
              initialValue: _locality,
              decoration: InputDecoration(labelText: l.yourArea),
              items: [for (final a in kadapaLocalities) DropdownMenuItem(value: a, child: Text(areaName(context, a)))],
              onChanged: (v) => setState(() => _locality = v ?? _locality),
            ),
            gap,
            FilledButton(onPressed: _busy ? null : _saveDetails, child: Text(l.continueBtn)),
          ],
          if (_busy) const Padding(padding: EdgeInsets.only(top: 16), child: Center(child: CircularProgressIndicator())),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(switch (_error!) {
                'genericError' => l.genericError,
                'invalidPhone' => l.invalidPhone,
                'enterName' => l.enterName,
                final e => localizeMessage(l, e),
              }, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ]),
      ),
    );
  }
}

/// Sent up the tree when sign-up details are saved.
class ProfileCompleted extends Notification {}
