import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';
import 'package:flutter/material.dart';

import 'bank_card.dart';

// ════════════════════════════════════════════════════════════
//  DETAILS PANEL (drops from the top, rest of screen dimmed)
// ════════════════════════════════════════════════════════════

class DetailsPanel extends StatelessWidget {
  // shared with BillsPage so the flying card lands exactly on the panel's card
  static const double cardHeight = 190;
  static const double visibleCardHeight = 140; // rest is "above" the screen
  static const double hPad = 20;

  final CardEntity m;

  /// false while the card is flying (BillsPage draws it on top instead).
  final bool showCard;

  /// false = skeleton rows, true = real rows (cross-fades).
  final bool loaded;

  const DetailsPanel(
    this.m, {
    super.key,
    this.showCard = true,
    this.loaded = true,
  });

  Widget _action(IconData i, String t) => Expanded(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(i, size: 20),
        const SizedBox(width: 12),
        Text(t, style: const TextStyle(fontSize: 14)),
      ],
    ),
  );

  Widget _row(IconData icon, String label, String value) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 300),
    child: loaded
        ? _realRow(icon, label, value)
        : _skeletonRow(), // key differs -> cross-fade
  );

  Widget _skeletonRow() => Padding(
    key: const ValueKey('skeleton'),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFEAEAEA),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bar(80, 8),
              const SizedBox(height: 10),
              _bar(190, 10),
            ],
          ),
        ),
        _bar(8, 8),
      ],
    ),
  );

  Widget _bar(double w, double h) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: const Color(0xFFEAEAEA),
      borderRadius: BorderRadius.circular(4),
    ),
  );

  Widget _realRow(IconData icon, String label, String value) => Padding(
    key: ValueKey('row-$label'),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFDDDDDD)),
          ),
          child: Icon(icon, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // only the bottom 140dp of the card is visible (rest is "above" the screen)
          SizedBox(
            height: visibleCardHeight,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.bottomCenter,
                minHeight: cardHeight,
                maxHeight: cardHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: hPad),
                  child: SizedBox(
                    height: cardHeight,
                    child: Opacity(
                      opacity: showCard ? 1 : 0,
                      child: BankCard(m),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 44,
            child: Row(
              children: [
                _action(Icons.check_circle_outline, 'mark as paid'),
                const VerticalDivider(width: 1, indent: 6, endIndent: 6),
                _action(Icons.receipt_long_outlined, 'payment history'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _DashedLine(),
          ),
          const SizedBox(height: 22),
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'SEPTEMBER 7TH',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _row(
            Icons.fact_check_outlined,
            'latest statement',
            '₹50,000.00 bill generated on 28 Aug',
          ),
          _row(
            Icons.currency_rupee,
            'recent spends',
            'no spends since last statement',
          ),
          _row(Icons.percent, 'card offers', 'verify card to unlock'),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 1,
    width: double.infinity,
    child: CustomPaint(painter: _DashPainter()),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), p);
      x += 7;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}