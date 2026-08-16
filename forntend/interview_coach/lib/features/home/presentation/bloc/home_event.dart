part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class HistoryRequested extends HomeEvent {
  final String userId;
  const HistoryRequested(this.userId);
  @override
  List<Object?> get props => [userId];
}

class HistoryRefreshed extends HomeEvent {
  final String userId;
  const HistoryRefreshed(this.userId);
  @override
  List<Object?> get props => [userId];
}