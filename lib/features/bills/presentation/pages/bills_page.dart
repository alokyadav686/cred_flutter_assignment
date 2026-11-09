import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/bills_bloc.dart';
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
    with SingleTickerProviderStateMixin {
  // The controller value IS the geometric position of the sheet
  // (0 = hidden above the screen, 1 = fully open). Curves are applied in
  // animateTo(), so finger-dragging maps 1:1 to movement.
  late final AnimationController _sheet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(_sheet);

  final GlobalKey _panelKey = GlobalKey();
  CardEntity? detail;
  bool _closing = false;

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _openSheet(CardEntity m) {
    if (detail != null) return;
    setState(() => detail = m);
    _sheet.value = 0;
    _sheet.animateTo(
      1,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _closeSheet() async {
    if (detail == null || _closing) return;
    _closing = true;
    final remaining = _sheet.value;
    await _sheet.animateTo(
      0,
      duration: Duration(milliseconds: (120 + 160 * remaining).round()),
      curve: Curves.easeInCubic,
    );
    _closing = false;
    if (mounted) setState(() => detail = null);
  }

  void _onSheetDragUpdate(DragUpdateDetails d) {
    if (_closing) return;
    final h = _panelKey.currentContext?.size?.height ?? 520;
    _sheet.value = (_sheet.value + d.delta.dy / h).clamp(0.0, 1.0);
  }

  void _onSheetDragEnd(DragEndDetails d) {
    if (_closing) return;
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
                      onOpenDetails: _openSheet,
                    ),
                  ),
                ],
              ),
            },
          ),
          if (detail != null) ...[
            Positioned.fill(
              child: FadeTransition(
                opacity: _sheet,
                child: GestureDetector(
                  onTap: _closeSheet,
                  child: const ColoredBox(color: Color(0xD9000000)),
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
                    child: DetailsPanel(detail!),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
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