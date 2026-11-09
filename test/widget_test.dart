import 'dart:convert';

import 'package:card_management_screen/app.dart';
import 'package:card_management_screen/core/network/api_client.dart';
import 'package:card_management_screen/features/bills/data/datasources/cards_remote_data_source.dart';
import 'package:card_management_screen/features/bills/data/repositories/cards_repository_impl.dart';
import 'package:card_management_screen/features/bills/domain/entities/bills_data.dart';
import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';
import 'package:card_management_screen/features/bills/domain/entities/statement_summary.dart';
import 'package:card_management_screen/features/bills/domain/repositories/cards_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final mockRepository = _MockCardsRepository(
    BillsData(
      walletBalance: '₹8,90,000',
      statement: const StatementSummary(
        dueHeading: 'STATEMENT DUE FOR 1 CARD',
        dueAmountText: '₹50,000.00',
        dueTabLabel: 'TOTAL DUE',
        dueCount: 1,
        payBillTitle: 'Pay bill',
        recentTabLabel: 'RECENT SPENDS',
        recentAmountText: '₹0.00',
        cashbackText: '2% cashback',
      ),
      cards: [
        const CardEntity(
          id: 'card_101',
          last4Text: '•• 1234',
          holder: 'ADITI SHARMA',
          backgroundUrl: '',
          miniCardUrl: '',
          payTitle: 'Pay now',
          networkLogoUrl: '',
          amountText: '₹50,000.00',
          dueText: 'DUE ON 18 SEP',
          pendingActionsText: '2 pending actions',
          hasViewDetails: false,
        ),
      ],
    ),
  );

  const mockPayload = {
    'items': [
      {
        'template_name': 'cm_top_bar',
        'template_properties': {
          'body': {
            'cta_1': {'title': '<b>₹8,90,000</b>'},
          },
        },
      },
      {
        'template_name': 'unbilled_statement_info_section_v2',
        'template_properties': {
          'body': {
            'statement': {
              'text_1': 'STATEMENT DUE FOR 1 CARD',
              'text_2': '₹50,000.00',
              'text_3': 'TOTAL DUE',
              'cta_2': {'title': 'Pay bill'},
            },
            'unbilled': {'text_2': '₹0.00', 'text_3': 'RECENT SPENDS'},
          },
          'child_list': [
            {
              'template_properties': {
                'body': {
                  'flipper_config': [
                    {'text_1': '<b>2% cashback</b>'},
                  ],
                },
              },
            },
          ],
        },
      },
      {
        'template_name': 'cm_card_instrument',
        'external_id': 'card_101',
        'template_properties': {
          'body': {
            'instrument_id': 'card_101',
            'text_3': '•• 1234',
            'text_4': 'Aditi Sharma',
            'asset_1': {'url': 'https://example.com/card-a.png'},
            'asset_2': {'url': 'https://example.com/visa.png'},
            'asset_3': {'url': 'https://example.com/mini-card.png'},
            'statement': {
              'text_1': '₹50,000.00',
              'text_2': 'DUE ON 18 SEP',
              'cta_1': {'title': 'Pay now'},
            },
            'flipper_pill': [
              {
                'type': 'pending_action',
                'cta_1': {'title': '2 pending actions'},
              },
            ],
          },
        },
      },
    ],
  };

  test('repository fetches bills from mock API payload', () async {
    final client = ApiClient(
      client: MockClient((request) async {
        expect(request.url.toString(), contains('/p87/card-management'));
        final payload = utf8.encode(jsonEncode(mockPayload));
        return http.Response.bytes(
          payload,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final repository = CardsRepositoryImpl(CardsRemoteDataSourceImpl(client));
    final result = await repository.getBills();

    expect(result, isA<BillsData>());
    expect(result.cards, hasLength(1));
    expect(result.cards.first.hasDue, isTrue);
    expect(result.statement.dueHeading, 'STATEMENT DUE FOR 1 CARD');
    expect(result.cards.first.pendingActionsText, '2 pending actions');
  });

  testWidgets('app renders the statement header and cards area', (
    tester,
  ) async {
    await tester.pumpWidget(BillsApp(repository: mockRepository));
    await tester.pumpAndSettle();

    expect(find.text('STATEMENT DUE FOR 1 CARD'), findsOneWidget);
    expect(find.text('TOTAL DUE'), findsWidgets);
    expect(find.byType(BillsApp), findsOneWidget);
  });

  testWidgets('left swipe opens the detail panel for the active card', (
    tester,
  ) async {
    await tester.pumpWidget(BillsApp(repository: mockRepository));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const ValueKey('cards_scroller')),
      const Offset(-200, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('SEPTEMBER 7TH'), findsOneWidget);
    expect(find.text('latest statement'), findsOneWidget);
  });

  testWidgets('a moderate left swipe still opens the detail panel', (
    tester,
  ) async {
    await tester.pumpWidget(BillsApp(repository: mockRepository));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const ValueKey('cards_scroller')),
      const Offset(-60, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('SEPTEMBER 7TH'), findsOneWidget);
    expect(find.text('latest statement'), findsOneWidget);
  });

  testWidgets('long press opens the detail panel for the active card', (
    tester,
  ) async {
    await tester.pumpWidget(BillsApp(repository: mockRepository));
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(const ValueKey('cards_scroller')));
    await tester.pumpAndSettle();

    expect(find.text('SEPTEMBER 7TH'), findsOneWidget);
    expect(find.text('latest statement'), findsOneWidget);
  });

  testWidgets('card stack animation stays within the acceptable frame budget', (
    tester,
  ) async {
    final timings = <Duration>[];
    final callback = (List<FrameTiming> frameTimings) {
      for (final frame in frameTimings) {
        timings.add(frame.totalSpan);
      }
    };

    SchedulerBinding.instance.addTimingsCallback(callback);
    addTearDown(() {
      SchedulerBinding.instance.removeTimingsCallback(callback);
    });

    await tester.pumpWidget(BillsApp(repository: mockRepository));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('cards_scroller')),
      const Offset(0, -220),
    );
    await tester.pump();

    final longestFrame = timings.isEmpty
        ? Duration.zero
        : timings.reduce((a, b) => a > b ? a : b);
    expect(longestFrame.inMilliseconds, lessThanOrEqualTo(100));
    expect(
      timings.any((frame) => frame > const Duration(milliseconds: 100)),
      isFalse,
    );
  });
}

class _MockCardsRepository implements CardsRepository {
  _MockCardsRepository(this._data);

  final BillsData _data;

  @override
  Future<BillsData> getBills() async => _data;
}
