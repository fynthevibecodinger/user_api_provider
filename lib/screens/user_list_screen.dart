import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../widgets/user_card.dart';
import 'post_list_screen.dart';
import 'user_detail_screen.dart';

/// Halaman untuk menampilkan daftar user dari API.
///
/// Halaman ini menggunakan [context.select] untuk mengakses state
/// dari [UserProvider] secara selektif agar hanya bagian yang berubah yang rebuild.
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Muat data setelah frame pertama
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengguna'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.article),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PostListScreen(),
                ),
              );
            },
            tooltip: 'Daftar Post',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<UserProvider>().refresh();
            },
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: _searchController,
                  onChanged: (text) {
                    context.read<UserProvider>().setSearchQuery(text);
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau email...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context.read<UserProvider>().setSearchQuery('');
                            },
                            tooltip: 'Hapus pencarian',
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                );
              },
            ),
          ),
          const _CacheControlBar(),
          Expanded(
            child: _UserListBody(
              onUserTap: _openUserDetail,
            ),
          ),
        ],
      ),
    );
  }

  void _openUserDetail(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailScreen(user: user),
      ),
    );
  }
}

class _CacheControlBar extends StatelessWidget {
  const _CacheControlBar();

  @override
  Widget build(BuildContext context) {
    final isDataLoaded = context.select((UserProvider p) => p.isDataLoaded);
    final isLoading = context.select((UserProvider p) => p.isLoading);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                isDataLoaded ? Icons.cached : Icons.cloud_download_outlined,
                size: 16,
                color: isDataLoaded ? Colors.green : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                isDataLoaded ? 'Cache aktif' : 'Belum dimuat',
                style: TextStyle(
                  fontSize: 12,
                  color: isDataLoaded ? Colors.green.shade700 : Colors.grey,
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: isLoading
                ? null
                : () {
                    context.read<UserProvider>().fetchUsers(forceRefresh: true);
                  },
            icon: const Icon(Icons.sync, size: 18),
            label: const Text('Force Refresh'),
          ),
        ],
      ),
    );
  }
}

class _UserListBody extends StatelessWidget {
  final ValueChanged<User> onUserTap;

  const _UserListBody({
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select((UserProvider p) => p.isLoading);
    final errorMessage = context.select((UserProvider p) => p.errorMessage);
    final users = context.select((UserProvider p) => p.users);

    // Loading state
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memuat data...'),
          ],
        ),
      );
    }

    // Error state
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<UserProvider>().fetchUsers();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // Empty state
    if (users.isEmpty) {
      return const Center(
        child: Text('Tidak ada data pengguna'),
      );
    }

    // Success state
    return _UserFilteredListView(
      onUserTap: onUserTap,
    );
  }
}

class _UserFilteredListView extends StatelessWidget {
  final ValueChanged<User> onUserTap;

  const _UserFilteredListView({
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    final filteredUsers = context.select((UserProvider p) => p.filteredUsers);
    final searchQuery = context.select((UserProvider p) => p.searchQuery);

    if (filteredUsers.isEmpty) {
      return Center(
        child: Text(
          searchQuery.trim().isNotEmpty
              ? 'Tidak ada pengguna yang cocok dengan "$searchQuery"'
              : 'Tidak ada data pengguna',
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<UserProvider>().refresh();
      },
      child: ListView.builder(
        itemCount: filteredUsers.length,
        itemBuilder: (context, index) {
          final user = filteredUsers[index];
          return UserCard(
            user: user,
            onTap: () => onUserTap(user),
          );
        },
      ),
    );
  }
}
