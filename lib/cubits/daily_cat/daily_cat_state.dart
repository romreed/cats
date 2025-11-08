part of 'daily_cat_cubit.dart';

sealed class DailyCatState extends Equatable {
  const DailyCatState();

  @override
  List<Object?> get props => [];
}

class DailyCatInitialState extends DailyCatState {}

class DailyCatLoadingState extends DailyCatState {}

class DailyCatLoadedState extends DailyCatState {
  final DailyCat dailyCat;
  final List<DailyCat> history;

  const DailyCatLoadedState({
    required this.dailyCat,
    required this.history,
  });

  @override
  List<Object?> get props => [dailyCat, history];
}

class DailyCatErrorState extends DailyCatState {
  final String errorMessage;

  const DailyCatErrorState({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

class DailyCatHistoryLoadedState extends DailyCatState {
  final List<DailyCat> history;

  const DailyCatHistoryLoadedState({required this.history});

  @override
  List<Object?> get props => [history];
}
