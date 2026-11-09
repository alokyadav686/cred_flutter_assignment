import '../entities/bills_data.dart';

abstract class CardsRepository {
  Future<BillsData> getBills();
}
