import 'package:card_management_screen/core/utils/json_utils.dart';
import 'package:card_management_screen/features/bills/domain/entities/bills_data.dart';

import 'card_model.dart';
import 'statement_summary_model.dart';

class BillsResponseModel extends BillsData {
  const BillsResponseModel({
    required super.walletBalance,
    required super.statement,
    required super.cards,
  });

  factory BillsResponseModel.fromJson(Map<String, dynamic> json) {
    final items = json.objList('items');

    Map<String, dynamic>? firstOf(String template) {
      for (final i in items) {
        if (i['template_name'] == template) return i;
      }
      return null;
    }

    final topBar =
        firstOf('cm_top_bar')
            ?.obj('template_properties')
            .obj('body')
            .obj('cta_1')
            .text('title') ??
        '';

    final cardItems = items
        .where((i) => i['template_name'] == 'cm_card_instrument')
        .toList();

    return BillsResponseModel(
      walletBalance: stripTags(topBar),
      statement: StatementSummaryModel.fromJson(
        firstOf('unbilled_statement_info_section_v2'),
      ),
      cards: [
        for (var i = 0; i < cardItems.length; i++)
          CardModel.fromJson(cardItems[i], i),
      ],
    );
  }
}
