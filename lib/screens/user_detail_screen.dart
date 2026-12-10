import 'package:flutter/material.dart';
import '../models/user.dart';

/// Halaman detail untuk menampilkan informasi lengkap seorang [User].
class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(user.name),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeaderCard(),
          const SizedBox(height: 12),
          _buildSectionCard(
            title: 'Informasi Kontak',
            icon: Icons.contact_mail,
            rows: [
              _InfoRow(label: 'Email', value: user.email),
              _InfoRow(label: 'Telepon', value: user.phone),
              _InfoRow(label: 'Website', value: user.website),
            ],
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            title: 'Alamat',
            icon: Icons.location_on,
            rows: [
              _InfoRow(label: 'Jalan', value: user.address.street),
              _InfoRow(label: 'Suite', value: user.address.suite),
              _InfoRow(label: 'Kota', value: user.address.city),
              _InfoRow(label: 'Kode Pos', value: user.address.zipcode),
            ],
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            title: 'Koordinat Geo',
            icon: Icons.public,
            rows: [
              _InfoRow(label: 'Latitude', value: user.address.geo.lat),
              _InfoRow(label: 'Longitude', value: user.address.geo.lng),
            ],
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            title: 'Perusahaan',
            icon: Icons.business,
            rows: [
              _InfoRow(label: 'Nama', value: user.company.name),
              _InfoRow(label: 'Slogan', value: user.company.catchPhrase),
              _InfoRow(label: 'Bidang', value: user.company.bs),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: Colors.deepPurple,
              child: Text(
                user.initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '@${user.username}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<_InfoRow> rows,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.deepPurple, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        row.label,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(row.value),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });
}
