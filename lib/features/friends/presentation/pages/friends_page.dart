import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/claymorphism_theme.dart';
import '../../../../core/constants/app_constants.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  final List<Map<String, dynamic>> _friends = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String _selectedColor = AppConstants.avatarColors[0];
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  void _loadFriends() {
    setState(() {
      _friends.addAll([
        {
          'id': 1,
          'name': 'Abinaya Azhar',
          'phoneNumber': '+6281234567890',
          'avatarColor': '#FF6B6B',
        },
        {
          'id': 2,
          'name': 'Edwin Fadhilah',
          'phoneNumber': '+6281234567891',
          'avatarColor': '#4ECDC4',
        },
        {
          'id': 3,
          'name': 'Brucad Al Magribi',
          'phoneNumber': '+6281234567892',
          'avatarColor': '#45B7D1',
        },
      ]);
    });
  }

  void _showAddFriendDialog() {
    _nameController.clear();
    _phoneController.clear();
    _selectedColor = AppConstants.avatarColors[0];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tambah Teman', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                labelStyle: GoogleFonts.inter(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Nomor WhatsApp',
                labelStyle: GoogleFonts.inter(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Warna Avatar', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: AppConstants.avatarColors.map((colorHex) {
                final color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
                final isSelected = _selectedColor == colorHex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = colorHex),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: GoogleFonts.inter(color: ClaymorphismTheme.textSecondary)),
          ),
          TextButton(
            onPressed: _isAdding ? null : () {
              if (_nameController.text.trim().isNotEmpty) {
                setState(() => _isAdding = true);
                _friends.add({
                  'name': _nameController.text.trim(),
                  'phoneNumber': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
                  'avatarColor': _selectedColor,
                });
                Navigator.pop(context);
                setState(() => _isAdding = false);
              }
            },
            child: _isAdding
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text('Simpan', style: GoogleFonts.inter(color: ClaymorphismTheme.accentColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _deleteFriend(int index) {
    setState(() {
      _friends.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaymorphismTheme.baseColor,
      appBar: AppBar(
        title: const Text('Daftar Teman'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _showAddFriendDialog,
            tooltip: 'Tambah Teman',
          ),
        ],
      ),
      body: _friends.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline_rounded, size: 64, color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.4)),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada teman',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: ClaymorphismTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambah teman untuk split bill',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _friends.length,
              itemBuilder: (context, index) {
                return _buildFriendTile(_friends[index], index)
                    .animate()
                    .fadeIn(duration: 300.ms, delay: (50 * index).ms)
                    .slideX(begin: 0.2, end: 0);
              },
            ),
    );
  }

  Widget _buildFriendTile(Map<String, dynamic> friend, int index) {
    final color = Color(int.parse(friend['avatarColor'].replaceAll('#', '0xFF')));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                friend['name'].isNotEmpty ? friend['name'][0].toUpperCase() : '?',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend['name'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: ClaymorphismTheme.textPrimary,
                  ),
                ),
                if (friend['phoneNumber'] != null && friend['phoneNumber'].isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.phone_rounded,
                        size: 16,
                        color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        friend['phoneNumber'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: ClaymorphismTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, size: 20, color: ClaymorphismTheme.errorColor),
            onPressed: () => _deleteFriend(index),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Hapus',
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}