import 'package:material_ui/material_ui.dart';

import 'package:url_launcher/url_launcher.dart';

import '../logic/auction_rules.dart';
import '../models/models.dart';
import '../l10n/l10n.dart';
import '../theme.dart';

/// Round face photo; initials when there is no photo or it fails to load.
class ProviderAvatar extends StatelessWidget {
  const ProviderAvatar(this.provider, {super.key, this.radius = 28});
  final ServiceProvider provider;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.avatars[provider.id.hashCode.abs() % AppColors.avatars.length];
    final initials = CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(provider.initials,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: radius * .7)),
    );
    final image = providerImage(provider, size: radius * 2, fallback: initials);
    if (image == null) return initials;
    return Semantics(
      label: context.l.viewPhoto(provider.name),
      image: true,
      child: ClipOval(child: SizedBox.square(dimension: radius * 2, child: image)),
    );
  }
}

/// The provider's photo as an image widget, or null if there is none.
Widget? providerImage(ServiceProvider p, {required double size, required Widget fallback, BoxFit fit = BoxFit.cover}) {
  Widget onError(BuildContext _, Object _, StackTrace? _) => fallback;
  final px = (size * 3).round();
  if (p.photoBytes != null) {
    return Image.memory(p.photoBytes!, fit: fit, cacheWidth: px, errorBuilder: onError);
  }
  final url = p.photoUrl;
  if (url == null) return null;
  if (url.startsWith('asset:')) {
    return Image.asset(url.substring(6), fit: fit, cacheWidth: px, errorBuilder: onError);
  }
  return Image.network(url, fit: fit, cacheWidth: px, errorBuilder: onError,
      loadingBuilder: (c, child, progress) => progress == null ? child : ColoredBox(color: Colors.black12, child: child));
}

/// Large photo at the top of a provider's page; tap to see it full screen.
class ProviderPhotoHeader extends StatelessWidget {
  const ProviderPhotoHeader(this.provider, {super.key});
  final ServiceProvider provider;

  @override
  Widget build(BuildContext context) {
    final img = providerImage(provider, size: 140, fallback: ProviderAvatar(provider, radius: 60));
    if (img == null) return ProviderAvatar(provider, radius: 60);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: Text(provider.name)),
          body: Center(child: InteractiveViewer(
              child: providerImage(provider, size: 400, fallback: const SizedBox(), fit: BoxFit.contain)!)),
        ),
      )),
      child: Semantics(
        label: context.l.viewPhoto(provider.name),
        button: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(width: 120, height: 140, child: img),
        ),
      ),
    );
  }
}

class HighDemandChip extends StatelessWidget {
  const HighDemandChip({super.key, this.label, this.color});
  final String? label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
            color: color ?? AppColors.kumkum, borderRadius: BorderRadius.circular(99)),
        child: Text(label ?? context.l.highDemandChip,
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
    final l = context.l;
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
                    ? l.newNotRated
                    : l.ratingLine('${provider.rating}', provider.completedBookings),
                    style: t.bodySmall?.copyWith(color: muted)),
                if (chip != null) chip! else if (auction != null) const HighDemandChip(),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatInr(auction?.currentPrice ?? provider.baseFee),
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(auction != null ? l.topBid : l.base, style: t.bodySmall?.copyWith(color: muted)),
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
        label: Text(label == null ? phone : context.l.callName(label!, phone)),
        onPressed: () async {
          final ok = await launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));
          if (!ok && context.mounted) showMessage(context, context.l.couldNotDial(phone));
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
    showMessage(context, localizeMessage(context.l, err));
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
