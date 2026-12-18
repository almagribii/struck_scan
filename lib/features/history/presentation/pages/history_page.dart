import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/claymorphism_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  void _loadTransactions() {
    setState(() {
      _transactions = [
        {
          'id': 1,
          'title': 'Warung Makan Sederhana',
          'date': DateTime.now().subtract(const Duration(days: 1)),
          'totalAmount': 75000.0,
          'taxAmount': 8250.0,
          'category': 'Makanan & Minuman',
          'paidCount': 2,
          'totalCount': 3,
        },
        {
          'id': 2,
          'title': 'Supermarket IndoMart',
          'date': DateTime.now().subtract(const Duration(days: 3)),
          'totalAmount': 150000.0,
          'taxAmount': 16500.0,
          'category': 'Belanja',
          'paidCount': 1,
          'totalCount': 2,
        },
        {
          'id': 3,
          'title': 'Gojek Transport',
          'date': DateTime.now().subtract(const Duration(days: 7)),
          'totalAmount': 45000.0,
          'taxAmount': 0.0,
          'category': 'Transportasi',
          'paidCount': 1,
          'totalCount': 1,
        },
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaymorphismTheme.baseColor,
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _transactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded, size: 64, color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.4)),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada riwayat',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: ClaymorphismTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Mulai memindai struk pertama Anda',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                setState(() {});
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _transactions.length,
                itemBuilder: (context, index) {
                  return _buildTransactionTile(_transactions[index]);
                },
              ),
            ),
    );
  }

  Widget _buildTransactionTile(Map<String, dynamic> transaction) {
    final category = transaction['category'] as String;
    final categoryColor = AppConstants.categoryColors[category] ?? ClaymorphismTheme.textSecondary.toARGB32();
    final paidCount = transaction['paidCount'] as int;
    final totalCount = transaction['totalCount'] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Color(categoryColor).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _getCategoryIcon(category),
              color: Color(categoryColor),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['title'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ClaymorphismTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Color(categoryColor).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        category,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(categoryColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormatter.relativeTime(transaction['date'] as DateTime),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: paidCount / totalCount,
                  backgroundColor: ClaymorphismTheme.darkShadow.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(ClaymorphismTheme.successColor),
                  minHeight: 4,
                ),
                const SizedBox(height: 4),
                Text(
                  '$paidCount/$totalCount lunas',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(transaction['totalAmount'] as double),
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ClaymorphismTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('dd/MM/yyyy', 'id_ID').format(transaction['date'] as DateTime),
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Makanan & Minuman':
        return Icons.restaurant_rounded;
      case 'Belanja':
        return Icons.shopping_bag_rounded;
      case 'Transportasi':
        return Icons.directions_car_rounded;
      case 'Hiburan':
        return Icons.movie_rounded;
      case 'Kesehatan':
        return Icons.local_hospital_rounded;
      case 'Pendidikan':
        return Icons.school_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}