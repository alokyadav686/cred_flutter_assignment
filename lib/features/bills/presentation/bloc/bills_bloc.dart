import 'package:card_management_screen/core/error/app_exception.dart';
import 'package:card_management_screen/features/bills/domain/entities/bills_data.dart';
import 'package:card_management_screen/features/bills/domain/repositories/cards_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'bills_event.dart';
part 'bills_state.dart';

class BillsBloc extends Bloc<BillsEvent, BillsState> {
  final CardsRepository _repo;

  BillsBloc(this._repo) : super(const BillsInitial()) {
    on<BillsLoadRequested>(_onLoad);
    on<BillsRefreshRequested>(_onRefresh);
  }

  Future<void> _onLoad(BillsLoadRequested e, Emitter<BillsState> emit) async {
    emit(const BillsLoading());
    await _fetch(emit);
  }

  // no spinner, current data stays on screen until new data arrives
  Future<void> _onRefresh(BillsRefreshRequested e, Emitter<BillsState> emit) =>
      _fetch(emit);

  Future<void> _fetch(Emitter<BillsState> emit) async {
    try {
      emit(BillsLoaded(await _repo.getBills()));
    } on AppException catch (e) {
      emit(BillsFailure(e.message));
    } catch (_) {
      emit(const BillsFailure('Something went wrong.'));
    }
  }
}
