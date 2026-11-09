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
  late final AnimationController _sheet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  CardEntity? detail;

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _openSheet(CardEntity m) {
    setState(() => detail = m);
    _sheet.forward(from: 0);
  }

  Future<void> _closeSheet() async {
    await _sheet.reverse();
    if (mounted) setState(() => detail = null);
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
                position:
                    Tween<Offset>(
                      begin: const Offset(0, -1),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _sheet,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                child: DetailsPanel(detail!),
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
