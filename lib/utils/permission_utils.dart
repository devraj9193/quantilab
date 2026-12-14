
import 'package:flutter/material.dart';

import '../controllers/models/auth_models/login_model.dart';

class PermissionUtils {
  static bool isReadonly(UserDetails? userDetails) {
    debugPrint("Role Id : ${userDetails?.roleId}");
    return userDetails?.roleId == 3;
  }
}
