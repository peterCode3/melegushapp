import 'package:melegush/src/core/core.dart';

import '../services/api_service.dart';
import '../services/local_storage_service.dart';

final class UserRepository extends BaseRepository {
  UserRepository({required LocalStorageService localStorageService, required ApiService apiService})
    : _localStorageService = localStorageService,
      _apiService = apiService;

  final LocalStorageService _localStorageService;
  final ApiService _apiService;
}
