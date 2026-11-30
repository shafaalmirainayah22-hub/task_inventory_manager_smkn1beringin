import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class User {
  final String name;
  final String username;
  final String password;
  final String role;
  bool approved;

  User({
    required this.name,
    required this.username,
    required this.password,
    required this.role,
    this.approved = false,
  });
}

class UserStore {
  static const String _key = 'task_inventory_users';
  
    // Alamat server di laptop. Ganti kalau IP laptop berubah.
  static const String serverUrl = 'http://192.168.0.39:4545';

  static final List<User> users = [
    User(
      name: 'AdminSuper',
      username: 'admin',
      password: '22072010',
      role: 'admin',
      approved: true,
    ),
  ];

    static Future<void> loadUsers() async {
    final response = await http
        .get(Uri.parse('$serverUrl/accounts'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('server tidak merespons');
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;

    // Buang semua akun lama kecuali admin bawaan, lalu isi ulang dari server.
    users.removeWhere(
      (user) =>
          user.username.toLowerCase() !=
          superAdminUsername.toLowerCase(),
    );

    for (final row in decoded) {
      final data = Map<String, dynamic>.from(row as Map);
      final username = data['username'] as String;

      if (username.toLowerCase() == superAdminUsername.toLowerCase()) {
        continue;
      }

      users.add(
        User(
          name: (data['name'] ?? username) as String,
          username: username,
          password: data['password'] as String,
          role: data['role'] as String,
          approved: data['approvalStatus'] == 'Disetujui',
        ),
      );
    }
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    final savedUsers = users
        // Hanya akun admin bawaan yang tidak disimpan (sudah ada di kode).
        // Semua akun user, termasuk yang namanya "user1", ikut disimpan.
        .where((user) => user.username != 'admin')
        .map(
          (user) => {
            'name': user.name,
            'username': user.username,
            'password': user.password,
            'role': user.role,
            'approved': user.approved,
          },
        )
        .toList();

    await prefs.setString(_key, jsonEncode(savedUsers));
  }

  // ---------- Sesi login (supaya tidak perlu login ulang) ----------

  static const String _sessionKey = 'task_inventory_session';

  /// Simpan username yang sedang login.
  static Future<void> saveSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, username);
  }

  /// Hapus sesi (dipanggil saat Logout).
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  /// Ambil akun yang terakhir login. Mengembalikan null kalau belum ada
  /// sesi, akunnya sudah tidak ada, atau user belum disetujui admin.
  static Future<User?> restoreSession() async {
        try {
      await loadUsers();
    } catch (_) {
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_sessionKey);
    if (username == null) return null;

    for (final user in users) {
      if (user.username.toLowerCase() == username.toLowerCase()) {
        if (!user.approved) return null;
        return user;
      }
    }

    return null;
  }

  static Future<User?> login(
    String username,
    String password,
  ) async {
    await loadUsers();

    for (final user in users) {
      if (user.username.toLowerCase() ==
              username.trim().toLowerCase() &&
          user.password == password) {
        return user;
      }
    }

    return null;
  }

  /// Kode rahasia untuk mendaftar sebagai admin.
  /// GANTI dengan kode milikmu sendiri, lalu hanya beri tahu orang yang
  /// memang berhak jadi admin (misalnya guru / pembina).
  static const String adminSecretCode = 'ADMIN2026';

  /// Admin utama (akun bawaan). Hanya dia yang bisa menyetujui admin baru.
  static const String superAdminUsername = 'admin';

    static Future<String?> register({
    required String name,
    required String username,
    required String password,
    String role = 'user',
    String adminCode = '',
  }) async {
    final cleanName = name.trim();
    final cleanUsername = username.trim();
    final isAdmin = role == 'admin';

    if (isAdmin && adminCode.trim() != adminSecretCode) {
      return 'kode admin salah';
    }

    if (cleanName.isEmpty || cleanUsername.isEmpty) {
      return 'nama dan username wajib diisi';
    }

    if (password.length < 6) {
      return 'password minimal 6 karakter';
    }

    // Username admin bawaan tidak boleh dipakai.
    if (cleanUsername.toLowerCase() == superAdminUsername.toLowerCase()) {
      return 'username sudah digunakan';
    }

    try {
      final response = await http
          .post(
            Uri.parse('$serverUrl/accounts'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': cleanName,
              'username': cleanUsername,
              'password': password,
              'role': isAdmin ? 'admin' : 'user',
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) return null;
      if (response.statusCode == 409) return 'username sudah digunakan';
      return 'registrasi gagal. coba lagi.';
    } catch (_) {
      return 'tidak dapat terhubung ke server';
    }
  }

  /// Hapus akun (admin utama tidak bisa dihapus).
  static Future<void> deleteUser(String username) async {
    await loadUsers();

    if (username.toLowerCase() == superAdminUsername.toLowerCase()) {
      throw Exception('admin utama tidak dapat dihapus');
    }

    users.removeWhere(
      (user) => user.username.toLowerCase() == username.toLowerCase(),
    );

    await _save();
  }

    static Future<void> setApproval(
    String username,
    bool approved,
  ) async {
    final response = await http
        .put(
          Uri.parse('$serverUrl/accounts'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'approvalStatus': approved ? 'Disetujui' : 'Menunggu',
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 404) {
      throw Exception('akun tidak ditemukan');
    }

    if (response.statusCode != 200) {
      throw Exception('gagal memperbarui status');
    }

    await loadUsers();
  }
}

class ItemModel {
  final String id;
  final String name;
  final String category;
  final int price;
  int stock;

  ItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'stock': stock,
      };

  factory ItemModel.fromJson(Map<String, dynamic> json) => ItemModel(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        price: json['price'] as int,
        stock: json['stock'] as int,
      );
}