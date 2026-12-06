import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';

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
      _error = 'Something went wrong. Check your connection and try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _sendCode() => _run(() async {
        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_phone.text)) {
          throw const AuthException('Enter a valid 10-digit mobile number.');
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
        if (_name.text.trim().isEmpty) throw const AuthException('Enter your name.');
        await _db.from('profiles').update({
          'full_name': _name.text.trim(),
          'phone': _e164,
          'locality': _locality,
        }).eq('id', _db.auth.currentUser!.id);
        if (mounted) ProfileCompleted().dispatch(context);
      });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const gap = SizedBox(height: 14);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 32),
          Text('Shubhakaryam', style: t.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
          Text('Book Pujari & Chefs', style: t.titleMedium),
          const SizedBox(height: 32),
          if (_step == _Step.phone) ...[
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
            ),
            gap,
            FilledButton(onPressed: _busy ? null : _sendCode, child: const Text('Send code')),
          ],
          if (_step == _Step.code) ...[
            Text('Enter the 6-digit code sent to +91 ${_phone.text}.'),
            gap,
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              decoration: const InputDecoration(labelText: 'Code'),
            ),
            gap,
            FilledButton(onPressed: _busy ? null : _verify, child: const Text('Verify')),
            TextButton(
              onPressed: _busy ? null : () => setState(() { _step = _Step.phone; _code.clear(); }),
              child: const Text('Change number'),
            ),
          ],
          if (_step == _Step.details) ...[
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Your name')),
            gap,
            DropdownButtonFormField<String>(
              initialValue: _locality,
              decoration: const InputDecoration(labelText: 'Your area in Kadapa'),
              items: [for (final l in kadapaLocalities) DropdownMenuItem(value: l, child: Text(l))],
              onChanged: (v) => setState(() => _locality = v ?? _locality),
            ),
            const SizedBox(height: 6),
            Text('When you bid, others see only "Family in $_locality", never your name.', style: t.bodySmall),
            gap,
            FilledButton(onPressed: _busy ? null : _saveDetails, child: const Text('Continue')),
          ],
          if (_busy) const Padding(padding: EdgeInsets.only(top: 16), child: Center(child: CircularProgressIndicator())),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ]),
      ),
    );
  }
}

/// Sent up the tree when sign-up details are saved.
class ProfileCompleted extends Notification {}
