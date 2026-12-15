import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../logic/rules.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'legal_screen.dart';
import 'register_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final me = repo.me;
    final listing = repo.myListing;
    final l = context.l;
    final rw = repo.rules;
    final topReward = rw.referralRewardPoojari > rw.referralRewardChef ? rw.referralRewardPoojari : rw.referralRewardChef;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      PageTitle(l.account),
      const SizedBox(height: 8),
      Card(
        child: ListTile(
          leading: listing != null ? ProviderAvatar(listing, radius: 22) : const CircleAvatar(child: Icon(Icons.person)),
          title: Text(me?.name.isNotEmpty == true ? me!.name : l.signedIn),
          subtitle: Text([me?.phone, if (me?.locality != null) areaName(context, me!.locality!)].whereType<String>().join(' · ')),
          trailing: StatusChip(repo.role.tr(l), good: repo.role.isAdmin),
        ),
      ),
      // Anyone can register a poojari or chef they know.
      const SizedBox(height: 12),
      Card(
        color: AppColors.saffronLight,
        child: ListTile(
          leading: const Icon(Icons.volunteer_activism, color: AppColors.maroon),
          title: Text(topReward > 0 ? l.referEarnTitle(formatInr(topReward)) : l.referTitleNoReward,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800)),
          subtitle: Text(topReward > 0 ? l.referPitch(formatInr(topReward)) : l.referPitchNoReward,
              style: const TextStyle(color: Colors.black87)),
          trailing: const Icon(Icons.chevron_right, color: Colors.black87),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const RegisterScreen(standalone: true, forSomeoneElse: true))),
        ),
      ),
      if (repo.myReferredProviders.isNotEmpty) const _MyReferrals(),
      SectionTitle(l.workWithUs),
      Card(
        child: ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: Text(listing == null ? l.registerAsProvider : l.editMyListing),
          subtitle: Text(listing == null
              ? l.registerPitch
              : listing.verified ? l.liveAs(listing.type.tr(l)) : l.underReview),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen(standalone: true))),
        ),
      ),
      SectionTitle(l.help),
      Card(
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.support_agent),
            title: Text(l.support),
            subtitle: Text(l.supportText(supportPhone)),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l.termsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openLegal(context, LegalDoc.terms),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l.privacyTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openLegal(context, LegalDoc.privacy),
          ),
          // Shown, not switchable: the language is chosen once, at the start.
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l.language),
            subtitle: Text(l.languageFixed),
            trailing: Text(context.isTelugu ? 'తెలుగు' : 'English',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          icon: const Icon(Icons.delete_forever_outlined),
          label: Text(l.deleteAccount),
          onPressed: () => confirmDeleteAccount(context),
        ),
      ),
      if (repo.isDemo) ...[
        SectionTitle(l.demoViewAs),
        Text(l.demoNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (key, label) in [
            ('customer', l.roleCustomer),
            ('poojari', l.typePoojari),
            ('chef', '${l.typeChef} 1'),
            ('chef2', '${l.typeChef} 2'),
            ('admin', l.roleAdmin),
            ('super', l.roleSuperAdmin),
          ])
            ChoiceChip(
              label: Text(label),
              selected: repo.demoPersona == key,
              onSelected: (_) => repo.switchDemoPersona(key),
            ),
        ]),
      ] else ...[
        const SizedBox(height: 24),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(l.signOut),
          onPressed: repo.signOut,
        ),
      ],
    ]);
  }
}

/// People this user registered, what each reward is waiting for, and the
/// UPI ID rewards are sent to.
class _MyReferrals extends StatelessWidget {
  const _MyReferrals();

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final rewards = {for (final r in repo.myRewards) r.providerId: r};
    int total(ReferralStatus s) => repo.myRewards.where((r) => r.status == s).fold(0, (a, r) => a + r.amount);
    final earned = total(ReferralStatus.earned) + total(ReferralStatus.paid);
    final upi = repo.me?.upiId;

    String status(ServiceProvider p) {
      final r = rewards[p.id];
      if (r == null) return p.verified ? l.refApproved : l.refWaitingApproval;
      return switch (r.status) {
        ReferralStatus.pending => p.verified ? l.refWaitingBooking : l.refWaitingApproval,
        ReferralStatus.earned => l.refEarned(formatInr(r.amount)),
        ReferralStatus.paid => l.refPaid(formatInr(r.amount)),
        ReferralStatus.cancelled => l.refCancelled,
      };
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l.myReferrals),
      Text(l.refSummary(formatInr(earned), formatInr(total(ReferralStatus.paid))),
          style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Card(
        child: Column(children: [
          for (final p in repo.myReferredProviders)
            ListTile(
              leading: ProviderAvatar(p, radius: 22),
              title: Text(p.name),
              subtitle: Text(status(p)),
              trailing: switch (rewards[p.id]?.status) {
                ReferralStatus.earned || ReferralStatus.paid => const Icon(Icons.check_circle, color: AppColors.leaf),
                _ => null,
              },
            ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: Text(l.upiTitle),
            subtitle: Text(upi ?? l.upiNotSet,
                style: upi == null ? const TextStyle(color: AppColors.kumkum, fontWeight: FontWeight.w600) : null),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () async {
              final v = await showDialog<String>(context: context, builder: (_) => _UpiDialog(upi));
              if (v != null && context.mounted) await runAction(context, () => repo.setUpiId(v), success: l.upiSaved);
            },
          ),
        ]),
      ),
    ]);
  }
}

class _UpiDialog extends StatefulWidget {
  const _UpiDialog(this.current);
  final String? current;
  @override
  State<_UpiDialog> createState() => _UpiDialogState();
}

class _UpiDialogState extends State<_UpiDialog> {
  late final _c = TextEditingController(text: widget.current ?? '');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Text(l.upiTitle),
      content: TextField(controller: _c, autofocus: true, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'name@okaxis')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _c.text.trim()), child: Text(l.save)),
      ],
    );
  }
}
