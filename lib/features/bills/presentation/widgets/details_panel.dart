import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';
import 'package:flutter/material.dart';

import 'bank_card.dart';

// ════════════════════════════════════════════════════════════
//  DETAILS PANEL (drops from the top, rest of screen dimmed)
// ════════════════════════════════════════════════════════════

class DetailsPanel extends StatelessWidget {
  final CardEntity m;
  const DetailsPanel(this.m, {super.key});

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

  Widget _row(IconData icon, String label, String value) => Padding(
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
            height: 140,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.bottomCenter,
                minHeight: 190,
                maxHeight: 190,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(height: 190, child: BankCard(m)),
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
