import 'app_config.dart';

class LoggedInMemberLocalStorage {
  static const String isLogin = "is_login";
  static const String isToken = "is_token";

  ///user details
  static const String isUser = "is_user";
  static const String deviceToken = "deviceToken";

  static const String roleId = "roleId";

  static String? get currentRoleId =>
      AppConfig().preferences?.getString(roleId);

  static bool get isAdmin => currentRoleId == "1" || currentRoleId == "2";

  static bool get isClient => currentRoleId == "3" || currentRoleId == "4";
}
