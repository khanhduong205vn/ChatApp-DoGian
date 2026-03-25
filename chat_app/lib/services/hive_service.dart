import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';

class HiveService {
  static const String userBoxName = 'users';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(UserModelAdapter());
    await Hive.openBox<UserModel>(userBoxName);
  }

  static Box<UserModel> get userBox => Hive.box<UserModel>(userBoxName);

  static Future<void> addUser(UserModel user) async {
    await userBox.add(user);
  }

  static UserModel? getUserByEmail(String email) {
    try {
      return userBox.values.firstWhere((user) => user.email == email);
    } catch (_) {
      return null;
    }
  }

  static UserModel? login(String email, String password, {bool admin = false}) {
    try {
      return userBox.values.firstWhere(
        (user) =>
            user.email == email &&
            user.password == password &&
            user.isAdmin == admin,
      );
    } catch (_) {
      return null;
    }
  }

  static List<UserModel> getAllUsers() {
    return userBox.values.where((user) => !user.isAdmin).toList();
  }

  static Future<void> updateUser(int key, UserModel user) async {
    await userBox.put(key, user);
  }

  static Future<void> deleteUser(int key) async {
    await userBox.delete(key);
  }
}
