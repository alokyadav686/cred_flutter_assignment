import 'package:equatable/equatable.dart';

class StatementSummary extends Equatable {
  final String dueHeading;
  final String dueAmountText;
  final String dueTabLabel;
  final int dueCount;
  final String payBillTitle;
  final String recentTabLabel;
  final String recentAmountText;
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
