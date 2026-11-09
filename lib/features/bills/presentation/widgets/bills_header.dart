import 'package:card_management_screen/features/bills/domain/entities/bills_data.dart';
import 'package:flutter/material.dart';

class BillsHeader extends StatelessWidget {
  final BillsData data;
  const BillsHeader({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final s = data.statement;

    // "₹50,000.00" -> "₹50,000" + ".00"
    final amt = s.dueAmountText;
    final dot = amt.lastIndexOf('.');
    final whole = dot == -1 ? amt : amt.substring(0, dot);
    final paise = dot == -1 ? '' : amt.substring(dot);

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 12,
        16,
        14,
      ),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, 0.3),
          radius: 1.0,
          colors: [Color(0xFFFFF3DC), Colors.white],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(width: 1.6),
                ),
                child: const Icon(Icons.percent, size: 16),
              ),
              Expanded(
                child: Center(
                  child: _TabToggle(
                    dueLabel: s.dueTabLabel,
                    recentLabel: s.recentTabLabel,
                    badge: s.dueCount,
                  ),
                ),
              ),
              const SizedBox(
                width: 32,
                child: Icon(Icons.settings_outlined, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            s.dueHeading,
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1.6,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: whole,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: paise,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 38,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, size: 22),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            child: Text(
              s.payBillTitle,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (s.cashbackText != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 8),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.currency_rupee,
                    size: 18,
                    color: Colors.purple,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    s.cashbackText!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF5B2A86),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Color(0xFF5B2A86),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TabToggle extends StatefulWidget {
  final String dueLabel, recentLabel;
  final int badge;
  const _TabToggle({
    required this.dueLabel,
    required this.recentLabel,
    required this.badge,
  });
  @override
  State<_TabToggle> createState() => _TabToggleState();
}

class _TabToggleState extends State<_TabToggle> {
  int selected = 0;

  Widget _tab(int i, String label, {int badge = 0}) {
    final on = selected == i;
    return GestureDetector(
      onTap: () => setState(() => selected = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        decoration: BoxDecoration(
          color: on ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: on
              ? const [BoxShadow(color: Color(0x22000000), blurRadius: 6)]
              : null,
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
                color: on ? Colors.black : Colors.black45,
              ),
            ),
            if (badge > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: Color(0xFFE53935),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFFF2F2F2),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tab(0, widget.dueLabel, badge: widget.badge),
        _tab(1, widget.recentLabel),
      ],
    ),
  );
}
