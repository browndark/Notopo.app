import 'dart:convert';

// Fallback storage para web usando mapa em memória
class _InMemoryStorage {
  static final _InMemoryStorage _instance = _InMemoryStorage._();
  final Map<String, String> _data = {};

  factory _InMemoryStorage() => _instance;

  _InMemoryStorage._();

  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }

  Future<String?> getString(String key) async {
    return _data[key];
  }

  Future<void> remove(String key) async {
    _data.remove(key);
  }
}

class StorageService {
  static const String _userKey = 'user_data';
  static const String _usersListKey = 'users_list';
  static const String _rankingsKey = 'rankings_data';
  static const String _votesKey = 'votes_data';
  static const String _authTokenKey = 'auth_token';
  static final _storage = _InMemoryStorage();

  static Future<void> saveUser(Map<String, dynamic> userData) async {
    await _storage.setString(_userKey, jsonEncode(userData));
    await _addUserToList(userData);
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final data = await _storage.getString(_userKey);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  static Future<void> _addUserToList(Map<String, dynamic> userData) async {
    final data = await _storage.getString(_usersListKey);
    List<Map<String, dynamic>> users = [];
    
    if (data != null) {
      users = List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    
    final exists = users.any((u) => u['email'] == userData['email']);
    if (!exists) {
      users.add(userData);
      await _storage.setString(_usersListKey, jsonEncode(users));
    }
  }

  static Future<List<Map<String, dynamic>>> getUsers() async {
    final data = await _storage.getString(_usersListKey);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  static Future<void> clearUser() async {
    await _storage.remove(_userKey);
    await _storage.remove(_authTokenKey);
  }

  static Future<void> saveRankings(List<Map<String, dynamic>> rankings) async {
    await _storage.setString(_rankingsKey, jsonEncode(rankings));
  }

  static Future<List<Map<String, dynamic>>> getRankings() async {
    final data = await _storage.getString(_rankingsKey);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  static Future<void> saveVote(String rankingId, String itemId) async {
    final data = await _storage.getString(_votesKey);
    List<Map<String, String>> votes = [];
    
    if (data != null) {
      votes = List<Map<String, String>>.from(
        jsonDecode(data).map((v) => Map<String, String>.from(v as Map))
      );
    }
    
    votes.add({'rankingId': rankingId, 'itemId': itemId});
    await _storage.setString(_votesKey, jsonEncode(votes));
  }

  static Future<List<Map<String, String>>> getVotes() async {
    final data = await _storage.getString(_votesKey);
    if (data == null) return [];
    return List<Map<String, String>>.from(
      jsonDecode(data).map((v) => Map<String, String>.from(v as Map))
    );
  }
}
