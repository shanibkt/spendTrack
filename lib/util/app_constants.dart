/// Application-wide constants for SpendTrack.
class AppConstants {
  AppConstants._();

  static const String appName = 'SpendTrack';
  static const String appTagline = 'Your money. Your control.';
  static const String appVersion = '1.0.0 (Build 10)';
  static const String appLogoPath = 'assets/logo/new logo.png';
  static const String currencySymbol = '₹';
  static const String smsMethodChannel = 'com.spendtrack.app/sms';
  static const String smsStreamChannel = 'com.spendtrack.app/sms_stream';

  // Design viewport reference
  static const double designWidth = 393;
  static const double designHeight = 852;

  // Animation durations (ms)
  static const Duration microDuration = Duration(milliseconds: 220);
  static const Duration pageDuration = Duration(milliseconds: 320);
  static const Duration chartDuration = Duration(milliseconds: 700);

  // Pagination
  static const int defaultPageSize = 25;

  // Default fallback category
  static const String defaultCategoryName = 'Bills & Utilities';

  // Transaction Types
  static const String typeExpense = 'expense';
  static const String typeIncome = 'income';
  static const String typeTransfer = 'transfer';
  static const String typeRefund = 'refund';

  // Detection Sources
  static const String sourceSms = 'sms';
  static const String sourceManual = 'manual';

  // SMS Log Statuses
  static const String smsStatusParsed = 'parsed';
  static const String smsStatusIgnored = 'ignored';
  static const String smsStatusUnrecognized = 'unrecognized';
  static const String smsStatusDuplicate = 'duplicate';
  static const String smsStatusLinked = 'linked';

  // Payment Methods
  static const List<String> paymentMethods = [
    'UPI',
    'Debit Card',
    'Credit Card',
    'Net Banking',
    'Cash',
    'Wallet',
  ];

  // Scan Frequencies
  static const List<String> scanFrequencies = [
    'When I open the app',
    'Only when I tap Check Messages',
  ];
  static const String scanFrequencyManual =
      'Only when I tap Check Messages';
}
