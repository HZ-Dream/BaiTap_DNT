import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String _userKey = 'current_user';
  static const String _usersKey = 'all_users';

  // Đăng ký tài khoản
  Future<User?> register(String username, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    Map<String, dynamic> users = {};
    if (usersJson != null) {
      users = json.decode(usersJson);
    }

    if (users.containsKey(email)) {
      throw Exception('Email đã được sử dụng');
    }

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      email: email,
    );

    users[email] = {
      ...user.toJson(),
      'password': password,
    };

    await prefs.setString(_usersKey, json.encode(users));
    await prefs.setString(_userKey, json.encode(user.toJson()));
    return user;
  }

  // Đăng nhập
  Future<User?> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) throw Exception('Tài khoản không tồn tại');

    final users = json.decode(usersJson) as Map<String, dynamic>;
    if (!users.containsKey(email)) throw Exception('Email không tồn tại');

    final userData = users[email] as Map<String, dynamic>;
    if (userData['password'] != password) throw Exception('Mật khẩu không đúng');

    final user = User.fromJson(userData);
    await prefs.setString(_userKey, json.encode(userData));
    return user;
  }

  // Lấy user hiện tại
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;
    return User.fromJson(json.decode(userJson));
  }

  // Đăng xuất
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // Toggle like bài hát
  Future<User?> toggleLikeSong(User user, String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return null;

    final users = json.decode(usersJson) as Map<String, dynamic>;
    final userData = Map<String, dynamic>.from(users[user.email]);

    List<String> liked = List<String>.from(userData['likedSongIds'] ?? []);
    if (liked.contains(songId)) {
      liked.remove(songId);
    } else {
      liked.add(songId);
    }
    userData['likedSongIds'] = liked;
    users[user.email] = userData;

    await prefs.setString(_usersKey, json.encode(users));
    await prefs.setString(_userKey, json.encode(userData));

    return User.fromJson(userData);
  }
}
