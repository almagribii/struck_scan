import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/claymorphism_theme.dart';
import '../../../../core/utils/formatters.dart';

class SummaryPage extends StatefulWidget {
  final String storeName;
  final String receiptImagePath;
  final DateTime receiptDate;
  final List<Map<String, dynamic>> items;
  final List<Map<String, dynamic>> participants;
  final double taxAmount;
  final double serviceChargeAmount;
  final double taxPercentage;
  final double serviceChargePercentage;
  final double totalAmount;

  const SummaryPage({
    super.key,
    required this.storeName,
    required this.receiptImagePath,
    required this.receiptDate,
    required this.items,
    required this.participants,
    required this.taxAmount,
    required this.serviceChargeAmount,
    required this.taxPercentage,
    required this.serviceChargePercentage,
    required this.totalAmount,
  });

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  bool isSaving = false;

  String get _shareText {
    final buffer = StringBuffer();
    buffer.writeln('🧾 StrukScan - Rincian Tagihan');
    buffer.writeln('===========================');
    buffer.writeln('Toko: ${widget.storeName}');
    buffer.writeln('Tanggal: ${DateFormatter.fullDate(widget.receiptDate)}');
    buffer.writeln('');
    buffer.writeln('📋 Daftar Item:');
    for (final item in widget.items) {
      buffer.writeln('  • ${item['name']} - ${CurrencyFormatter.format((item['total'] as double))}');
    }
    buffer.writeln('');
    buffer.writeln('Subtotal: ${CurrencyFormatter.format(widget.items.fold(0.0, (sum, item) => sum + (item['total'] as double)))}');
    buffer.writeln('Pajak PPN (${widget.taxPercentage}%): ${CurrencyFormatter.format(widget.taxAmount)}');
    buffer.writeln('Biaya Layanan (${widget.serviceChargePercentage}%): ${CurrencyFormatter.format(widget.serviceChargeAmount)}');
    buffer.writeln('');
    buffer.writeln('👥 Pembagian Tagihan:');
    for (final p in widget.participants) {
      final paid = (p['isPaid'] as bool?) ?? false;
      final status = paid ? '✅ Lunas' : '⏳ Belum Bayar';
      buffer.writeln('  • ${p['name']}: ${CurrencyFormatter.format((p['totalOwed'] as double))} - $status');
    }
    buffer.writeln('');
    buffer.writeln('Total: ${CurrencyFormatter.format(widget.totalAmount)}');
    buffer.writeln('');
    buffer.writeln('Bagikan via StrukScan');
    return buffer.toString();
  }

  void _saveTransaction() async {
    setState(() => isSaving = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Transaksi berhasil disimpan'),
          backgroundColor: ClaymorphismTheme.successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  void _shareToWhatsApp() async {
    try {
      await Share.share(_shareText, subject: 'Rincian Tagihan - ${widget.storeName}');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membagikan: $e'),
          backgroundColor: ClaymorphismTheme.errorColor,
        ),
      );
    }
  }

  Widget _buildParticipantRow(Map<String, dynamic> p, int index) {
    final colorHex = p['avatarColor'] as String? ?? '#4ECDC4';
    final color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
    final isPaid = p['isPaid'] as bool? ?? false;
    final totalOwed = p['totalOwed'] as double? ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                (p['name'] as String).isNotEmpty ? (p['name'] as String)[0].toUpperCase() : '?',
                style: GoogleFonts.inter(
                  fontSize: 14,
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
                Row(
                  children: [
                    Text(
                      p['name'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ClaymorphismTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isPaid ? ClaymorphismTheme.successColor : ClaymorphismTheme.warningColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isPaid ? 'LUNAS' : 'BELUM',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.format(totalOwed),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ClaymorphismTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Checkbox(
            value: isPaid,
            onChanged: (value) {
              setState(() {
                p['isPaid'] = value ?? false;
              });
            },
            activeColor: ClaymorphismTheme.accentColor,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaymorphismTheme.baseColor,
      appBar: AppBar(
        title: const Text('Ringkasan Tagihan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildStoreInfo(),
                const SizedBox(height: 24),
                _buildItemsList(),
                const SizedBox(height: 24),
                _buildPricingBreakdown(),
                const SizedBox(height: 24),
                _buildParticipantsSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
          _buildActionBar(),
        ],
      ),
    );
  }

  Widget _buildStoreInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: ClaymorphismTheme.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.store_rounded, color: ClaymorphismTheme.accentColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.storeName,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ClaymorphismTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormatter.fullDate(widget.receiptDate),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: ClaymorphismTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Item Pesanan',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: ClaymorphismTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: ClaymorphismTheme.clayCardDecoration(),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = widget.items[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: ClaymorphismTheme.accentColor.withValues(alpha: 0.15),
                  child: Text(
                    '${index + 1}',
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: ClaymorphismTheme.accentColor),
                  ),
                ),
                title: Text(
                  item['name'] as String,
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: ClaymorphismTheme.textPrimary),
                ),
                trailing: Text(
                  CurrencyFormatter.format(item['total'] as double),
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: ClaymorphismTheme.textSecondary),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPricingBreakdown() {
    final subtotal = widget.items.fold(
      0.0,
      (sum, item) => sum + (item['total'] as double),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Column(
        children: [
          _buildRow('Subtotal', subtotal, ClaymorphismTheme.textSecondary),
          const SizedBox(height: 8),
          _buildRow('Pajak PPN (${widget.taxPercentage}%)', widget.taxAmount, ClaymorphismTheme.textSecondary),
          const SizedBox(height: 8),
          _buildRow('Biaya Layanan (${widget.serviceChargePercentage}%)', widget.serviceChargeAmount, ClaymorphismTheme.textSecondary),
          const Divider(height: 24),
          _buildRow('Total Tagihan', widget.totalAmount, ClaymorphismTheme.accentColor, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildRow(String label, double value, Color color, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isTotal ? 16 : 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        Text(
          CurrencyFormatter.format(value),
          style: GoogleFonts.inter(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.w700,
            color: isTotal ? ClaymorphismTheme.accentColor : color,
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pembagian per Orang',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: ClaymorphismTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(widget.participants.length, (index) {
          return _buildParticipantRow(widget.participants[index], index).animate().fadeIn(duration: 300.ms, delay: (100 * index).ms);
        }),
      ],
    );
  }

  Widget _buildActionBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: ClaymorphismTheme.baseColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: ClaymorphismTheme.darkShadow.withValues(alpha: 0.1),
            offset: const Offset(0, -4),
            blurRadius: 16,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: isSaving ? null : _saveTransaction,
              style: ElevatedButton.styleFrom(
                backgroundColor: ClaymorphismTheme.successColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: isSaving
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                  : Text(
                      'Simpan Transaksi',
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton(
              onPressed: _shareToWhatsApp,
              style: OutlinedButton.styleFrom(
                foregroundColor: ClaymorphismTheme.accentColor,
                side: BorderSide(color: ClaymorphismTheme.accentColor, width: 2),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                'Bagikan ke WhatsApp',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}