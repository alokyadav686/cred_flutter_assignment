import 'package:card_management_screen/core/utils/json_utils.dart';
import 'package:card_management_screen/features/bills/domain/entities/statement_summary.dart';

class StatementSummaryModel extends StatementSummary {
  const StatementSummaryModel({
    required super.dueHeading,
    required super.dueAmountText,
    required super.dueTabLabel,
    required super.dueCount,
    required super.payBillTitle,
    required super.recentTabLabel,
    required super.recentAmountText,
    super.cashbackText,
  });

  /// [item] = item with template_name == unbilled_statement_info_section_v2
  factory StatementSummaryModel.fromJson(Map<String, dynamic>? item) {
    final props = item?.obj('template_properties') ?? const <String, dynamic>{};
    final body = props.obj('body');
    final due = body.obj('statement');
    final recent = body.obj('unbilled');

    // cashback text lives in child_list[0].body.flipper_config[0].text_1
    String? cashback;
    final children = props.objList('child_list');
    if (children.isNotEmpty) {
      final flips = children.first
          .obj('template_properties')
          .obj('body')
          .objList('flipper_config');
      if (flips.isNotEmpty) {
        final t = stripTags(flips.first.text('text_1'));
        if (t.isNotEmpty) cashback = t;
      }
    }

    return StatementSummaryModel(
      dueHeading: due.text('text_1'),
      dueAmountText: due.text('text_2'),
      dueTabLabel: due.text('text_3'),
      dueCount: (due['due_count'] as num?)?.toInt() ?? 0,
      payBillTitle: due.obj('cta_2').text('title'),
      recentTabLabel: recent.text('text_3'),
      recentAmountText: recent.text('text_2'),
      cashbackText: cashback,
    );
  }
}
