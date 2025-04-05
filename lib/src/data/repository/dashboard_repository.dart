import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

final class DashboardRepository extends BaseRepository {
  DashboardRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<DashboardData> getDashboard() async {
    final responseData = await _apiService.getDashboard();
    return responseData;
  }
}
