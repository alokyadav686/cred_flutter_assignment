import 'package:card_management_screen/features/bills/domain/entities/bills_data.dart';
import 'package:card_management_screen/features/bills/domain/repositories/cards_repository.dart';

import '../datasources/cards_remote_data_source.dart';

class CardsRepositoryImpl implements CardsRepository {
  final CardsRemoteDataSource _remote;
  CardsRepositoryImpl(this._remote);

  @override
  Future<BillsData> getBills() => _remote.fetchBills();
}
