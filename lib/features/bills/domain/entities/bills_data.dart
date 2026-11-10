import 'package:equatable/equatable.dart';

import 'card_entity.dart';
import 'statement_summary.dart';

class BillsData extends Equatable {
  final String walletBalance;
  final StatementSummary statement;
  final List<CardEntity> cards;

  const BillsData({
    required this.walletBalance,
    required this.statement,
    required this.cards,
  });

  @override
  List<Object?> get props => [walletBalance, statement, cards];
}
