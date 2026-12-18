import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/claymorphism_theme.dart';
import '../../../scanner/presentation/pages/scanner_page.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../../../friends/presentation/pages/friends_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _HomeContent(),
    const Center(child: Text('Riwayat', style: TextStyle(fontSize: 18))),
    const Center(child: Text('Teman', style: TextStyle(fontSize: 18))),
    const Center(child: Text('Pengaturan', style: TextStyle(fontSize: 18))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaymorphismTheme.baseColor,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScannerPage()),
              ),
              icon: const Icon(Icons.document_scanner_rounded, size: 24),
              label: Text(
                'Scan Struk',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              backgroundColor: ClaymorphismTheme.accentColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              extendedPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ).clayButton()
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: ClaymorphismTheme.baseColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: ClaymorphismTheme.darkShadow.withValues(alpha: 0.1),
              offset: const Offset(0, -4),
              blurRadius: 16,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_rounded, 'Beranda'),
            _buildNavItem(1, Icons.history_rounded, 'Riwayat'),
            const SizedBox(width: 72),
            _buildNavItem(2, Icons.people_rounded, 'Teman'),
            _buildNavItem(3, Icons.settings_rounded, 'Pengaturan'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          switch (index) {
            case 0:
              setState(() => _currentIndex = 0);
              break;
            case 1:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              );
              break;
            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FriendsPage()),
              );
              break;
            case 3:
              setState(() => _currentIndex = 3);
              break;
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? ClaymorphismTheme.accentColor.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 24,
                color: isSelected ? ClaymorphismTheme.accentColor : ClaymorphismTheme.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? ClaymorphismTheme.accentColor : ClaymorphismTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 120,
          floating: true,
          backgroundColor: ClaymorphismTheme.baseColor,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              'StrukScan',
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: ClaymorphismTheme.textPrimary,
              ),
            ),
            centerTitle: true,
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    ClaymorphismTheme.accentColor.withValues(alpha: 0.1),
                    ClaymorphismTheme.baseColor,
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengeluaran Bulan Ini',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: ClaymorphismTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                _buildTotalExpenseCard(),
                const SizedBox(height: 24),
                _buildCategoryChart(),
                const SizedBox(height: 24),
                _buildRecentTransactions(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalExpenseCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Pengeluaran',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: ClaymorphismTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Rp 0',
            style: GoogleFonts.inter(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: ClaymorphismTheme.textPrimary,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Distribusi Kategori',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: ClaymorphismTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 240,
          decoration: ClaymorphismTheme.clayCardDecoration(),
          child: const Center(
            child: Text(
              'Belum ada data pengeluaran',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTransactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transaksi Terbaru',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ClaymorphismTheme.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'Lihat Semua',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ClaymorphismTheme.accentColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(40),
          decoration: ClaymorphismTheme.clayCardDecoration(),
          child: Column(
            children: [
              Icon(Icons.receipt_long_rounded, size: 48, color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text(
                'Belum ada transaksi',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: ClaymorphismTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                'Tekan tombol "Scan Struk" untuk memulai',
                style: GoogleFonts.inter(fontSize: 13, color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.7)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}