import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String email;
  @HiveField(3)
  String password;
  @HiveField(4)
  bool isAdmin;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.isAdmin = false,
  });

  static UserModel fromMap(Map<String, Object?> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
      isAdmin: (map['isAdmin'] is int)
          ? (map['isAdmin'] as int) == 1
          : (map['isAdmin'] as bool? ?? false),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'isAdmin': isAdmin ? 1 : 0,
    };
  }
}
