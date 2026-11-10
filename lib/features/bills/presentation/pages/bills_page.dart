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
  late final AnimationController _sheet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(_sheet);

  late final AnimationController _fly = AnimationController(vsync: this);

  static const _openCurve = _BackOut(2.4);
  static const _closeCurve = Curves.easeInOutCubic;

  static const double _openTilt = 0.45;
  static const double _closeTilt = 0.50;
  static const double _tiltSpan = 0.5;
  static const int _flyBackMs = 650;

  final GlobalKey _panelKey = GlobalKey();
  CardEntity? detail;
  int? _detailIndex;
  bool _flying = false;
  bool _closing = false;
  bool _loaded = false;
  Rect _from = Rect.zero;
  Rect _to = Rect.zero;
  Rect _slotRect = Rect.zero;
  double _dimStart = 1;

  @override
  void dispose() {
    _sheet.dispose();
    _fly.dispose();
    super.dispose();
  }

  double get _cardW =>
      MediaQuery.sizeOf(context).width - 2 * DetailsPanel.hPad;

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
    final v = d.primaryVelocity ?? 0;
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
    final r = Rect.lerp(_from, _to, c)!;

    final fullW = _cardW;

    final u = (raw / _tiltSpan).clamp(0.0, 1.0);
    final hump = math.sin(
      math.pi * (_closing ? u : Curves.easeOut.transform(u)),
    );
    final angle = _closing ? -_closeTilt * hump : _openTilt * hump;

    final scale = r.width / fullW;
    final m = Matrix4.identity()
      ..setEntry(3, 2, 0.0015)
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
            child: RepaintBoundary(child: BankCard(detail!)),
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