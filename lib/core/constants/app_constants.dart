class AppConstants {
  static const String appName = 'StrukScan';
  static const String databaseName = 'struk_scan.db';
  static const int databaseVersion = 1;
  static const String currencySymbol = 'Rp';
  static const String currencyCode = 'IDR';
  static const int currencyDecimalDigits = 0;
  static const double defaultTaxPercentage = 11.0;
  static const double defaultServiceChargePercentage = 10.0;
  static const int maxImageDimension = 1920;
  static const int imageQuality = 85;
  static const String ocrLanguage = 'id';
  static const List<String> expenseCategories = [
    'Makanan & Minuman',
    'Belanja',
    'Transportasi',
    'Hiburan',
    'Kesehatan',
    'Pendidikan',
    'Lainnya',
  ];
  static const Map<String, int> categoryColors = {
    'Makanan & Minuman': 0xFFE57373,
    'Belanja': 0xFF64B5F6,
    'Transportasi': 0xFFFFB74D,
    'Hiburan': 0xFFBA68C8,
    'Kesehatan': 0xFF4DB6AC,
    'Pendidikan': 0xFFF06292,
    'Lainnya': 0xFF90A4AE,
  };
  static const List<String> avatarColors = [
    '#FF6B6B', '#4ECDC4', '#45B7D1', '#FFBE0B', '#FB5607',
    '#8338EC', '#3A86FF', '#06D6A0', '#FF006E', '#FB8500',
  ];
}