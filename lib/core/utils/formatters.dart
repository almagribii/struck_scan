import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: AppConstants.currencySymbol,
    decimalDigits: AppConstants.currencyDecimalDigits,
  );

  static final NumberFormat _compactFormatter = NumberFormat.compactCurrency(
    locale: 'id_ID',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );

  static String format(double amount) {
    return _formatter.format(amount);
  }

  static String formatCompact(double amount) {
    return _compactFormatter.format(amount);
  }

  static String formatWithoutSymbol(double amount) {
    return NumberFormat('#,##0', 'id_ID').format(amount);
  }

  static double parse(String formatted) {
    return double.tryParse(
      formatted
          .replaceAll(AppConstants.currencySymbol, '')
          .replaceAll('.', '')
          .replaceAll(',', '')
          .trim(),
    ) ?? 0.0;
  }
}

class DateFormatter {
  static final DateFormat _fullDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy', 'id_ID');
  static final DateFormat _time = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy HH:mm', 'id_ID');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  static String fullDate(DateTime date) => _fullDate.format(date);
  static String shortDate(DateTime date) => _shortDate.format(date);
  static String time(DateTime date) => _time.format(date);
  static String dateTime(DateTime date) => _dateTime.format(date);
  static String monthYear(DateTime date) => _monthYear.format(date);
  static String isoDate(DateTime date) => _isoDate.format(date);

  static DateTime? parseIsoDate(String date) {
    try {
      return _isoDate.parse(date);
    } catch (_) {
      return null;
    }
  }

  static String relativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      if (difference.inDays == 1) return 'Kemarin';
      if (difference.inDays < 7) return '${difference.inDays} hari lalu';
      return shortDate(date);
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit lalu';
    } else {
      return 'Baru saja';
    }
  }
}

class Validators {
  static String? required(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }

  static String? positiveNumber(String? value, {String fieldName = 'Nominal'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    final num? parsed = num.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (parsed == null || parsed <= 0) {
      return '$fieldName harus berupa angka positif';
    }
    return null;
  }

  static String? phoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final phone = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (!RegExp(r'^(\+62|62|0)8[1-9][0-9]{7,10}$').hasMatch(phone)) {
      return 'Nomor telepon tidak valid (contoh: 081234567890)';
    }
    return null;
  }

  static String? percentage(String? value, {String fieldName = 'Persentase'}) {
    if (value == null || value.trim().isEmpty) return null;
    final double? parsed = double.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (parsed == null || parsed < 0 || parsed > 100) {
      return '$fieldName harus antara 0-100%';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }
}

class StringUtils {
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  static String capitalizeWords(String text) {
    return text
        .split(' ')
        .map((word) => capitalize(word))
        .join(' ');
  }

  static String truncate(String text, int maxLength, {String suffix = '...'}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - suffix.length)}$suffix';
  }

  static bool isNumeric(String text) {
    return double.tryParse(text) != null;
  }

  static String cleanPrice(String text) {
    return text.replaceAll(RegExp(r'[^0-9.,]'), '').replaceAll(',', '.');
  }
}