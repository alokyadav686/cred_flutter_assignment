import 'package:get_it/get_it.dart';

import '../../features/bills/data/datasources/cards_remote_data_source.dart';
import '../../features/bills/data/repositories/cards_repository_impl.dart';
import '../../features/bills/domain/repositories/cards_repository.dart';
import '../network/api_client.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<CardsRemoteDataSource>(
    () => CardsRemoteDataSourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<CardsRepository>(
    () => CardsRepositoryImpl(sl<CardsRemoteDataSource>()),
  );
}
