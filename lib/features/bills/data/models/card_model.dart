import 'package:card_management_screen/core/utils/json_utils.dart';
import 'package:card_management_screen/features/bills/domain/entities/card_entity.dart';

class CardModel extends CardEntity {
  const CardModel({
    required super.id,
    required super.last4Text,
    required super.holder,
    required super.backgroundUrl,
    required super.miniCardUrl,
    required super.payTitle,
    super.networkLogoUrl,
    super.amountText,
    super.dueText,
    super.pendingActionsText,
    super.hasViewDetails,
  });

  /// [item] = one item of `items[]` whose template_name == cm_card_instrument
  factory CardModel.fromJson(Map<String, dynamic> item, int index) {
    final body = item.obj('template_properties').obj('body');
    final statement = body.obj('statement');

    // flipper pills: pending_action / view_details
    String? pending;
    var hasView = false;
    for (final p in body.objList('flipper_pill')) {
      final title = stripTags(p.obj('cta_1').text('title'));
      switch (p.text('type')) {
        case 'pending_action':
          if (title.isNotEmpty) pending = title;
        case 'view_details':
          hasView = true;
      }
    }

    String? orNull(String s) => s.isEmpty ? null : s;

    var id = body.text('instrument_id');
    if (id.isEmpty) id = item.text('external_id');
    if (id.isEmpty) id = 'card_$index';

    final payTitle = statement.obj('cta_1').text('title');

    return CardModel(
      id: id,
      last4Text: body.text('text_3'),
      holder: body.text('text_4').toUpperCase(),
      backgroundUrl: body.obj('asset_1').text('url'),
      miniCardUrl: body.obj('asset_3').text('url'),
      networkLogoUrl: orNull(body.obj('asset_2').text('url')),
      amountText: orNull(statement.text('text_1')),
      dueText: orNull(statement.text('text_2')),
      payTitle: payTitle.isEmpty ? 'Pay now' : payTitle,
      pendingActionsText: pending,
      hasViewDetails: hasView,
    );
  }
}
