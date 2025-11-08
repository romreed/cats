import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:logger/logger.dart';
import '../../data/models/daily_cat.dart';
import '../../data/repositories/daily_cats_repository_interface.dart';

part 'daily_cat_state.dart';

class DailyCatCubit extends Cubit<DailyCatState> {
  DailyCatCubit({
    required DailyCatsRepository repository,
    required Logger logger,
  })  : _repository = repository,
        _logger = logger,
        super(DailyCatInitialState());

  final DailyCatsRepository _repository;
  final Logger _logger;

  Future<void> loadDailyCat() async {
    emit(DailyCatLoadingState());

    try {
      final dailyCat = await _repository.getDailyCat();
      final history = await _repository.getCatsHistory();

      emit(DailyCatLoadedState(
        dailyCat: dailyCat,
        history: history,
      ));

      _logger.i('Loaded daily cat: ${dailyCat.cat.id}');
    } catch (e, stackTrace) {
      _logger.e('Error loading daily cat: $e', error: e, stackTrace: stackTrace);
      emit(DailyCatErrorState(errorMessage: e.toString()));
    }
  }

  Future<void> loadHistory() async {
    try {
      final history = await _repository.getCatsHistory();
      emit(DailyCatHistoryLoadedState(history: history));
      _logger.i('Loaded history: ${history.length} cats');
    } catch (e, stackTrace) {
      _logger.e('Error loading history: $e', error: e, stackTrace: stackTrace);
      emit(DailyCatErrorState(errorMessage: e.toString()));
    }
  }

  Future<void> shiftCatsBackOneDay() async {
    try {
      await _repository.shiftCatsBackOneDay();
      _logger.i('Cats shifted back one day');
      // rebooting the cat of the day after the shift
      // await loadDailyCat();
    } catch (e, stackTrace) {
      _logger.e('Error shifting cats: $e', error: e, stackTrace: stackTrace);
      emit(DailyCatErrorState(errorMessage: e.toString()));
    }
  }
}
