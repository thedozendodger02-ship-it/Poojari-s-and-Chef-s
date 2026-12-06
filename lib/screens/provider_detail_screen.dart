import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../logic/auction_rules.dart';
import '../logic/commission.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProviderDetailScreen extends StatelessWidget {
  const ProviderDetailScreen({super.key, required this.providerId});
  final String providerId;

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final p = repo.providers.firstWhere((x) => x.id == providerId);
    final auction = repo.auctionFor(p.id);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Row(children: [
          ProviderAvatar(p, radius: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              Text('${p.type.label} · ${p.languages}${p.rating != null ? ' · ★ ${p.rating}' : ''}',
                  style: TextStyle(color: muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Text('${p.specialities}. ${p.completedBookings} completed bookings. Base fee ${formatInr(p.baseFee)}.',
            style: TextStyle(color: muted)),
        const SizedBox(height: 14),
        if (auction == null) _DirectBooking(provider: p) else _AuctionPanel(auction: auction),
      ]),
    );
  }
}

class _DirectBooking extends StatefulWidget {
  const _DirectBooking({required this.provider});
  final ServiceProvider provider;
  @override
  State<_DirectBooking> createState() => _DirectBookingState();
}

class _DirectBookingState extends State<_DirectBooking> {
  DateTime _when = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day + 14, 9);
  bool _busy = false;
  String? _result;

  Future<void> _pick() async {
    final d = await showDatePicker(
        context: context, initialDate: _when,
        firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
    if (d == null || !mounted) return;
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(_when),
        helpText: 'Muhurtham time');
    if (t == null) return;
    setState(() => _when = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    final repo = RepoScope.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.saffronLight, borderRadius: BorderRadius.circular(16)),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.black87),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Not in high demand: book now at the base fee.'),
            Text(formatInr(p.baseFee), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        icon: const Icon(Icons.event),
        label: Text(formatSlot(_when)),
        onPressed: _result != null ? null : _pick,
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _busy || _result != null ? null : () async {
          setState(() => _busy = true);
          final msg = await repo.requestBooking(p.id, _when);
          if (mounted) setState(() { _busy = false; _result = msg; });
        },
        child: Text(_busy ? 'Sending…' : 'Book at ${formatInr(p.baseFee)}'),
      ),
      if (_result != null)
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.leafLight, borderRadius: BorderRadius.circular(14)),
          child: Text(_result!, style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w600)),
        ),
    ]);
  }
}

class _AuctionPanel extends StatefulWidget {
  const _AuctionPanel({required this.auction});
  final Auction auction;
  @override
  State<_AuctionPanel> createState() => _AuctionPanelState();
}

class _AuctionPanelState extends State<_AuctionPanel> {
  final _custom = TextEditingController();
  late final Timer _tick;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    _custom.dispose();
    super.dispose();
  }

  Future<void> _bid(int amount) async {
    setState(() => _busy = true);
    final err = await RepoScope.of(context).placeBid(widget.auction.id, amount);
    if (!mounted) return;
    setState(() { _error = err; _busy = false; });
    if (err == null) _custom.clear();
  }

  String _left(Duration d) {
    if (d.isNegative) return 'Closed';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.inHours}h ${two(d.inMinutes % 60)}m ${two(d.inSeconds % 60)}s';
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final a = widget.auction;
    final closed = a.isClosed(DateTime.now());
    final mine = a.iAmWinning;
    final blocked = mine || closed || _busy || !a.canBid;
    // First bid starts at the base fee; later bids raise the top bid.
    int quick(int x) => a.topBid == null ? a.provider.baseFee + x - repo.rules.minRaise : a.currentPrice + x;
    final minNext = repo.rules.minimumNextBid(a);
    final split = CommissionSplit.calculate(baseFee: a.provider.baseFee, winningBid: a.currentPrice);
    const dark = TextStyle(color: Colors.black87);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.saffronLight, borderRadius: BorderRadius.circular(16)),
        child: DefaultTextStyle.merge(
          style: dark,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(a.slotLabel)),
              Text(_left(a.closesAt.difference(DateTime.now())),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()])),
            ]),
            const SizedBox(height: 8),
            Text(a.topBid == null ? 'No bids yet · starts at base fee' : 'Top bid · ${a.topBid!.bidder}', style: const TextStyle(fontSize: 13)),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text(formatInr(a.currentPrice),
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, height: 1.1))),
              Text('${a.requestCount} families\n${a.bids.length} bids',
                  textAlign: TextAlign.right, style: const TextStyle(fontSize: 13)),
            ]),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: mine ? AppColors.leafLight : AppColors.kumkum.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(
                closed ? 'Bidding closed'
                    : !a.canBid ? 'Only families who requested this slot can bid'
                    : mine ? 'You are the top bidder'
                    : a.iHaveBid ? 'You were outbid. Raise to stay in'
                    : 'Minimum next bid ${formatInr(minNext)}',
                style: TextStyle(fontWeight: FontWeight.w600, color: mine ? AppColors.leaf : AppColors.kumkum),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Row(children: [
        for (final x in [250, 500, 1000])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: OutlinedButton(
                onPressed: blocked ? null : () => _bid(quick(x)),
                child: Text(a.topBid == null ? formatInr(quick(x)) : '+${formatInr(x)}'),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 12),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: TextField(
            controller: _custom,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: 'Or enter your bid', hintText: '$minNext', prefixText: '₹ '),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(80, 56)),
            onPressed: blocked ? null : () {
              final v = int.tryParse(_custom.text);
              if (v == null) {
                setState(() => _error = 'Enter an amount.');
              } else {
                _bid(v);
              }
            },
            child: const Text('Bid'),
          ),
        ),
      ]),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      const SizedBox(height: 8),
      Text('If this bid wins, the provider gets ${formatInr(split.providerPayout)} '
          '(base ${formatInr(split.baseFee)} + half of ${formatInr(split.extra)} extra). '
          'You pay ${formatInr(repo.rules.holdDeposit(a.currentPrice))} now to hold the slot.',
          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 16),
      Text('Bid history', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      for (final b in a.bids)
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(b.bidder, style: TextStyle(
              color: b.isMine ? AppColors.leaf : null, fontWeight: b.isMine ? FontWeight.w700 : null)),
          trailing: Text(formatInr(b.amount), style: TextStyle(
              color: b.isMine ? AppColors.leaf : null, fontWeight: FontWeight.w600)),
        ),
    ]);
  }
}
