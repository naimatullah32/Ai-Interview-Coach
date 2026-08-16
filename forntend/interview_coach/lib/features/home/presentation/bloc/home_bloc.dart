import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/session_summary.dart';
import '../../domain/repositories/home_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository repository;

  HomeBloc(this.repository) : super(const HomeState()) {
    on<HistoryRequested>(_onRequested);
    on<HistoryRefreshed>(_onRefreshed);
  }

  Future<void> _onRequested(
      HistoryRequested event,
      Emitter<HomeState> emit,
      ) async {
    emit(state.copyWith(status: HomeStatus.loading));
    await _load(event.userId, emit);
  }

  Future<void> _onRefreshed(
      HistoryRefreshed event,
      Emitter<HomeState> emit,
      ) async {
    await _load(event.userId, emit);
  }

  Future<void> _load(String userId, Emitter<HomeState> emit) async {
    try {
      final sessions = await repository.getHistory(userId);
      emit(state.copyWith(status: HomeStatus.success, sessions: sessions));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: HomeStatus.failure,
        errorMessage: f.message,
      ));
    }
  }
}