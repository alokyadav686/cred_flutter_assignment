import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';
import 'package:flutter/material.dart';

class BankCard extends StatelessWidget {
  final CardEntity m;
  const BankCard(this.m, {super.key});

  static LinearGradient _fallbackGradient(CardEntity m) {
    final seed = m.id.hashCode.abs() % 3;
    switch (seed) {
      case 0:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB3185B), Color(0xFF8B0F46)],
        );
      case 1:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF232B31), Color(0xFF0C0F12)],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D8EE9), Color(0xFF0D66B8)],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(18);
    const white = TextStyle(color: Colors.white);
    final gradient = _fallbackGradient(m);

    // "₹50,000.00" -> "₹50,000" + ".00"
    final amt = m.amountText ?? '';
    final dot = amt.lastIndexOf('.');
    final whole = dot == -1 ? amt : amt.substring(0, dot);
    final paise = dot == -1 ? '' : amt.substring(dot);

    // Decode the artwork at screen size, not at its full source resolution
    // (big bitmaps are a classic cause of jank while cards are animating).
    final decodeWidth = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round();

    final background = m.backgroundUrl.trim().isNotEmpty
        ? Image.network(
            m.backgroundUrl,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            cacheWidth: decodeWidth,
            errorBuilder: (_, _, _) => DecoratedBox(
              decoration: BoxDecoration(gradient: gradient),
            ),
          )
        : DecoratedBox(decoration: BoxDecoration(gradient: gradient));

    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          fit: StackFit.expand,
          children: [
            background,
            Padding(
              padding: const EdgeInsets.all(20),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 40,
                    child: Text(
                      m.last4Text,
                      style: white.copyWith(fontSize: 13, letterSpacing: 1.5),
                    ),
                  ),
                  const Positioned(left: 0, top: 68, child: _Chip()),
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Text(
                      m.holder,
                      style: white.copyWith(
                        fontSize: 14,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (m.hasDue)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: whole,
                                  style: white.copyWith(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(
                                  text: paise,
                                  style: white.copyWith(
                                    fontSize: 19,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (m.dueText != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              m.dueText!,
                              style: white.copyWith(
                                fontSize: 12,
                                letterSpacing: 1,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  else if (m.networkLogoUrl != null && m.networkLogoUrl!.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Image.network(
                        m.networkLogoUrl!,
                        height: 22,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        m.payTitle,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 34,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(7),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEDEDED), Color(0xFFB8B8B8)],
      ),
    ),
    child: CustomPaint(painter: _ChipPainter()),
  );
}

class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, s.height / 3), Offset(s.width, s.height / 3), p);
    canvas.drawLine(
      Offset(0, s.height * 2 / 3),
      Offset(s.width, s.height * 2 / 3),
      p,
    );
    canvas.drawLine(Offset(s.width / 3, 0), Offset(s.width / 3, s.height), p);
    canvas.drawLine(
      Offset(s.width * 2 / 3, 0),
      Offset(s.width * 2 / 3, s.height),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}