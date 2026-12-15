import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// The terms and privacy policy, from assets/legal/ (the same text is
/// published on the website by tool/legal_site.py).
enum LegalDoc { terms, privacy }

Future<String> loadLegalText(LegalDoc doc) async {
  final details = jsonDecode(await rootBundle.loadString('assets/legal/details.json')) as Map<String, dynamic>;
  var text = await rootBundle.loadString('assets/legal/${doc.name}.md');
  details.forEach((k, v) => text = text.replaceAll('{{$k}}', '$v'));
  return text;
}

/// Renders the small markdown subset the legal files use: "# ", "## ",
/// "- " and paragraphs.
List<Widget> legalWidgets(BuildContext context, String md) {
  final t = Theme.of(context).textTheme;
  return [
    for (final line in md.split('\n'))
      if (line.trim().isEmpty)
        const SizedBox(height: 6)
      else if (line.startsWith('# '))
        Text(line.substring(2), style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800))
      else if (line.startsWith('## '))
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 2),
          child: Text(line.substring(3), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        )
      else if (line.startsWith('- '))
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('•  '),
            Expanded(child: Text(line.substring(2))),
          ]),
        )
      else
        Text(line),
  ];
}

class LegalScreen extends StatelessWidget {
  const LegalScreen(this.doc, {super.key});
  final LegalDoc doc;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(doc == LegalDoc.terms ? l.termsTitle : l.privacyTitle)),
      body: FutureBuilder<String>(
        future: loadLegalText(doc),
        builder: (context, s) => !s.hasData
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
                if (context.isTelugu) Text(l.legalInEnglish, style: TextStyle(color: AppColors.saffronDark)),
                ...legalWidgets(context, s.data!),
              ]),
      ),
    );
  }
}

void openLegal(BuildContext context, LegalDoc doc) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LegalScreen(doc)));

/// Shown before the app until the signed-in person agrees to the current
/// terms and privacy policy (again whenever [termsVersion] changes).
class TermsGate extends StatefulWidget {
  const TermsGate({super.key});
  @override
  State<TermsGate> createState() => _TermsGateState();
}

class _TermsGateState extends State<TermsGate> {
  bool _adult = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final repo = RepoScope.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Text(l.appName, style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.kumkum)),
          const SizedBox(height: 12),
          Text(repo.me?.termsVersion == null ? l.termsGateTitle : l.termsChangedTitle, style: t.titleLarge),
          const SizedBox(height: 8),
          Text(l.termsGateBody),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.description_outlined),
            label: Text(l.termsTitle),
            onPressed: () => openLegal(context, LegalDoc.terms),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.privacy_tip_outlined),
            label: Text(l.privacyTitle),
            onPressed: () => openLegal(context, LegalDoc.privacy),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _adult,
            onChanged: (v) => setState(() => _adult = v ?? false),
            title: Text(l.termsAgreeLabel),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: !_adult || _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    await runAction(context, repo.acceptTerms);
                    if (mounted) setState(() => _busy = false);
                  },
            child: Text(l.termsAgreeBtn),
          ),
          TextButton(onPressed: repo.signOut, child: Text(l.signOut)),
        ]),
      ),
    );
  }
}

/// Account → Delete my account: two clear steps, then the account is gone.
Future<void> confirmDeleteAccount(BuildContext context) async {
  final l = context.l;
  final repo = RepoScope.read(context);
  final first = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.deleteAccountQ),
      content: Text(repo.myListing != null ? '${l.deleteAccountBody}\n\n${l.deleteAccountProvider}' : l.deleteAccountBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keep)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44), backgroundColor: AppColors.kumkum),
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.deleteAccountBtn),
        ),
      ],
    ),
  );
  if (first != true || !context.mounted) return;
  final sure = await showDialog<bool>(context: context, builder: (_) => const _TypeDeleteDialog());
  if (sure != true || !context.mounted) return;
  await runAction(context, repo.deleteMyAccount, success: l.accountDeleted);
}

class _TypeDeleteDialog extends StatefulWidget {
  const _TypeDeleteDialog();
  @override
  State<_TypeDeleteDialog> createState() => _TypeDeleteDialogState();
}

class _TypeDeleteDialogState extends State<_TypeDeleteDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Text(l.deleteAccountTypeTitle),
      content: TextField(
        controller: _c,
        autofocus: true,
        decoration: InputDecoration(labelText: l.deleteAccountTypeLabel),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.keep)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44), backgroundColor: AppColors.kumkum),
          onPressed: _c.text.trim().toUpperCase() == 'DELETE' ? () => Navigator.pop(context, true) : null,
          child: Text(l.deleteAccountBtn),
        ),
      ],
    );
  }
}
