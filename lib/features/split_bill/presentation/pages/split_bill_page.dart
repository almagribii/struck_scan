import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/claymorphism_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../summary/presentation/pages/summary_page.dart';

class SplitBillPage extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final double taxAmount;
  final double serviceChargeAmount;
  final double taxPercentage;
  final double serviceChargePercentage;
  final double totalAmount;
  final String storeName;
  final String receiptImagePath;
  final DateTime receiptDate;

  const SplitBillPage({
    super.key,
    required this.items,
    required this.taxAmount,
    required this.serviceChargeAmount,
    required this.taxPercentage,
    required this.serviceChargePercentage,
    required this.totalAmount,
    required this.storeName,
    required this.receiptImagePath,
    required this.receiptDate,
  });

  @override
  State<SplitBillPage> createState() => _SplitBillPageState();
}

class _SplitBillPageState extends State<SplitBillPage> {
  late List<Map<String, dynamic>> _participants;
  late List<Map<String, dynamic>> _itemAssignments;
  int _selectedParticipantIndex = -1;

  @override
  void initState() {
    super.initState();
    _participants = [];
    _itemAssignments = List.generate(
      widget.items.length,
      (index) => {'itemIndex': index, 'participantIds': <int>{}},
    );
  }

  void _addParticipant(String name, String? phoneNumber, String avatarColor) {
    setState(() {
      _participants.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'name': name,
        'phoneNumber': phoneNumber,
        'avatarColor': avatarColor,
        'totalOwed': 0.0,
      });
    });
    _recalculate();
  }

  void _removeParticipant(int index) {
    setState(() {
      _participants.removeAt(index);
      _itemAssignments.forEach((assignment) {
        assignment['participantIds'].remove(index);
      });
    });
    _recalculate();
  }

  void _toggleParticipantForItem(int itemIndex, int participantIndex) {
    setState(() {
      final ids = _itemAssignments[itemIndex]['participantIds'] as Set<int>;
      if (ids.contains(participantIndex)) {
        ids.remove(participantIndex);
      } else {
        ids.add(participantIndex);
      }
    });
    _recalculate();
  }

  void _recalculate() {
    final itemCount = widget.items.length;
    final participantsCount = _participants.length;

    for (int i = 0; i < participantsCount; i++) {
      _participants[i]['totalOwed'] = 0.0;
    }

    for (int i = 0; i < itemCount; i++) {
      final item = widget.items[i];
      final itemTotal = item['total'] as double;
      final ids = _itemAssignments[i]['participantIds'] as Set<int>;
      final count = ids.length;

      if (count == 0) continue;

      final sharePerPerson = itemTotal / count;
      for (final pid in ids) {
        _participants[pid]['totalOwed'] = (_participants[pid]['totalOwed'] as double) + sharePerPerson;
      }
    }

    final itemsSubtotal = widget.items.fold(
      0.0,
      (sum, item) => sum + (item['total'] as double),
    );

    for (int i = 0; i < participantsCount; i++) {
      final owed = _participants[i]['totalOwed'] as double;
      final proportion = itemsSubtotal > 0 ? owed / itemsSubtotal : 0;
      final taxShare = widget.taxAmount * proportion;
      final serviceShare = widget.serviceChargeAmount * proportion;
      _participants[i]['totalOwed'] = owed + taxShare + serviceShare;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaymorphismTheme.baseColor,
      appBar: AppBar(
        title: const Text('Pembagian Tagihan'),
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
                _buildParticipantsSection(),
                const SizedBox(height: 24),
                _buildItemsSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
          _buildSummaryBar(),
        ],
      ),
    );
  }

  Widget _buildParticipantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Peserta',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ClaymorphismTheme.textPrimary,
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: ClaymorphismTheme.clayButtonDecoration(),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: _showAddParticipantDialog,
                  child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_participants.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: ClaymorphismTheme.clayCardDecoration(),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.people_outline_rounded, size: 48, color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.5)),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada peserta',
                    style: GoogleFonts.inter(fontSize: 14, color: ClaymorphismTheme.textSecondary),
                  ),
                ],
              ),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_participants.length, (index) {
              final p = _participants[index];
              return _buildParticipantChip(p, index);
            }),
          ),
      ],
    );
  }

  Widget _buildParticipantChip(Map<String, dynamic> p, int index) {
    final colorHex = p['avatarColor'] as String? ?? '#4ECDC4';
    final color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));

    return GestureDetector(
      onTap: () => setState(() => _selectedParticipantIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _selectedParticipantIndex == index ? color.withValues(alpha: 0.15) : ClaymorphismTheme.baseColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _selectedParticipantIndex == index ? color : ClaymorphismTheme.darkShadow.withValues(alpha: 0.2),
            width: _selectedParticipantIndex == index ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  (p['name'] as String).isNotEmpty ? (p['name'] as String)[0].toUpperCase() : '?',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              p['name'] as String,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _selectedParticipantIndex == index ? color : ClaymorphismTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => _removeParticipant(index),
              child: Icon(Icons.close_rounded, size: 16, color: ClaymorphismTheme.errorColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Item Pesanan',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ClaymorphismTheme.textPrimary,
              ),
            ),
            Text(
              '${_participants.length} peserta',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: ClaymorphismTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_participants.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: ClaymorphismTheme.clayCardDecoration(),
            child: Center(
              child: Text(
                'Tambah peserta terlebih dahulu',
                style: GoogleFonts.inter(fontSize: 14, color: ClaymorphismTheme.textSecondary),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = widget.items[index];
              return _buildItemAssignmentCard(item, index).animate().fadeIn(duration: 300.ms, delay: (50 * index).ms);
            },
          ),
      ],
    );
  }

  Widget _buildItemAssignmentCard(Map<String, dynamic> item, int index) {
    final itemName = item['name'] as String;
    final itemTotal = item['total'] as double;
    final assignedCount = (_itemAssignments[index]['participantIds'] as Set<int>).length;
    final sharePerPerson = assignedCount > 0 ? itemTotal / assignedCount : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemName,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: ClaymorphismTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      CurrencyFormatter.format(itemTotal),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ClaymorphismTheme.textSecondary,
                      ),
                    ),
                    if (assignedCount > 0) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: ClaymorphismTheme.accentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '÷ $assignedCount • ${CurrencyFormatter.format(sharePerPerson)}/org',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: ClaymorphismTheme.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(_participants.length, (index) {
              final p = _participants[index];
              final isAssigned = (_itemAssignments[index]['participantIds'] as Set<int>).contains(index);
              final colorHex = p['avatarColor'] as String? ?? '#4ECDC4';
              final color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));

              return GestureDetector(
                onTap: () => _toggleParticipantForItem(index, index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isAssigned ? color : ClaymorphismTheme.baseColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isAssigned ? color.withValues(alpha: 0.5) : ClaymorphismTheme.darkShadow.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isAssigned)
                        Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      if (isAssigned) const SizedBox(width: 4),
                      Text(
                        p['name'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isAssigned ? Colors.white : ClaymorphismTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar() {
    final subtotal = widget.items.fold(
      0.0,
      (sum, item) => sum + (item['total'] as double),
    );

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
          _buildSummaryRow('Subtotal', subtotal, ClaymorphismTheme.textSecondary),
          const SizedBox(height: 8),
          _buildSummaryRow('Pajak PPN', widget.taxAmount, ClaymorphismTheme.textSecondary),
          const SizedBox(height: 8),
          _buildSummaryRow('Biaya Layanan', widget.serviceChargeAmount, ClaymorphismTheme.textSecondary),
          const Divider(height: 24),
          _buildSummaryRow('Total', widget.totalAmount, ClaymorphismTheme.textPrimary, isTotal: true),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _participants.isEmpty ? null : _continueToSummary,
              style: ElevatedButton.styleFrom(
                backgroundColor: ClaymorphismTheme.accentColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                'Lanjut Ringkasan',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double value, Color color, {bool isTotal = false}) {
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

  void _showAddParticipantDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    String selectedColor = AppConstants.avatarColors[0];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tambah Peserta', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nama',
                labelStyle: GoogleFonts.inter(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Nomor WhatsApp (opsional)',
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
                final isSelected = selectedColor == colorHex;
                return GestureDetector(
                  onTap: () => setState(() => selectedColor = colorHex),
                  child: Container(
                    width: 32,
                    height: 32,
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
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                _addParticipant(
                  nameController.text.trim(),
                  phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
                  selectedColor,
                );
                Navigator.pop(context);
              }
            },
            child: Text('Tambah', style: GoogleFonts.inter(color: ClaymorphismTheme.accentColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _continueToSummary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SummaryPage(
          storeName: widget.storeName,
          receiptImagePath: widget.receiptImagePath,
          receiptDate: widget.receiptDate,
          items: widget.items,
          participants: _participants,
          taxAmount: widget.taxAmount,
          serviceChargeAmount: widget.serviceChargeAmount,
          taxPercentage: widget.taxPercentage,
          serviceChargePercentage: widget.serviceChargePercentage,
          totalAmount: widget.totalAmount,
        ),
      ),
    );
  }
}