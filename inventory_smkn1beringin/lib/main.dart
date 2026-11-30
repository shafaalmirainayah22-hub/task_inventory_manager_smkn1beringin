import 'package:flutter/material.dart';
import 'models/item_model.dart';
import 'screen/admin_dashboard.dart';
import 'screen/login_screen.dart';
import 'screen/user_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await UserStore.loadUsers();

  // Kalau sebelumnya sudah login dan belum logout, langsung masuk ke
  // dashboard tanpa melalui halaman login.
  final savedUser = await UserStore.restoreSession();

  runApp(TaskInventoryApp(savedUser: savedUser));
}

class TaskInventoryApp extends StatelessWidget {
  final User? savedUser;

  const TaskInventoryApp({super.key, this.savedUser});

  Widget _startPage() {
    final user = savedUser;

    if (user == null) return const LoginScreen();

    return user.role == 'admin'
        ? AdminDashboard(user: user)
        : UserDashboard(user: user);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task & Inventory Manager',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xffe937bc),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xffe937bc),
          foregroundColor: Color(0xff25243a),
          elevation: 0,
        ),
      ),
      home: _startPage(),
    );
  }
}