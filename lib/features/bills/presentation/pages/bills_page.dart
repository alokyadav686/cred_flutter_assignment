import 'dart:math' as math;

import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/bills_bloc.dart';
import '../widgets/bank_card.dart';
import '../widgets/bills_header.dart';
import '../widgets/card_list.dart';
import '../widgets/details_panel.dart';

class BillsPage extends StatelessWidget {
  const BillsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _BillsView();
  }
}

class _BillsView extends StatefulWidget {
  const _BillsView();
  @override
  State<_BillsView> createState() => _BillsViewState();
}

class _BillsViewState extends State<_BillsView>
    with TickerProviderStateMixin {
  // SHEET: 0 = hidden above the screen, 1 = fully open. Curves are applied in
  // animateTo(), so finger-dragging maps 1:1 to movement.
  late final AnimationController _sheet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(_sheet);

  // CARD FLIGHT (linear 0..1, the curve is applied while painting because an
  // AnimationController clamps to 0..1 and we want an overshoot on open).
  //   open : list slot  -> its place inside the sheet
  //   close: place in the sheet (tilting) -> back to its list slot
  late final AnimationController _fly = AnimationController(vsync: this);

  static const _openCurve = _BackOut(2.4);
  static const _closeCurve = Curves.easeInOutCubic;

  // ── flip tuning (card coming back to its list slot) ──
  static const double _flipTurns = 1; // 1 = one full flip, 0.5 = half flip
  static const int _flyBackMs = 750; // flight (and flip) duration on close

  final GlobalKey _panelKey = GlobalKey();
  CardEntity? detail;
  int? _detailIndex; // card hidden in the list while it is lifted
  bool _flying = false; // overlay card is visible (panel's own card hidden)
  bool _closing = false;
  bool _loaded = false; // skeleton rows -> real rows
  Rect _from = Rect.zero;
  Rect _to = Rect.zero;
  Rect _slotRect = Rect.zero; // card's rect in the list (page coords)
  double _dimStart = 1;

  @override
  void dispose() {
    _sheet.dispose();
    _fly.dispose();
    super.dispose();
  }

  double get _cardW =>
      MediaQuery.sizeOf(context).width - 2 * DetailsPanel.hPad;

  // card rect inside the sheet when the sheet is at [sheetValue]
  Rect _cardInSheet(double sheetValue) {
    final h = _panelKey.currentContext?.size?.height ?? 520;
    final panelTop = (sheetValue - 1) * h;
    return Rect.fromLTWH(
      DetailsPanel.hPad,
      panelTop + DetailsPanel.visibleCardHeight - DetailsPanel.cardHeight,
      _cardW,
      DetailsPanel.cardHeight,
    );
  }

  void _openSheet(CardEntity m, int index, Rect globalRect) {
    if (detail != null) return;
    final box = context.findRenderObject() as RenderBox;
    _slotRect = box.globalToLocal(globalRect.topLeft) & globalRect.size;
    _from = _slotRect;
    _to = _cardInSheet(1);
    setState(() {
      detail = m;
      _detailIndex = index;
      _flying = true;
      _loaded = false;
    });
    _sheet.value = 0;
    _fly.value = 0;
    _sheet.animateTo(
      1,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
    _fly
        .animateTo(
          1,
          duration: const Duration(milliseconds: 700),
          curve: Curves.linear,
        )
        .whenComplete(() {
          if (mounted && !_closing) setState(() => _flying = false);
        });
    // skeleton first, real rows a moment later (like the reference video)
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted && detail == m && !_closing) setState(() => _loaded = true);
    });
  }

  Future<void> _closeSheet() async {
    if (detail == null || _closing || _flying) return;
    _closing = true;
    final v = _sheet.value;
    _dimStart = v;
    _from = _cardInSheet(v);
    _to = _slotRect;
    setState(() => _flying = true);
    _fly.value = 0;
    await Future.wait([
      _sheet.animateTo(
        0,
        duration: Duration(milliseconds: (200 + 260 * v).round()),
        curve: Curves.easeInCubic,
      ),
      _fly.animateTo(
        1,
        duration: const Duration(milliseconds: _flyBackMs),
        curve: Curves.linear,
      ),
    ]);
    if (!mounted) return;
    setState(() {
      detail = null;
      _detailIndex = null;
      _flying = false;
      _closing = false;
      _loaded = false;
    });
  }

  void _onSheetDragUpdate(DragUpdateDetails d) {
    if (_closing || _flying) return;
    final h = _panelKey.currentContext?.size?.height ?? 520;
    _sheet.value = (_sheet.value + d.delta.dy / h).clamp(0.0, 1.0);
  }

  void _onSheetDragEnd(DragEndDetails d) {
    if (_closing || _flying) return;
    final v = d.primaryVelocity ?? 0; // negative = upwards
    if (v < -300 || (v < 300 && _sheet.value < 0.65)) {
      _closeSheet();
    } else {
      _sheet.animateTo(
        1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  // dim stays until the card has landed back on its slot
  double _dim() {
    if (!_flying) return _sheet.value;
    final t = _fly.value;
    return _closing
        ? _dimStart * (1 - t)
        : Curves.easeOut.transform(t);
  }

  Widget _flyingCard() {
    final raw = _fly.value;
    final c = (_closing ? _closeCurve : _openCurve).transform(raw);
    final r = Rect.lerp(_from, _to, c)!; // may overshoot (c > 1) on open

    final fullW = _cardW;

    // CLOSE: the card does ONE full flip around its horizontal axis while it
    // travels back to its slot (angle 0 -> 2*pi*_flipTurns, eased, so it
    // starts and lands perfectly flat).
    // (flip the sign of the angle if it should rotate the other way)
    final angle = _closing
        ? 2 * math.pi * _flipTurns * Curves.easeInOutCubic.transform(raw)
        : 0.0;
    // past 90 degrees we are looking at the back of the card
    final showBack = math.cos(angle) < 0;

    final scale = r.width / fullW;
    final m = Matrix4.identity()
      ..setEntry(3, 2, 0.0015) // perspective
      ..rotateX(angle)
      ..scale(scale, scale, 1.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: r.center.dx - fullW / 2,
          top: r.center.dy - DetailsPanel.cardHeight / 2,
          width: fullW,
          height: DetailsPanel.cardHeight,
          child: Transform(
            alignment: Alignment.center,
            transform: m,
            child: showBack
                // rotateX(pi) mirrors the child, so mirror it back once
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationX(math.pi),
                    child: const _CardBack(),
                  )
                : RepaintBoundary(child: BankCard(detail!)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BlocBuilder<BillsBloc, BillsState>(
            builder: (context, state) => switch (state) {
              BillsInitial() || BillsLoading() => const Center(
                child: CircularProgressIndicator(color: Colors.black),
              ),
              BillsFailure(:final message) => _ErrorView(
                message: message,
                onRetry: () =>
                    context.read<BillsBloc>().add(const BillsLoadRequested()),
              ),
              BillsLoaded(:final data) => Column(
                children: [
                  BillsHeader(data: data),
                  Expanded(
                    child: CardList(
                      cards: data.cards,
                      hiddenIndex: _detailIndex,
                      onOpenDetails: _openSheet,
                    ),
                  ),
                ],
              ),
            },
          ),
          if (detail != null) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeSheet,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_sheet, _fly]),
                  builder: (_, _) => ColoredBox(
                    color: Color.fromRGBO(0, 0, 0, 0.85 * _dim().clamp(0, 1)),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: SlideTransition(
                position: _slide,
                child: GestureDetector(
                  onVerticalDragUpdate: _onSheetDragUpdate,
                  onVerticalDragEnd: _onSheetDragEnd,
                  // raster once, then the sheet only moves as a texture
                  child: RepaintBoundary(
                    key: _panelKey,
                    child: DetailsPanel(
                      detail!,
                      showCard: !_flying,
                      loaded: _loaded,
                    ),
                  ),
                ),
              ),
            ),
            // the card itself flies list <-> sheet, above everything
            if (_flying)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _fly,
                  builder: (_, _) => _flyingCard(),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// What you see while the card is mid-flip (its back side).
class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A3F45), Color(0xFF15181B)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Align(
        alignment: const Alignment(0, -0.55),
        child: Container(height: 40, color: Colors.black),
      ),
    );
  }
}

/// ease-out with an overshoot (the card flies slightly past the sheet and
/// settles back, as in the video). Bigger [s] = bigger overshoot.
class _BackOut extends Curve {
  final double s;
  const _BackOut(this.s);

  @override
  double transformInternal(double t) {
    t -= 1;
    return t * t * ((s + 1) * t + s) + 1;
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 40, color: Colors.black45),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}