import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'data/booking_repository.dart';
import 'data/supabase_repository.dart';
import 'l10n/l10n.dart';
import 'language.dart';
import 'models/models.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadLanguage();
  if (hasBackend) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
    runApp(const ShubhakaryamApp(home: _AuthGate()));
  } else {
    runApp(ShubhakaryamApp(repository: MockBookingRepository()));
  }
}

class ShubhakaryamApp extends StatelessWidget {
  const ShubhakaryamApp({super.key, this.repository, this.home, this.locale});

  /// Demo mode: sample data, no sign-in.
  final BookingRepository? repository;
  final Widget? home;

  /// Fixed language ('te' or 'en'), for tests. Otherwise the saved choice,
  /// and the language picker until there is one.
  final String? locale;

  @override
  Widget build(BuildContext context) {
    Widget app(String? lang) => MaterialApp(
          onGenerateTitle: (c) => c.l.appName,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          locale: Locale(lang ?? 'te'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: lang == null ? const LanguagePickerScreen() : home ?? const HomeShell(),
        );
    final Widget root;
    if (locale != null) {
      appLanguage = locale!;
      root = app(locale);
    } else {
      root = ValueListenableBuilder<String?>(valueListenable: appLocale, builder: (_, lang, _) => app(lang));
    }
    return repository == null ? root : RepoScope(notifier: repository!, child: root);
  }
}

/// Shows sign-in until there is a session with a completed profile, then the app.
class _AuthGate extends StatefulWidget {
  const _AuthGate();
  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  SupabaseClient get _db => Supabase.instance.client;
  SupabaseBookingRepository? _repo;
  bool _profileDone = false;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _check();
    _authSub = _db.auth.onAuthStateChange.listen((_) => _check());
  }

  Future<void> _check() async {
    final user = _db.auth.currentUser;
    var done = false;
    if (user != null) {
      try {
        final me = await _db.from('profiles').select('full_name, language').eq('id', user.id).maybeSingle();
        done = (me?['full_name'] as String? ?? '').isNotEmpty;
        // A returning user on a new phone gets the language they chose at sign-up.
        final lang = me?['language'] as String?;
        if (done && lang != null && lang != appLocale.value) await chooseLanguage(lang);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _profileDone = done;
      if (done && _repo == null) _repo = SupabaseBookingRepository(_db);
      if (!done) {
        _repo?.dispose();
        _repo = null;
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _repo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_profileDone || _repo == null) {
      return NotificationListener<ProfileCompleted>(
        onNotification: (_) { _check(); return true; },
        child: const LoginScreen(),
      );
    }
    return RepoScope(notifier: _repo!, child: const HomeShell());
  }
}

/// Makes the repository available to every screen and rebuilds them when
/// bids or providers change.
class RepoScope extends InheritedNotifier<BookingRepository> {
  const RepoScope({super.key, required super.notifier, required super.child});

  static BookingRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RepoScope>()!.notifier!;

  /// Without listening for changes (for initState and callbacks).
  static BookingRepository read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RepoScope>()!.notifier!;
}
