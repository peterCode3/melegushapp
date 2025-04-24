import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:url_launcher/url_launcher_string.dart';

final class CommonRepository extends BaseRepository {
  CommonRepository({required LocalStorageService localStorageService, required AppEnvironment environment})
    : _localStorageService = localStorageService,
      _environment = environment;

  final LocalStorageService _localStorageService;
  final AppEnvironment _environment;

  String? getLanguageCode() {
    return _localStorageService.languageCode;
  }

  void updateLanguageCode(String languageCode) {
    _localStorageService.languageCode = languageCode;
  }

  void openContactForm() {
    launchUrlString('${_environment.baseUrl}/contact', mode: LaunchMode.externalApplication);
  }
}
