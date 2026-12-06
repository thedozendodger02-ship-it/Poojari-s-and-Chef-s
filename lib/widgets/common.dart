import 'package:material_ui/material_ui.dart';

import 'package:url_launcher/url_launcher.dart';

import '../logic/auction_rules.dart';
import '../models/models.dart';
import '../theme.dart';

class ProviderAvatar extends StatelessWidget {
  const ProviderAvatar(this.provider, {super.key, this.radius = 26});
  final ServiceProvider provider;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.avatars[provider.id.hashCode.abs() % AppColors.avatars.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(provider.initials,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: radius * .7)),
    );
  }
}

class HighDemandChip extends StatelessWidget {
  const HighDemandChip({super.key, this.label = 'High demand · bidding', this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
            color: color ?? AppColors.kumkum, borderRadius: BorderRadius.circular(99)),
        child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class ProviderTile extends StatelessWidget {
  const ProviderTile({super.key, required this.provider, this.auction, required this.onTap, this.chip});
  final ServiceProvider provider;
  final Auction? auction;
  final VoidCallback onTap;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            ProviderAvatar(provider),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(provider.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(provider.specialities, style: t.bodySmall?.copyWith(color: muted)),
                Text(provider.rating == null
                    ? 'New · not yet rated'
                    : '★ ${provider.rating} · ${provider.completedBookings} bookings',
                    style: t.bodySmall?.copyWith(color: muted)),
                if (chip != null) chip! else if (auction != null) const HighDemandChip(),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatInr(auction?.currentPrice ?? provider.baseFee),
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(auction != null ? 'top bid' : 'base', style: t.bodySmall?.copyWith(color: muted)),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Tap to call. Shown only once a booking is confirmed.
class PhoneButton extends StatelessWidget {
  const PhoneButton(this.phone, {super.key, this.label});
  final String phone;
  final String? label;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 36)),
        icon: const Icon(Icons.call, size: 18),
        label: Text(label == null ? phone : '$label · $phone'),
        onPressed: () async {
          final ok = await launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));
          if (!ok && context.mounted) showMessage(context, 'Could not open the dialer. Call $phone.');
        },
      );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.good = false, this.bad = false});
  final String label;
  final bool good;
  final bool bad;

  @override
  Widget build(BuildContext context) {
    final c = good ? AppColors.leaf : bad ? Theme.of(context).colorScheme.error : AppColors.saffronDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Row(children: [
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          ?trailing,
        ]),
      );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          if (subtitle != null)
            Text(subtitle!, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      );
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );
}

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Runs an action that returns an error message (or null) and shows the result.
Future<bool> runAction(BuildContext context, Future<String?> Function() action, {String? success}) async {
  final err = await action();
  if (!context.mounted) return err == null;
  if (err != null) {
    showMessage(context, err);
  } else if (success != null) {
    showMessage(context, success);
  }
  return err == null;
}

/// Date then time picker, limited to [first]..[last].
Future<DateTime?> pickDateTime(BuildContext context, DateTime initial,
    {required DateTime first, required DateTime last, String timeHelp = 'Time'}) async {
  final d = await showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
  if (d == null || !context.mounted) return null;
  final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial), helpText: timeHelp);
  if (t == null) return null;
  return DateTime(d.year, d.month, d.day, t.hour, t.minute);
}
