import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../data/booking_repository.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// "Ask all poojaris": the family posts one pooja and date; every free
/// poojari who does that pooja replies with his own dakshina within
/// [poojariReplyHours] hours. Only the family sees the replies; no poojari
/// sees another's. The family chooses.
class AskPoojarisScreen extends StatelessWidget {
  const AskPoojarisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final mine = repo.myPoojariRequests;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PageTitle(l.askTitle, subtitle: l.askIntro(poojariReplyHours)),
        const SizedBox(height: 12),
        FilledButton.icon(
          icon: const Icon(Icons.campaign),
          label: Text(l.askNewRequest),
          onPressed: () =>
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NewPoojariRequestScreen())),
        ),
        SectionTitle(l.askMyRequests),
        if (mine.isEmpty) EmptyNote(l.askNoRequests),
        for (final r in mine) _MyRequestCard(r),
      ],
    );
  }
}

class _MyRequestCard extends StatelessWidget {
  const _MyRequestCard(this.r);
  final PoojariRequest r;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final replies = repo.repliesFor(r.id).length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(repo.poojaName(r.poojaType), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text([formatSlot(r.eventAt), areaName(context, r.locality), l.askReplyCount(replies)].join(' · ')),
        trailing: _statusChip(l, r),
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => PoojariRequestDetailScreen(requestId: r.id))),
      ),
    );
  }
}

Widget _statusChip(AppLocalizations l, PoojariRequest r) => StatusChip(
  r.status == ChefRequestStatus.open ? l.askOpen : r.status.tr(l),
  good: r.status == ChefRequestStatus.booked,
  bad: r.status == ChefRequestStatus.cancelled || r.status == ChefRequestStatus.expired,
);

// ============================================================ family: new request
class NewPoojariRequestScreen extends StatefulWidget {
  const NewPoojariRequestScreen({super.key});
  @override
  State<NewPoojariRequestScreen> createState() => _NewPoojariRequestScreenState();
}

class _NewPoojariRequestScreenState extends State<NewPoojariRequestScreen> {
  String? _pooja;
  late DateTime _when;
  String? _locality;
  final _notes = TextEditingController();
  int? _matches;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final t = DateTime.now().add(const Duration(days: 3));
    _when = DateTime(t.year, t.month, t.day, 9);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _locality ??= RepoScope.read(context).me?.locality;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _count() async {
    final p = _pooja;
    if (p == null) return;
    final m = await RepoScope.read(context).matchingPoojaris(p, _when);
    if (mounted && p == _pooja) setState(() => _matches = m.length);
  }

  PoojariRequestDraft? get _draft => _pooja == null || _locality == null
      ? null
      : PoojariRequestDraft(poojaType: _pooja!, eventAt: _when, locality: _locality!, notes: _notes.text);

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    const gap = SizedBox(height: 12);
    final d = _draft;
    final problem = d == null ? null : poojariRequestProblem(d, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(l.askNewRequest)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.askIntro(poojariReplyHours)),
          gap,
          DropdownButtonFormField<String>(
            initialValue: _pooja,
            decoration: InputDecoration(labelText: l.choosePooja),
            items: [for (final t in repo.poojaTypes) DropdownMenuItem(value: t.key, child: Text(t.name))],
            onChanged: (v) {
              setState(() {
                _pooja = v;
                _matches = null;
              });
              _count();
            },
          ),
          gap,
          OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text(l.eventAtLabel(formatSlot(_when))),
            onPressed: () async {
              final now = DateTime.now();
              final t = await pickDateTime(
                context,
                _when,
                first: now,
                last: now.add(const Duration(days: 365)),
                timeHelp: l.muhurthamTime,
              );
              if (t != null) {
                setState(() {
                  _when = t;
                  _matches = null;
                });
                _count();
              }
            },
          ),
          gap,
          DropdownButtonFormField<String>(
            initialValue: _locality,
            decoration: InputDecoration(labelText: l.areaInKadapa),
            items: [for (final a in kadapaLocalities) DropdownMenuItem(value: a, child: Text(areaName(context, a)))],
            onChanged: (v) => setState(() => _locality = v),
          ),
          gap,
          TextField(
            controller: _notes,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(labelText: l.notesLabel, helperText: l.noContactHelp, helperMaxLines: 2),
            onChanged: (_) => setState(() {}),
          ),
          if (_pooja != null && _matches != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _matches == 0 ? l.askNoMatch : l.askWillReach(_matches!),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _matches == 0 ? Theme.of(context).colorScheme.error : AppColors.leaf,
                ),
              ),
            ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(localizeMessage(l, problem), style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          FilledButton(
            onPressed: d == null || problem != null || _matches == 0 || _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    final ok = await runAction(context, () => repo.createPoojariRequest(d));
                    if (!context.mounted) return;
                    setState(() => _busy = false);
                    if (ok) {
                      final sent = repo.myPoojariRequests.firstOrNull;
                      showMessage(context, l.askSent(sent?.invitedCount ?? _matches ?? 0, poojariReplyHours));
                      Navigator.of(context).pop();
                    }
                  },
            child: Text(l.askSend),
          ),
        ],
      ),
    );
  }
}

// ============================================================ family: the replies
class PoojariRequestDetailScreen extends StatefulWidget {
  const PoojariRequestDetailScreen({super.key, required this.requestId});
  final String requestId;
  @override
  State<PoojariRequestDetailScreen> createState() => _PoojariRequestDetailScreenState();
}

class _PoojariRequestDetailScreenState extends State<PoojariRequestDetailScreen> {
  bool _lowestFirst = true;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final r = repo.poojariRequest(widget.requestId);
    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: EmptyNote(l.askNotFound)),
      );
    }
    final now = DateTime.now();
    final replies = [...repo.repliesFor(r.id)];
    if (_lowestFirst) {
      replies.sort((a, b) => a.dakshina.compareTo(b.dakshina));
    } else {
      double rating(PoojariReply q) => repo.provider(q.providerId)?.rating ?? 0;
      replies.sort((a, b) => rating(b).compareTo(rating(a)));
    }
    final open = r.status == ChefRequestStatus.open;
    return Scaffold(
      appBar: AppBar(title: Text(repo.poojaName(r.poojaType))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RequestBox(r),
          SectionTitle(
            l.askRepliesTitle(replies.length),
            trailing: replies.length > 1
                ? SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: true, label: Text(l.askSortDakshina)),
                      ButtonSegment(value: false, label: Text(l.askSortRating)),
                    ],
                    selected: {_lowestFirst},
                    onSelectionChanged: (s) => setState(() => _lowestFirst = s.first),
                  )
                : null,
          ),
          Text(l.askOnlyYouSee, style: t.bodySmall),
          const SizedBox(height: 8),
          if (replies.isEmpty) EmptyNote(r.takesReplies(now) ? l.askWaiting : l.askNoReplies),
          for (final q in replies)
            _ReplyCard(q, selected: r.selectedReplyId == q.id, onChoose: open ? () => _choose(q) : null),
          if (r.status == ChefRequestStatus.booked) ...[
            const SizedBox(height: 8),
            SupportCallButton(note: l.poojariCallNote),
          ],
          if (open) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                final yes = await _ask(context, l.askCancelQ, null, l.cancelRequest);
                if (yes && context.mounted) {
                  await runAction(context, () => repo.cancelPoojariRequest(r.id), success: l.requestCancelled);
                }
              },
              child: Text(l.cancelRequest),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _choose(PoojariReply q) async {
    final repo = RepoScope.read(context);
    final l = context.l;
    final name = repo.provider(q.providerId)?.name ?? '';
    final yes = await _ask(context, l.askChooseQ(name, formatInr(q.dakshina)), l.askChooseBody, l.confirmBtn);
    if (yes && mounted) {
      await runAction(context, () => repo.selectPoojariReply(q.id), success: l.askBookedMsg(name));
    }
  }
}

class _RequestBox extends StatelessWidget {
  const _RequestBox(this.r);
  final PoojariRequest r;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(repo.poojaName(r.poojaType), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                ),
                _statusChip(l, r),
              ],
            ),
            const SizedBox(height: 4),
            Text('${formatSlot(r.eventAt)} · ${areaName(context, r.locality)}'),
            if (r.invitedCount != null) Text(l.askSentTo(r.invitedCount!)),
            if (r.status == ChefRequestStatus.open)
              Text(
                r.takesReplies(now) ? l.askRepliesBy(formatSlot(r.replyDeadline)) : l.askReplyTimeOver,
                style: TextStyle(color: AppColors.saffronDark, fontWeight: FontWeight.w700),
              ),
            if (r.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(l.familyNotes, style: t.bodySmall),
              Text(r.notes, style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReplyCard extends StatelessWidget {
  const _ReplyCard(this.q, {required this.selected, this.onChoose});
  final PoojariReply q;
  final bool selected;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final p = repo.provider(q.providerId);
    if (p == null) return const SizedBox();
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.leaf, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProviderAvatar(p, radius: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      Text(trustLine(l, p), style: t.bodySmall),
                      Wrap(spacing: 4, children: providerTags(context, p)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l.dakshinaLabel, style: t.bodySmall),
                    Text(
                      formatInr(q.dakshina),
                      style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.saffronDark),
                    ),
                  ],
                ),
              ],
            ),
            if (q.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('"${q.note}"', style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            if (selected) ...[const SizedBox(height: 6), StatusChip(l.prSelected, good: true)],
            if (onChoose != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                  onPressed: onChoose,
                  child: Text(l.askChooseBtn),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================ poojari: reply
class PoojariReplyScreen extends StatefulWidget {
  const PoojariReplyScreen({super.key, required this.requestId});
  final String requestId;
  @override
  State<PoojariReplyScreen> createState() => _PoojariReplyScreenState();
}

class _PoojariReplyScreenState extends State<PoojariReplyScreen> {
  final _dakshina = TextEditingController();
  final _note = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _dakshina.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Prefill: his last reply, or his own listed dakshina for that pooja
  /// (the muhurtham-day dakshina on his muhurtham days).
  void _prefill(BookingRepository repo, PoojariRequest r) {
    if (_filled) return;
    _filled = true;
    final mine = repo.myReply(r.id);
    if (mine != null) {
      _dakshina.text = '${mine.dakshina}';
      _note.text = mine.note;
      return;
    }
    final me = repo.myListing;
    if (me == null) return;
    final d = repo.dakshinaFor(me.id).where((x) => x.poojaType == r.poojaType).firstOrNull;
    if (d == null) return;
    final amount = repo.isMuhurtham(me.id, r.eventAt) ? (d.muhurthamDakshina ?? d.dakshina) : d.dakshina;
    _dakshina.text = '$amount';
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    final r = repo.poojariRequest(widget.requestId);
    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: EmptyNote(l.askNotFound)),
      );
    }
    _prefill(repo, r);
    final st = repo.myPoojariInviteStatus(r.id);
    final mine = repo.myReply(r.id);
    final canReply = r.takesReplies(DateTime.now()) && (st == InviteStatus.invited || st == InviteStatus.quoted);
    final amount = int.tryParse(_dakshina.text);
    return Scaffold(
      appBar: AppBar(title: Text(repo.poojaName(r.poojaType))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RequestBox(r),
          const SizedBox(height: 12),
          if (st == InviteStatus.selected) ...[
            _Box(color: AppColors.leaf, text: l.askYouAreBooked(formatInr(mine?.dakshina ?? 0))),
            const SizedBox(height: 8),
            Text(l.confirmedCanCall),
          ] else if (st == InviteStatus.notSelected)
            _Box(color: AppColors.saffronDark, text: l.askNotSelectedBox)
          else if (st == InviteStatus.declined)
            _Box(color: AppColors.saffronDark, text: l.askYouDeclined)
          else if (r.status == ChefRequestStatus.cancelled)
            _Box(color: AppColors.saffronDark, text: l.askFamilyCancelled)
          else if (!canReply)
            _Box(color: AppColors.saffronDark, text: l.askReplyTimeOver),
          if (canReply) ...[
            Text(l.askPrivateReply, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            TextField(
              controller: _dakshina,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l.dakshinaLabel, prefixText: '₹ '),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              maxLength: 300,
              decoration: InputDecoration(labelText: l.quoteNote, helperText: l.noContactHelp, helperMaxLines: 2),
            ),
            FilledButton(
              onPressed: amount == null || amount <= 0
                  ? null
                  : () => runAction(
                      context,
                      () => repo.replyPoojariRequest(r.id, int.tryParse(_dakshina.text) ?? 0, _note.text.trim()),
                      success: l.askReplySent,
                    ),
              child: Text(mine == null ? l.askSendReply : l.askUpdateReply),
            ),
            if (mine == null) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  final yes = await _ask(context, l.declineRequestQ, null, l.decline);
                  if (yes && context.mounted) await runAction(context, () => repo.declinePoojariRequest(r.id));
                },
                child: Text(l.decline),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.color, required this.text});
  final Color color;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
    child: Text(
      text,
      style: TextStyle(color: color, fontWeight: FontWeight.w700),
    ),
  );
}

Future<bool> _ask(BuildContext context, String title, String? body, String yes) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(context.l.keep)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;
