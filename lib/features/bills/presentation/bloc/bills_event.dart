part of 'bills_bloc.dart';

sealed class BillsEvent extends Equatable {
  const BillsEvent();
  @override
  List<Object?> get props => [];
}

class BillsLoadRequested extends BillsEvent {
  const BillsLoadRequested();
}

class BillsRefreshRequested extends BillsEvent {
  const BillsRefreshRequested();
}
