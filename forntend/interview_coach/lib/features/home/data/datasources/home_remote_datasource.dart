import '../../../../core/network/api_client.dart';
import '../models/session_summary_model.dart';

abstract class HomeRemoteDataSource {
  Future<List<SessionSummaryModel>> getHistory(String userId);
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final ApiClient client;
  HomeRemoteDataSourceImpl(this.client);

  @override
  Future<List<SessionSummaryModel>> getHistory(String userId) async {
    final data = await client.get('/interview/history/$userId');
    return (data as List)
        .map((e) => SessionSummaryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}