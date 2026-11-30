import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item_model.dart';
import 'login_screen.dart';

final taskList = <TaskData>[
  TaskData(title: 'Tugas Mobile', time: '08:00 - 10:00'),
  TaskData(title: 'Belajar buat ujian mid', time: '10:00 - 11:30'),
  TaskData(title: 'Baca buku', time: '13:00 - 14:00'),
  TaskData(title: 'Kerjakan project sekolah', time: '15:00 - 17:00'),
];

final itemList = <ItemModel>[
  ItemModel(
    id: '1',
    name: 'Pulpen',
    category: 'Alat Tulis',
    price: 3000,
    stock: 3,
  ),
  ItemModel(
    id: '2',
    name: 'Buku Tulis',
    category: 'Buku',
    price: 5000,
    stock: 5,
  ),
  ItemModel(
    id: '3',
    name: 'Penghapus',
    category: 'Alat Tulis',
    price: 2000,
    stock: 8,
  ),
];

const appPink = Color(0xffe937bc);
const appBackground = Color(0xfffff8fb);

class TaskData {
  String title;
  String time;
  bool completed;

  TaskData({
    required this.title,
    required this.time,
    this.completed = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'time': time,
        'completed': completed,
      };

  factory TaskData.fromJson(Map<String, dynamic> json) => TaskData(
        title: json['title'] as String,
        time: json['time'] as String,
        completed: json['completed'] == true,
      );
}

/// Menyimpan taskList & itemList ke penyimpanan HP (shared_preferences)
/// supaya data tidak hilang saat aplikasi ditutup.
class DataStore {
  static const String _taskKey = 'task_inventory_tasks';
  static const String _itemKey = 'task_inventory_items';
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final rawTasks = prefs.getString(_taskKey);
      final rawItems = prefs.getString(_itemKey);

      // Kalau sudah pernah disimpan, ganti data contoh dengan data tersimpan.
      if (rawTasks != null) {
        final list = jsonDecode(rawTasks) as List<dynamic>;
        taskList
          ..clear()
          ..addAll(
            list.map(
              (e) => TaskData.fromJson(Map<String, dynamic>.from(e as Map)),
            ),
          );
      }

      if (rawItems != null) {
        final list = jsonDecode(rawItems) as List<dynamic>;
        itemList
          ..clear()
          ..addAll(
            list.map(
              (e) => ItemModel.fromJson(Map<String, dynamic>.from(e as Map)),
            ),
          );
      }
    } catch (e) {
      debugPrint('Gagal memuat data: $e');
    }

    _loaded = true;
  }

  static Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _taskKey,
        jsonEncode(taskList.map((t) => t.toJson()).toList()),
      );
      await prefs.setString(
        _itemKey,
        jsonEncode(itemList.map((i) => i.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Gagal menyimpan data: $e');
    }
  }
}

class UserDashboard extends StatefulWidget {
  final User user;

  const UserDashboard({super.key, required this.user});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    DataStore.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(user: widget.user),
      const TaskPage(),
      const InventoryPage(),
      ProfilePage(user: widget.user),
    ];

    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: appPink,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_outlined),
            activeIcon: Icon(Icons.task),
            label: 'Task',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  final User user;

  const DashboardPage({super.key, required this.user});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    final completed = taskList.where((t) => t.completed).length;

    return Container(
      color: appBackground,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: appPink.withValues(alpha: .12),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo_sekolah.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person,
                          color: appPink,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Selamat datang 👋',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Halo, ${widget.user.name}!',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // tiga kartu statistik dashboard
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Total Tugas',
                      value: '${taskList.length}',
                      icon: Icons.assignment_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatCard(
                      title: 'Selesai',
                      value: '$completed',
                      icon: Icons.check_circle_outline,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatCard(
                      title: 'Total Inventory',
                      value: '${itemList.length}',
                      icon: Icons.inventory_2_outlined,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tugas Hari Ini',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: taskList.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada tugas',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: taskList.length,
                      itemBuilder: (context, i) {
                        final task = taskList[i];

                        return Card(
                          elevation: 0,
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: task.completed,
                              activeColor: appPink,
                              onChanged: (v) {
                                setState(() => task.completed = v ?? false);
                                DataStore.save();
                              },
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: task.completed
                                    ? Colors.grey
                                    : Colors.black,
                              ),
                            ),
                            subtitle: Text(task.time),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Susunan vertikal (ikon di atas, angka, lalu judul) supaya muat
    // dalam 3 kolom di layar HP. Tinggi dibuat sama agar rata.
    return Container(
      height: 130,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: appPink.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: appPink),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog tambah task. Controller dibuat & di-dispose oleh State dialog
/// sendiri, jadi aman saat keyboard dan animasi tutup dialog berjalan.
class TaskFormDialog extends StatefulWidget {
  const TaskFormDialog({super.key});

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final _title = TextEditingController();
  final _time = TextEditingController();
  String? _titleError;

  @override
  void dispose() {
    _title.dispose();
    _time.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    final time = _time.text.trim();

    if (title.isEmpty) {
      setState(() => _titleError = 'Nama tugas wajib diisi');
      return;
    }

    Navigator.of(context).pop(
      TaskData(title: title, time: time.isEmpty ? '-' : time),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Task'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Nama tugas',
                border: const OutlineInputBorder(),
                errorText: _titleError,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _time,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Waktu (opsional)',
                hintText: '08:00 - 10:00',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: appPink,
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

/// Dialog tambah barang (nama, kategori, harga, stok).
class ItemFormDialog extends StatefulWidget {
  const ItemFormDialog({super.key});

  @override
  State<ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<ItemFormDialog> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  String _category = 'Alat Tulis';

  String? _nameError;
  String? _priceError;
  String? _stockError;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  int? _parseNumber(String value) {
    final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean);
  }

  void _submit() {
    final name = _name.text.trim();
    final price = _parseNumber(_price.text);
    final stock = _parseNumber(_stock.text);

    if (name.isEmpty || price == null || stock == null) {
      setState(() {
        _nameError = name.isEmpty ? 'Nama barang wajib diisi' : null;
        _priceError = price == null ? 'Harga wajib diisi' : null;
        _stockError = stock == null ? 'Stok wajib diisi' : null;
      });
      return;
    }

    Navigator.of(context).pop(
      ItemModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        category: _category,
        price: price,
        stock: stock,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Barang'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Nama barang',
                border: const OutlineInputBorder(),
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Buku', child: Text('Buku')),
                DropdownMenuItem(value: 'Alat Tulis', child: Text('Alat Tulis')),
                DropdownMenuItem(value: 'Alat Dapu', child: Text('Alat Dapur')),
                DropdownMenuItem(value: 'Elektronik', child: Text('Elektronik')),
                 DropdownMenuItem(value: 'Furniture', child: Text('Furniture')),
              ],
              onChanged: (value) {
                _category = value ?? 'Alat Tulis';
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Harga',
                border: const OutlineInputBorder(),
                errorText: _priceError,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _stock,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Stok',
                border: const OutlineInputBorder(),
                errorText: _stockError,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: appPink,
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}


class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  Future<void> addTask() async {
    final messenger = ScaffoldMessenger.of(context);

    final task = await showDialog<TaskData>(
      context: context,
      builder: (_) => const TaskFormDialog(),
    );

    if (task == null || !mounted) return;

    setState(() => taskList.add(task));
    DataStore.save();

    messenger.showSnackBar(
      const SnackBar(content: Text('Task berhasil ditambahkan!')),
    );
  }

  Future<void> deleteTask(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: const Text('Yakin ingin menghapus tugas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() => taskList.removeAt(index));
      DataStore.save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Task'),
        backgroundColor: const Color.fromARGB(255, 233, 55, 188),
        foregroundColor: Colors.black,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: appPink,
        foregroundColor: Colors.white,
        onPressed: addTask,
        child: const Icon(Icons.add),
      ),
      body: taskList.isEmpty
          ? const Center(child: Text('Belum ada tugas'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
              itemCount: taskList.length,
              itemBuilder: (context, i) {
                final task = taskList[i];

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Checkbox(
                      value: task.completed,
                      activeColor: appPink,
                      onChanged: (value) {
                        setState(() {
                          task.completed = value ?? false;
                        });
                        DataStore.save();
                      },
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(task.time),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      onPressed: () => deleteTask(i),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  Future<void> addItem() async {
    final messenger = ScaffoldMessenger.of(context);

    final item = await showDialog<ItemModel>(
      context: context,
      builder: (_) => const ItemFormDialog(),
    );

    if (item == null || !mounted) return;

    setState(() => itemList.add(item));
    DataStore.save();

    messenger.showSnackBar(
      const SnackBar(content: Text('Barang berhasil ditambahkan!')),
    );
  }

  Future<void> deleteItem(int index) async {
    final item = itemList[index];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(
          'Yakin ingin menghapus barang "${item.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        itemList.remove(item);
      });
      DataStore.save();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barang berhasil dihapus.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Inventory'),
        backgroundColor: const Color.fromARGB(255, 233, 55, 188),
        foregroundColor: Colors.black,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: appPink,
        foregroundColor: Colors.white,
        onPressed: addItem,
        child: const Icon(Icons.add),
      ),
      body: itemList.isEmpty
          ? const Center(child: Text('Belum ada barang'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
              itemCount: itemList.length,
              itemBuilder: (context, i) {
                final item = itemList[i];

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: appPink.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: appPink,
                      ),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${item.category} • Rp ${item.price} • Stok ${item.stock}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      onPressed: () => deleteItem(i),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final User user;

  const ProfilePage({super.key, required this.user});

  void logout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(c);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const LoginScreen(),
                ),
                (_) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: const Color.fromARGB(255, 233, 55, 188),
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo_sekolah.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.person,
                    size: 60,
                    color: appPink,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '@${user.username}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _ProfileInfo(
                      icon: Icons.person_outline,
                      title: 'Nama',
                      value: user.name,
                    ),
                    const Divider(),
                    _ProfileInfo(
                      icon: Icons.account_circle_outlined,
                      title: 'Username',
                      value: user.username,
                    ),
                    const Divider(),
                    _ProfileInfo(
                      icon: Icons.badge_outlined,
                      title: 'Role',
                      value: user.role,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => logout(context),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Logout',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileInfo({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: appPink.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: appPink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}