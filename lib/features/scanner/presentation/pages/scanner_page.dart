import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../../../core/theme/claymorphism_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../review/presentation/pages/review_page.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  File? _imageFile;
  bool _isProcessing = false;

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaymorphismTheme.baseColor,
      appBar: AppBar(
        title: const Text('Scan Struk'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_imageFile != null) ...[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.file(
                    _imageFile!,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildActionRow(),
            ] else ...[
              Icon(Icons.receipt_long_rounded, size: 80, color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.4)),
              const SizedBox(height: 24),
              Text(
                'Belum ada foto struk',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: ClaymorphismTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ambil foto struk belanja Anda',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: ClaymorphismTheme.textSecondary.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 40),
              _buildActionRow(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildScanButton(
              icon: Icons.camera_alt_rounded,
              label: 'Kamera',
              onTap: _isProcessing ? null : _pickFromCamera,
            ),
            if (_imageFile != null)
              _buildScanButton(
                icon: Icons.rotate_right_rounded,
                label: 'Ulangi',
                onTap: _isProcessing ? null : _retakePhoto,
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (_imageFile != null) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 32),
            height: 56,
            decoration: ClaymorphismTheme.clayButtonDecoration(),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: _isProcessing ? null : _processOCR,
                child: Center(
                  child: _isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Proses OCR',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildScanButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return Container(
      width: 72,
      height: 72,
      decoration: ClaymorphismTheme.clayButtonDecoration(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(36),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFromCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: AppConstants.imageQuality,
        maxWidth: AppConstants.maxImageDimension.toDouble(),
      );
      if (image != null) {
        setState(() => _imageFile = File(image.path));
      }
    } else {
      _showPermissionDeniedDialog('Kamera');
    }
  }

  Future<void> _retakePhoto() async {
    setState(() => _imageFile = null);
  }

  Future<void> _processOCR() async {
    if (_imageFile == null) return;

    setState(() => _isProcessing = true);

    try {
      final inputImage = InputImage.fromFile(_imageFile!);
      await _textRecognizer.processImage(inputImage);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReviewItemsPage(
            items: [],
            taxAmount: 0,
            serviceChargeAmount: 0,
            taxPercentage: 11.0,
            serviceChargePercentage: 10.0,
            totalAmount: 0,
            storeName: 'Toko',
            receiptImagePath: _imageFile!.path,
            receiptDate: DateTime.now(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memproses OCR: $e'),
          backgroundColor: ClaymorphismTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showPermissionDeniedDialog(String feature) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Izin $feature diperlukan', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        content: Text(
          'StrukScan memerlukan akses $feature untuk memindai struk belanja.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tidak', style: GoogleFonts.inter(color: ClaymorphismTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Pengaturan', style: GoogleFonts.inter(color: ClaymorphismTheme.accentColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}