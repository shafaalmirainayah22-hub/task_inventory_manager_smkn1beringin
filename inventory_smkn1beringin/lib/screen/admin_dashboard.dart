import 'package:flutter/material.dart';

import '../models/item_model.dart';
import 'login_screen.dart';
import 'add_item_screen.dart';
import 'user_dashboard.dart' as dashboard;

const Color adminPink = Color(0xffe937bc);

class AdminDashboard extends StatefulWidget {
  final User user;

  const AdminDashboard({super.key, required this.user});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    dashboard.DataStore.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(),
      _buildTasks(),
      _buildInventory(),
      _buildUsers(),
      _buildProfile(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: adminPink,
        foregroundColor: Colors.white,
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: adminPink,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _openTab,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt),
            label: 'Task',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'Barang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Pengguna',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Future<void> _openTab(int index) async {
    setState(() => selectedIndex = index);

    if (index == 3) {
      try {
        await UserStore.loadUsers();
        if (mounted) setState(() {});
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('tidak dapat terhubung ke server')),
        );
      }
    }
  }

  Widget _buildLogo({double height = 90}) {
    return Image.asset(
      'assets/images/logo_sekolah.png',
      height: height,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.school,
          size: height,
          color: adminPink,
        );
      },
    );
  }

  Widget _buildHome() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: _buildLogo(height: 100)),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'SMKN 1 Beringin',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Center(
          child: Text(
            'Selamat datang, Admin!',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _statCard(
                'Total Task',
                dashboard.taskList.length.toString(),
                Icons.task_alt,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                'Total Barang',
                dashboard.itemList.length.toString(),
                Icons.inventory_2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Menu Admin',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        _menuCard(
          Icons.task_alt,
          'Kelola Task',
          'Tambah, tandai selesai, dan hapus task',
          () => setState(() => selectedIndex = 1),
        ),
        _menuCard(
          Icons.inventory_2,
          'Kelola Barang',
          'Lihat, tambah, dan hapus barang',
          () => setState(() => selectedIndex = 2),
        ),
        _menuCard(
          Icons.people,
          'Kelola Pengguna',
          'Setujui akun user dan admin (khusus AdminSuper)',
          () => _openTab(3),
        ),
        _menuCard(
          Icons.person,
          'Biodata Admin',
          'Lihat informasi akun admin',
          () => setState(() => selectedIndex = 4),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: adminPink),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: adminPink.withAlpha(30),
          child: Icon(icon, color: adminPink),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  // ==================== TASK ====================

  Widget _buildTasks() {
    return Scaffold(
      body: dashboard.taskList.isEmpty
          ? const Center(
              child: Text('Belum ada task. Tekan + untuk menambah.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              itemCount: dashboard.taskList.length,
              itemBuilder: (context, index) {
                final task = dashboard.taskList[index];

                return Card(
                  child: ListTile(
                    leading: Icon(
                      task.completed
                          ? Icons.check_circle
                          : Icons.pending_actions,
                      color: adminPink,
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(task.time),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          activeColor: adminPink,
                          value: task.completed,
                          onChanged: (value) {
                            setState(() {
                              task.completed = value ?? false;
                            });
                            dashboard.DataStore.save();
                          },
                        ),
                        IconButton(
                          tooltip: 'Hapus task',
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Konfirmasi Hapus Task'),
                                content: Text(
                                  'Yakin ingin menghapus task "${task.title}"?',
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
                                    child: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true && mounted) {
                              setState(() {
                                dashboard.taskList.remove(task);
                              });
                              dashboard.DataStore.save();

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Task berhasil dihapus.'),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: adminPink,
        foregroundColor: Colors.white,
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddTaskDialog() async {
    final messenger = ScaffoldMessenger.of(context);

    final task = await showDialog<dashboard.TaskData>(
      context: context,
      builder: (_) => const dashboard.TaskFormDialog(),
    );

    if (task == null || !mounted) return;

    setState(() => dashboard.taskList.add(task));
    dashboard.DataStore.save();

    messenger.showSnackBar(
      const SnackBar(content: Text('Task berhasil ditambahkan!')),
    );
  }

  // ==================== BARANG ====================

  Widget _buildInventory() {
    return Scaffold(
      body: dashboard.itemList.isEmpty
          ? const Center(child: Text('Belum ada barang.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              itemCount: dashboard.itemList.length,
              itemBuilder: (context, index) {
                final item = dashboard.itemList[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.inventory_2,
                      color: adminPink,
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      '${item.category}\n'
                      'Harga: Rp${item.price} | Stok: ${item.stock}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Hapus Barang'),
                            content: Text(
                              'Yakin ingin menghapus ${item.name}?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Batal'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true && mounted) {
                          setState(() {
                            dashboard.itemList.removeAt(index);
                          });
                          dashboard.DataStore.save();
                        }
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: adminPink,
        foregroundColor: Colors.white,
        onPressed: () async {
          // AddItemScreen mengembalikan ItemModel lewat Navigator.pop,
          // jadi hasilnya HARUS ditangkap dan dimasukkan ke itemList.
          final newItem = await Navigator.push<ItemModel>(
            context,
            MaterialPageRoute(
              builder: (_) => const AddItemScreen(),
            ),
          );

          if (newItem != null && mounted) {
            setState(() {
              dashboard.itemList.add(newItem);
            });
            dashboard.DataStore.save();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Barang berhasil ditambahkan!'),
              ),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // ==================== PENGGUNA ====================

  Widget _buildUsers() {
    // Hanya admin utama (AdminSuper) yang boleh melihat dan menyetujui
    // akun baru, baik user maupun admin biasa.
    final isSuperAdmin =
        widget.user.username == UserStore.superAdminUsername;

    if (!isSuperAdmin) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Hanya admin utama (AdminSuper) yang dapat melihat dan '
            'menyetujui akun pengguna.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final users = UserStore.users
        .where((user) => user.username != UserStore.superAdminUsername)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Daftar Pengguna',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (users.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Belum ada akun pengguna.'),
          ),
        ...users.map(
          (user) => Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(user.name),
              subtitle: Text(
                'Username: ${user.username}\n'
                'Peran: ${user.role == "admin" ? "Admin" : "User"}\n'
                'Status: ${user.approved ? "Disetujui" : "Menunggu persetujuan"}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (user.approved)
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    )
                  else
                    IconButton(
                      icon: const Icon(
                        Icons.check_circle_outline,
                        color: adminPink,
                      ),
                      tooltip: 'Setujui akun',
                      onPressed: () async {
  try {
    await UserStore.setApproval(
      user.username,
      true,
    );
  } catch (_) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'gagal menyetujui akun. cek server.',
        ),
      ),
    );
    return;
  }

  if (mounted) setState(() {});
},
                    ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    tooltip: 'Hapus akun',
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Hapus Akun'),
                          content: Text(
                            'Yakin ingin menghapus akun "${user.name}" '
                            '(${user.username})?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: const Text(
                                'Hapus',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm != true) return;

                      await UserStore.deleteUser(user.username);

                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== PROFIL ADMIN ====================

  Widget _buildProfile() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(child: _buildLogo(height: 90)),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'BIODATA ADMIN',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _profileRow('Nama', widget.user.name, Icons.person),
        _profileRow(
          'Username',
          widget.user.username,
          Icons.account_circle,
        ),
        _profileRow(
          'Role',
          'Administrator',
          Icons.verified_user,
        ),
        _profileRow(
          'Password',
          '••••••••',
          Icons.lock,
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(14),
          ),
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
      ],
    );
  }

  Widget _profileRow(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: adminPink),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  // ==================== LOGOUT ====================

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari akun admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await UserStore.clearSession();
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }
}