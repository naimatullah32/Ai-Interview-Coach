part of 'home_bloc.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<SessionSummary> sessions;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.sessions = const [],
    this.errorMessage,
  });

  bool get isEmpty => sessions.isEmpty;

  int get averageScore {
    if (sessions.isEmpty) return 0;
    final total = sessions.fold<int>(0, (sum, s) => sum + s.overallScore);
    return (total / sessions.length).round();
  }

  int get bestScore => sessions.isEmpty
      ? 0
      : sessions.map((s) => s.overallScore).reduce((a, b) => a > b ? a : b);

  /// Chart ke liye oldest → newest, last 7
  List<SessionSummary> get trend {
    final sorted = List<SessionSummary>.from(sessions)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return sorted.length > 7 ? sorted.sublist(sorted.length - 7) : sorted;
  }

  HomeState copyWith({
    HomeStatus? status,
    List<SessionSummary>? sessions,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      sessions: sessions ?? this.sessions,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, sessions, errorMessage];
}