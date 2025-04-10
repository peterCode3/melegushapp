import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

final class CommonRepository extends BaseRepository {
  CommonRepository({required LocalStorageService localStorageService}) : _localStorageService = localStorageService;

  final LocalStorageService _localStorageService;

  String? getLanguageCode() {
    return _localStorageService.languageCode;
  }

  void updateLanguageCode(String languageCode) {
    _localStorageService.languageCode = languageCode;
  }
}
