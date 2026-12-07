import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../main.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'chef_request_screen.dart';

/// Bell with the number of unread notifications.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final n = repo.unreadCount;
    return IconButton(
      tooltip: context.l.notificationsTitle,
      icon: Badge(isLabelVisible: n > 0, label: Text('$n'), child: const Icon(Icons.notifications_outlined)),
      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final List<String> _unread;

  @override
  void initState() {
    super.initState();
    final repo = RepoScope.read(context);
    // Remember which were new, so they stay highlighted on this visit.
    _unread = [for (final n in repo.notifications) if (!n.read) n.id];
    repo.markNotificationsRead();
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final list = repo.notifications;
    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: list.isEmpty
          ? Padding(padding: const EdgeInsets.all(16), child: EmptyNote(l.noNotifications))
          : ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final n = list[i];
                final request = n.refId == null ? null : repo.chefRequest(n.refId!);
                return ListTile(
                  leading: Icon(_icon(n.kind), color: Theme.of(context).colorScheme.primary),
                  title: Text(notificationText(l, n, repo.poojaName),
                      style: TextStyle(fontWeight: _unread.contains(n.id) ? FontWeight.w800 : FontWeight.w500)),
                  subtitle: Text(formatSlot(n.createdAt)),
                  onTap: request == null
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => request.customerId == repo.me?.id
                          ? ChefRequestDetailScreen(requestId: request.id)
                          : ChefQuoteScreen(requestId: request.id))),
                );
              },
            ),
    );
  }

  IconData _icon(String kind) => switch (kind) {
        'chef_selected' || 'booking_confirmed' => Icons.check_circle_outline,
        'chef_not_selected' || 'booking_declined' || 'chef_request_cancelled' => Icons.info_outline,
        'quote_received' => Icons.request_quote_outlined,
        'chef_request_new' => Icons.restaurant_menu,
        'extra_dakshina' => Icons.volunteer_activism_outlined,
        'emergency_accepted' => Icons.bolt,
        _ => Icons.notifications_outlined,
      };
}
