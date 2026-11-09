import 'package:card_management_screen/core/constants/api_constants.dart';
import 'package:card_management_screen/core/error/app_exception.dart';
import 'package:card_management_screen/core/network/api_client.dart';

import '../models/bills_response_model.dart';

abstract class CardsRemoteDataSource {
  Future<BillsResponseModel> fetchBills();
}

class CardsRemoteDataSourceImpl implements CardsRemoteDataSource {
  final ApiClient _client;
  CardsRemoteDataSourceImpl(this._client);

  @override
  Future<BillsResponseModel> fetchBills() async {
    final json = await _client.get(ApiConstants.cardManagement);
    try {
      return BillsResponseModel.fromJson(json);
    } catch (_) {
      throw const ParsingException();
    }
  }
}
