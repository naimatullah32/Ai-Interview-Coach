import '../entities/session_summary.dart';

abstract class HomeRepository {
  Future<List<SessionSummary>> getHistory(String userId);
}