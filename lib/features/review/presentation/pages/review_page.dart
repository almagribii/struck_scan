import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/claymorphism_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../split_bill/presentation/pages/split_bill_page.dart';

class ReviewItemsPage extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final double taxAmount;
  final double serviceChargeAmount;
  final double taxPercentage;
  final double serviceChargePercentage;
  final double totalAmount;
  final String storeName;
  final String receiptImagePath;
  final DateTime receiptDate;

  const ReviewItemsPage({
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
  State<ReviewItemsPage> createState() => _ReviewItemsPageState();
}

class _ReviewItemsPageState extends State<ReviewItemsPage> {
  late List<Map<String, dynamic>> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.items);
  }

  void _addItem() {
    setState(() {
      _items.add({
        'name': 'Item Baru',
        'price': 0.0,
        'quantity': 1,
        'total': 0.0,
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _updateItem(int index, {String? name, double? price, int? quantity}) {
    setState(() {
      final item = _items[index];
      if (name != null) item['name'] = name;
      if (price != null) item['price'] = price;
      if (quantity != null) item['quantity'] = quantity;
      item['total'] = (item['price'] as double) * (item['quantity'] as int);
    });
  }

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + ((item['price'] as double) * (item['quantity'] as int)));

  double get taxAmount => subtotal * (widget.taxPercentage / 100);
  double get serviceChargeAmount => subtotal * (widget.serviceChargePercentage / 100);
  double get totalAmount => subtotal + taxAmount + serviceChargeAmount;

  void _continueToSplitBill() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SplitBillPage(
          items: _items.map((item) => {
            'name': item['name'] as String,
            'price': item['price'] as double,
            'quantity': item['quantity'] as int,
            'total': item['total'] as double,
          }).toList(),
          taxAmount: taxAmount,
          serviceChargeAmount: serviceChargeAmount,
          taxPercentage: widget.taxPercentage,
          serviceChargePercentage: widget.serviceChargePercentage,
          totalAmount: totalAmount,
          storeName: widget.storeName,
          receiptImagePath: widget.receiptImagePath,
          receiptDate: widget.receiptDate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaymorphismTheme.baseColor,
      appBar: AppBar(
        title: const Text('Koreksi Item'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _addItem,
            tooltip: 'Tambah Item Manual',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                return _buildItemCard(index).animate().fadeIn(duration: 300.ms, delay: (50 * index).ms);
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Subtotal', style: GoogleFonts.inter(fontSize: 14, color: ClaymorphismTheme.textSecondary)),
                    Text(CurrencyFormatter.format(subtotal), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: ClaymorphismTheme.textPrimary)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Pajak PPN (${widget.taxPercentage}%)', style: GoogleFonts.inter(fontSize: 14, color: ClaymorphismTheme.textSecondary)),
                    Text(CurrencyFormatter.format(taxAmount), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: ClaymorphismTheme.textPrimary)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Biaya Layanan (${widget.serviceChargePercentage}%)', style: GoogleFonts.inter(fontSize: 14, color: ClaymorphismTheme.textSecondary)),
                    Text(CurrencyFormatter.format(serviceChargeAmount), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: ClaymorphismTheme.textPrimary)),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: ClaymorphismTheme.textPrimary)),
                    Text(CurrencyFormatter.format(totalAmount), style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: ClaymorphismTheme.accentColor)),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: ClaymorphismTheme.clayButtonDecoration(),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: _continueToSplitBill,
                      child: Center(
                        child: Text(
                          'Lanjut Split Bill',
                          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(int index) {
    final item = _items[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: ClaymorphismTheme.clayCardDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: item['name'] as String,
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: ClaymorphismTheme.textPrimary),
                  decoration: const InputDecoration(border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, contentPadding: EdgeInsets.zero),
                  onChanged: (value) => _updateItem(index, name: value),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rp ${(item['price'] as double).toStringAsFixed(0)} × ${item['quantity']}',
                  style: GoogleFonts.inter(fontSize: 12, color: ClaymorphismTheme.textSecondary),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                child: TextFormField(
                  initialValue: (item['price'] as double).toStringAsFixed(0),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: ClaymorphismTheme.textPrimary),
                  decoration: const InputDecoration(border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, contentPadding: EdgeInsets.zero),
                  onChanged: (value) {
                    final parsed = double.tryParse(value) ?? 0;
                    _updateItem(index, price: parsed);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 44,
                child: TextFormField(
                  initialValue: item['quantity'].toString(),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: ClaymorphismTheme.textPrimary),
                  decoration: const InputDecoration(border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, contentPadding: EdgeInsets.zero),
                  onChanged: (value) {
                    final parsed = int.tryParse(value) ?? 1;
                    _updateItem(index, quantity: parsed);
                  },
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, size: 20, color: ClaymorphismTheme.errorColor),
                onPressed: () => _removeItem(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}