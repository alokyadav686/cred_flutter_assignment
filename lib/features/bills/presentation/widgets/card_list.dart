import 'dart:async';
import 'dart:math' as math;

import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import 'bank_card.dart';

// ════════════════════════════════════════════════════════════
//  CARD LIST
//
//  Idea: cards are NOT children of the scroll view. An invisible
//  ListView sits on top only to give us scroll physics + offset.
//  We paint the cards ourselves from the offset, so we control
//  position, scale and z-order (stack at bottom, unfolds on scroll).
//
//  States:
//   1. Swipe left on a card -> the list scrolls that card to the top,
//      it tilts in 3D and the 6-action grid appears on the right.
//      Swipe right to close.
//   2. Long press on a card (or tap its pill) -> onOpenDetails (top sheet).
//   3. Scroll down -> the stack unfolds into a list, scroll back up -> it
//      folds back into the stack (snaps to either end when you let go).
//
//  PERFORMANCE
//   * Each BankCard is built ONCE (cached, RepaintBoundary). The scroll
//     listener only moves / scales them, it never rebuilds their contents.
//   * The alternating pill text has its own ValueListenableBuilder, so the
//     card layer does not rebuild every 3 seconds.
// ════════════════════════════════════════════════════════════

class _Slot {
  final double top, scale, pill;
  const _Slot(this.top, this.scale, this.pill);
}

class _Act {
  final IconData icon;
  final String label;
  const _Act(this.icon, this.label);
}

const _actionRows = <List<_Act>>[
  [
    _Act(Icons.check_circle_outline, 'mark\nas paid'),
    _Act(Icons.fact_check_outlined, 'smart\nstatement'),
  ],
  [
    _Act(Icons.receipt_long_outlined, 'payment\nhistory'),
    _Act(Icons.percent, 'card\noffers'),
  ],
  [
    _Act(Icons.currency_rupee, 'recent\nspends'),
    _Act(Icons.apps, 'more\nactions'),
  ],
];

class CardList extends StatefulWidget {
  final List<CardEntity> cards;
  /// [globalRect] = where the pressed card is drawn right now (screen coords),
  /// used by the page to fly the card into the details sheet.
  final void Function(CardEntity card, int index, Rect globalRect)
  onOpenDetails;

  /// Card that is currently "lifted" into the details sheet -> not painted here.
  final int? hiddenIndex;

  const CardList({
    super.key,
    required this.cards,
    required this.onOpenDetails,
    this.hiddenIndex,
  });

  @override
  State<CardList> createState() => _CardListState();
}

class _CardListState extends State<CardList>
    with SingleTickerProviderStateMixin {
  // layout numbers (dp), measured from the screenshots
  static const double cardH = 190;
  static const double gap = 76; // space between two cards (pill lives here)
  static const double extent = cardH + gap;
  static const double topPad = 20;
  static const double hMargin = 20;
  static const double stackVisible =
      120; // how much of the front stacked card shows

  // ── unfold tuning ──
  static const double stagger = 36; // scroll delay between two cards starting
  static const double span = 150; // scroll distance one card takes to unfold
  // total scroll needed = 3 * stagger + span  (= 258, must stay < extent)
  static const double unfoldEnd = 3 * stagger + span;

  final _sc = ScrollController();
  late final AnimationController _tilt = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  final _pillTick = ValueNotifier<bool>(false);
  Timer? _timer;
  bool _snapping = false;
  bool _expanding = false;
  Offset? _dragStart;

  List<Widget> _cardWidgets = const [];

  int? expanded; // index of the card that is tilted with action grid
  bool loaded = false; // skeleton -> real icons

  @override
  void initState() {
    super.initState();
    _syncCards();
    // pill text alternates "2 pending actions" <-> "View details"
    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _pillTick.value = !_pillTick.value,
    );
  }

  @override
  void didUpdateWidget(covariant CardList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.cards, widget.cards)) {
      _syncCards();
      expanded = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sc.dispose();
    _tilt.dispose();
    _pillTick.dispose();
    super.dispose();
  }

  /// Builds every card exactly once. The same instances are reused in every
  /// frame so Flutter never rebuilds / repaints card contents while animating.
  void _syncCards() {
    _cardWidgets = [
      for (int i = 0; i < widget.cards.length; i++)
        RepaintBoundary(
          key: ValueKey('card-$i'),
          child: BankCard(widget.cards[i]),
        ),
    ];
  }

  // Unfold progress (0..1, eased) of card i for a given scroll offset.
  double _progress(int i, double offset) {
    if (i == 0) return 1;
    final start = (i - 1) * stagger;
    final raw = ((offset - start) / span).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(raw);
  }

  // Where card i is drawn for a given scroll offset.
  _Slot _slot(int i, double offset, double vh) {
    final natural = topPad + i * extent - offset;
    if (i == 0) return _Slot(natural, 1, 1);

    final e = _progress(i, offset); // 0 = stacked, 1 = unfolded
    final stackTop = vh - stackVisible;
    final stackPos = <double>[
      stackTop, // front of the stack
      stackTop - 69, // 2nd
      stackTop - 87, // 3rd
      stackTop - 98, // 4th (and everything behind it)
    ];
    const stackScale = <double>[1.06, 1.0, 0.87, 0.74];
    final k = math.min(i - 1, 3);

    // stack is pinned (does NOT move with scroll); card flies to its natural spot
    final top = stackPos[k] + (natural - stackPos[k]) * e;
    final scale = stackScale[k] + (1 - stackScale[k]) * e;
    // pill appears only in the last 40% of this card's unfold
    final pill = ((e - 0.6) / 0.4).clamp(0.0, 1.0);
    return _Slot(top, scale, pill);
  }

  // snap to fully stacked or fully unfolded when user lets go mid-way
  void _snapIfNeeded() {
    if (_snapping || expanded != null || !_sc.hasClients) return;
    final o = _sc.offset;
    if (o <= 0.5 || o >= unfoldEnd - 0.5) return;
    final target = o > unfoldEnd * 0.4 ? unfoldEnd : 0.0;
    _snapping = true;
    _sc
        .animateTo(
          target,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() => _snapping = false);
  }

  Future<void> _expand(int i) async {
    if (expanded != null || _expanding) return;
    _expanding = true;
    if (_sc.hasClients) {
      final target = (i * extent).clamp(0.0, _sc.position.maxScrollExtent);
      await _sc.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
    if (!mounted) return;
    setState(() {
      expanded = i;
      loaded = false;
    });
    _expanding = false;
    _tilt.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted && expanded == i) setState(() => loaded = true);
    });
  }

  Future<void> _collapse() async {
    setState(() => loaded = false);
    await _tilt.reverse();
    if (mounted) setState(() => expanded = null);
  }

  // index of the card under [pos], or -1
  int _cardAt(Offset pos, double w, double vh) {
    final offset = _sc.hasClients ? _sc.offset : 0.0;
    for (var i = 0; i < widget.cards.length; i++) {
      final s = _slot(i, offset, vh);
      final cw = (w - 2 * hMargin) * s.scale;
      final left = (w - cw) / 2;
      final ch = cardH * s.scale;
      if (pos.dx >= left &&
          pos.dx <= left + cw &&
          pos.dy >= s.top &&
          pos.dy <= s.top + ch) {
        return i;
      }
    }
    return -1;
  }

  // Long press: find the card under the finger, measure exactly where it is
  // drawn right now (it may be scaled / stacked) and hand that rect to the page.
  // The page hides this card in the list, flies it into the details sheet and,
  // on close, flips it once and lands it back on this very rect.
  void _onLongPress(Offset pos, double w, double vh) {
    if (expanded != null || widget.hiddenIndex != null) return;
    final i = _cardAt(pos, w, vh);
    if (i < 0) return;

    final offset = _sc.hasClients ? _sc.offset : 0.0;
    final s = _slot(i, offset, vh);
    final cw = (w - 2 * hMargin) * s.scale;
    final local = Rect.fromLTWH((w - cw) / 2, s.top, cw, cardH * s.scale);
    final origin = (context.findRenderObject() as RenderBox).localToGlobal(
      Offset.zero,
    );

    HapticFeedback.mediumImpact();
    widget.onOpenDetails(widget.cards[i], i, local.shift(origin));
  }

  void _onHorizontalEnd(DragEndDetails d, double w, double vh) {
    final v = d.primaryVelocity ?? 0; // negative = swipe left
    if (expanded != null) {
      if (v > 300) _collapse();
      return;
    }
    final start = _dragStart;
    if (v < -300 && start != null) {
      final i = _cardAt(start, w, vh);
      if (i >= 0) _expand(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (widget.cards.isEmpty) {
          return const Center(child: Text('No cards available'));
        }
        final w = c.maxWidth, vh = c.maxHeight;
        final bottomPad = math.max(0.0, vh - extent - topPad);

        return Stack(
          children: [
            // 1) cards, painted by us (moves only on scroll)
            ClipRect(
              child: AnimatedBuilder(
                animation: _sc,
                builder: (context, _) => _cardsLayer(w, vh),
              ),
            ),
            // 2) invisible scroller on top: gives physics + offset + gestures
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPressStart: (d) => _onLongPress(d.localPosition, w, vh),
              onHorizontalDragStart: (d) => _dragStart = d.localPosition,
              onHorizontalDragEnd: (d) => _onHorizontalEnd(d, w, vh),
              child: NotificationListener<ScrollEndNotification>(
                onNotification: (_) {
                  Future.microtask(_snapIfNeeded);
                  return false;
                },
                child: ListView.builder(
                  controller: _sc,
                  physics: expanded != null
                      ? const NeverScrollableScrollPhysics()
                      : const AlwaysScrollableScrollPhysics(),
                  itemExtent: extent,
                  itemCount: widget.cards.length,
                  padding: EdgeInsets.only(top: topPad, bottom: bottomPad),
                  itemBuilder: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),
            // 3) tilted card + action grid
            if (expanded != null)
              IgnorePointer(child: ClipRect(child: _expandedOverlay(w, vh))),
          ],
        );
      },
    );
  }

  Widget _cardsLayer(double w, double vh) {
    final offset = _sc.hasClients ? _sc.offset : 0.0;
    final cw = w - 2 * hMargin;
    final children = <Widget>[];

    // paint back-to-front so lower index ends up on top (matters in the stack)
    for (var i = widget.cards.length - 1; i >= 0; i--) {
      if (i == expanded || i == widget.hiddenIndex) continue;
      final s = _slot(i, offset, vh);
      if (s.top > vh || s.top + (cardH + 46) * s.scale < 0) continue;
      final card = widget.cards[i];
      children.add(
        Positioned(
          key: ValueKey('item-$i'),
          left: hMargin,
          top: s.top,
          width: cw,
          height: cardH + 46,
          child: Transform.scale(
            scale: s.scale,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: cardH, child: _cardWidgets[i]),
                const SizedBox(height: 14),
                if (card.hasPill)
                  Opacity(
                    opacity: s.pill,
                    child: Center(child: _pillFor(card)),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    return Stack(children: children);
  }

  // alternates the pending-actions text and "View details" (own rebuild scope)
  Widget _pillFor(CardEntity card) {
    return ValueListenableBuilder<bool>(
      valueListenable: _pillTick,
      builder: (context, alt, _) {
        final pending = card.pendingActionsText;
        final String text;
        final bool warn;
        if (pending != null && card.hasViewDetails) {
          text = alt ? 'View details' : pending;
          warn = !alt;
        } else if (pending != null) {
          text = pending;
          warn = true;
        } else {
          text = 'View details';
          warn = false;
        }
        return _Pill(text: text, warn: warn);
      },
    );
  }

  Widget _expandedOverlay(double w, double vh) {
    final idx = expanded!;
    return AnimatedBuilder(
      animation: _tilt,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(_tilt.value);

        // perspective + rotate + scale + shift left
        // (if the card leans the wrong way on your device, flip the sign of rotationY)
        final m4 =
            Matrix4.translationValues(-0.62 * w * t, 52 * t, 0) *
            (Matrix4.identity()..setEntry(3, 2, 0.0016 * t)) *
            Matrix4.rotationY(-0.5 * t) *
            Matrix4.diagonal3Values(1 + 0.5 * t, 1 + 0.5 * t, 1);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: w * 0.42,
              right: 12,
              top: topPad,
              child: Opacity(
                opacity: t,
                child: Column(
                  children: [
                    for (final row in _actionRows)
                      SizedBox(
                        height: 102,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final a in row)
                              Expanded(child: _ActionItem(a, loaded)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: hMargin,
              top: topPad,
              width: w - 2 * hMargin,
              height: cardH,
              child: Transform(
                alignment: Alignment.center,
                transform: m4,
                child: _cardWidgets[idx],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════
//  SMALL WIDGETS
// ════════════════════════════════════════════════════════════

class _ActionItem extends StatelessWidget {
  final _Act a;
  final bool loaded;
  const _ActionItem(this.a, this.loaded);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: loaded
          ? Column(
              key: const ValueKey('on'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDDDDDD)),
                  ),
                  child: Icon(a.icon, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  a.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          : Column(
              key: const ValueKey('off'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFEAEAEA),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: 26,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAEAEA),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final bool warn;
  const _Pill({required this.text, required this.warn});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Container(
        key: ValueKey(text),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (warn) ...[
              const Icon(Icons.error, color: Color(0xFFE53935), size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 16, color: Colors.black),
          ],
        ),
      ),
    );
  }
}