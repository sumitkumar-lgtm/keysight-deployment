import 'package:flutter/material.dart';

import '../models/models.dart';

class UserProvider extends ChangeNotifier {
  User? user;

  void setUser(final User user) {
    this.user = user;
    notifyListeners();
  }

  void clearUser() {
    user = null;
    notifyListeners();
  }
}
