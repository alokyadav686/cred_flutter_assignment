import 'package:equatable/equatable.dart';

class StatementSummary extends Equatable {
  final String dueHeading; // STATEMENT DUE FOR 1 CARD
  final String dueAmountText; // ₹50,000.00
  final String dueTabLabel; // TOTAL DUE
  final int dueCount;
  final String payBillTitle; // Pay bill
  final String recentTabLabel; // RECENT SPENDS
  final String recentAmountText; // ₹0.00
  final String? cashbackText;

  const StatementSummary({
    required this.dueHeading,
    required this.dueAmountText,
    required this.dueTabLabel,
    required this.dueCount,
    required this.payBillTitle,
    required this.recentTabLabel,
    required this.recentAmountText,
    this.cashbackText,
  });

  @override
  List<Object?> get props => [
    dueHeading,
    dueAmountText,
    dueTabLabel,
    dueCount,
    payBillTitle,
    recentTabLabel,
    recentAmountText,
    cashbackText,
  ];
}
