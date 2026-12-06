import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
    final l = context.l;
    final p = repo.providers.firstWhere((x) => x.id == providerId, orElse: () => repo.allProviders.firstWhere((x) => x.id == providerId));
    final auction = repo.auctionFor(p.id);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ProviderPhotoHeader(p),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(p.type.tr(l), style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(p.languages, style: TextStyle(color: muted)),
              if (p.rating != null) Text(l.ratingLine('${p.rating}', p.completedBookings), style: TextStyle(color: muted)),
              Text(areaName(context, p.city), style: TextStyle(color: muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Text(l.detailIntro(p.specialities, p.completedBookings, formatInr(p.baseFee)), style: TextStyle(color: muted)),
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

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    final repo = RepoScope.of(context);
    final l = context.l;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.saffronLight, borderRadius: BorderRadius.circular(16)),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.black87),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.notInDemand),
            Text(formatInr(p.baseFee), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        icon: const Icon(Icons.event),
        label: Text(formatSlot(_when)),
        onPressed: _result != null
            ? null
            : () async {
                final t = await pickDateTime(context, _when,
                    first: DateTime.now(), last: DateTime.now().add(const Duration(days: 365)), timeHelp: l.muhurthamTime);
                if (t != null) setState(() => _when = t);
              },
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _busy || _result != null
            ? null
            : () async {
                setState(() => _busy = true);
                final msg = await repo.requestBooking(p.id, _when);
                if (mounted) setState(() { _busy = false; _result = msg; });
              },
        child: Text(_busy ? l.sending : l.bookAt(formatInr(p.baseFee))),
      ),
      if (_result != null)
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.leafLight, borderRadius: BorderRadius.circular(14)),
          child: Text(localizeMessage(l, _result!), style: const TextStyle(color: AppColors.leaf, fontWeight: FontWeight.w600)),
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
    setState(() { _error = err == null ? null : localizeMessage(context.l, err); _busy = false; });
    if (err == null) _custom.clear();
  }

  String _left(Duration d) {
    if (d.isNegative) return context.l.biddingClosed;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.inHours}h ${two(d.inMinutes % 60)}m ${two(d.inSeconds % 60)}s';
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepoScope.of(context);
    final l = context.l;
    // The auction object is replaced on refresh; always read the latest.
    final a = repo.auctions.where((x) => x.id == widget.auction.id).firstOrNull ?? widget.auction;
    final closed = a.isClosed(DateTime.now());
    final mine = a.iAmWinning;
    final blocked = mine || closed || _busy || !a.canBid;
    int quick(int x) => a.topBid == null ? a.provider.baseFee + x - repo.rules.minRaise : a.currentPrice + x;
    final minNext = repo.rules.minimumNextBid(a);
    final split = CommissionSplit.calculate(baseFee: a.provider.baseFee, winningBid: a.currentPrice,
        platformShare: repo.rules.platformSharePercent / 100);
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
            Text(a.topBid == null ? l.noBidsYet : l.topBidBy(bidderLabel(context, a.topBid!)), style: const TextStyle(fontSize: 13)),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text(formatInr(a.currentPrice),
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, height: 1.1))),
              Text(l.familiesBids(a.requestCount, a.bids.length), textAlign: TextAlign.right, style: const TextStyle(fontSize: 13)),
            ]),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: mine ? AppColors.leafLight : AppColors.kumkum.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(
                closed ? l.biddingClosed
                    : !a.canBid ? l.onlyRequestersShort
                    : mine ? l.youAreTop
                    : a.iHaveBid ? l.outbidRaise
                    : l.minNextBid(formatInr(minNext)),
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
            decoration: InputDecoration(labelText: l.orEnterBid, hintText: '$minNext', prefixText: '₹ '),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(80, 56)),
            onPressed: blocked
                ? null
                : () {
                    final v = int.tryParse(_custom.text);
                    if (v == null) {
                      setState(() => _error = l.enterAmount);
                    } else {
                      _bid(v);
                    }
                  },
            child: Text(l.bid),
          ),
        ),
      ]),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      const SizedBox(height: 8),
      Text(l.ifWins(formatInr(split.providerPayout), formatInr(split.baseFee), formatInr(split.extra),
              formatInr(repo.rules.holdDeposit(a.currentPrice))),
          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 16),
      Text(l.bidHistory, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      for (final b in a.bids)
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(bidderLabel(context, b), style: TextStyle(
              color: b.isMine ? AppColors.leaf : null, fontWeight: b.isMine ? FontWeight.w700 : null)),
          trailing: Text(formatInr(b.amount), style: TextStyle(
              color: b.isMine ? AppColors.leaf : null, fontWeight: FontWeight.w600)),
        ),
    ]);
  }
}
