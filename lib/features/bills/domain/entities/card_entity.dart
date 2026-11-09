import 'package:equatable/equatable.dart';

class CardEntity extends Equatable {
  final String id;
  final String last4Text; // "•• 1234"
  final String holder;
  final String backgroundUrl; // card art
  final String miniCardUrl;
  final String? networkLogoUrl; // e.g. RuPay
  final String? amountText; // "₹50,000.00" (only for the card with a due)
  final String? dueText; // "DUE ON 18 SEP"
  final String payTitle;
  final String? pendingActionsText; // "2 pending actions"
  final bool hasViewDetails;

  const CardEntity({
    required this.id,
    required this.last4Text,
    required this.holder,
    required this.backgroundUrl,
    required this.miniCardUrl,
    required this.payTitle,
    this.networkLogoUrl,
    this.amountText,
    this.dueText,
    this.pendingActionsText,
    this.hasViewDetails = false,
  });

  bool get hasDue => amountText != null;
  bool get hasPill => pendingActionsText != null || hasViewDetails;

  @override
  List<Object?> get props => [
    id,
    last4Text,
    holder,
    backgroundUrl,
    miniCardUrl,
    networkLogoUrl,
    amountText,
    dueText,
    payTitle,
    pendingActionsText,
    hasViewDetails,
  ];
}
