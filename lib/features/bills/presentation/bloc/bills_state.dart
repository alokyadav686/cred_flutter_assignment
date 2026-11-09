part of 'bills_bloc.dart';

sealed class BillsState extends Equatable {
  const BillsState();
  @override
  List<Object?> get props => [];
}

class BillsInitial extends BillsState {
  const BillsInitial();
}

class BillsLoading extends BillsState {
  const BillsLoading();
}

class BillsLoaded extends BillsState {
  final BillsData data;
  const BillsLoaded(this.data);
  @override
  List<Object?> get props => [data];
}

class BillsFailure extends BillsState {
  final String message;
  const BillsFailure(this.message);
  @override
  List<Object?> get props => [message];
}
