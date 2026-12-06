import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/models.dart';
import 'theme.dart';

/// The app's language: 'te' or 'en'. Chosen once, on the first screen, and
/// not offered again. Once signed in, the language saved on the profile wins,
/// so a new phone uses the same language.
final appLocale = ValueNotifier<String?>(null);

const _key = 'language';

Future<void> loadLanguage() async {
  final saved = (await SharedPreferences.getInstance()).getString(_key);
  if (saved == 'te' || saved == 'en') _apply(saved!);
}

Future<void> chooseLanguage(String code) async {
  if (code != 'te' && code != 'en') return;
  _apply(code);
  await (await SharedPreferences.getInstance()).setString(_key, code);
}

void _apply(String code) {
  appLanguage = code;
  appLocale.value = code;
}

/// First screen on a new install. Both languages are shown side by side so
/// anyone can read it.
class LanguagePickerScreen extends StatelessWidget {
  const LanguagePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget choice(String code, String big, String small) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(76)),
            onPressed: () => chooseLanguage(code),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(big, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              Text(small, style: const TextStyle(fontSize: 13)),
            ]),
          ),
        );
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(28), children: [
          const SizedBox(height: 40),
          Text('శుభకార్యం', textAlign: TextAlign.center,
              style: t.headlineLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.maroon)),
          Text('Shubhakaryam', textAlign: TextAlign.center, style: t.titleMedium),
          const SizedBox(height: 40),
          Text('మీ భాషను ఎంచుకోండి', textAlign: TextAlign.center, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          Text('Choose your language', textAlign: TextAlign.center, style: t.titleMedium),
          const SizedBox(height: 24),
          choice('te', 'తెలుగు', 'Telugu'),
          choice('en', 'English', 'ఇంగ్లీష్'),
          const SizedBox(height: 12),
          Text('ఇది తర్వాత మార్చలేరు.\nThis cannot be changed later.',
              textAlign: TextAlign.center, style: t.bodySmall),
        ]),
      ),
    );
  }
}
