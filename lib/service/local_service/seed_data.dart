import 'package:sqflite/sqflite.dart';

import '../../data/models/category/category_model.dart';
import '../../data/models/sms_tracking/bank_sender_model.dart';
import '../../util/app_db_constants.dart';

/// Default categories and supported Indian bank sender IDs.
/// No transactions are pre-filled: a new user starts with a clean slate.
class SeedData {
  SeedData._();

  static List<CategoryModel> defaultCategories(DateTime now) => [
    CategoryModel(
      name: 'Food & Dining',
      iconKey: 'food',
      colorHex: '#F59E0B',
      isDefault: true,
      sortOrder: 1,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Groceries',
      iconKey: 'groceries',
      colorHex: '#16C784',
      isDefault: true,
      sortOrder: 2,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Shopping',
      iconKey: 'shopping',
      colorHex: '#8B5CF6',
      isDefault: true,
      sortOrder: 3,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Transportation',
      iconKey: 'transport',
      colorHex: '#4C7DFF',
      isDefault: true,
      sortOrder: 4,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Fuel',
      iconKey: 'fuel',
      colorHex: '#EA580C',
      isDefault: true,
      sortOrder: 5,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Bills & Utilities',
      iconKey: 'bills',
      colorHex: '#0EA5E9',
      isDefault: true,
      sortOrder: 6,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Entertainment',
      iconKey: 'entertainment',
      colorHex: '#EC4899',
      isDefault: true,
      sortOrder: 7,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Healthcare',
      iconKey: 'healthcare',
      colorHex: '#EF4444',
      isDefault: true,
      sortOrder: 8,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Education',
      iconKey: 'education',
      colorHex: '#6366F1',
      isDefault: true,
      sortOrder: 9,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Travel',
      iconKey: 'travel',
      colorHex: '#14B8A6',
      isDefault: true,
      sortOrder: 10,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Housing',
      iconKey: 'housing',
      colorHex: '#64748B',
      isDefault: true,
      sortOrder: 11,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Personal Care',
      iconKey: 'personal',
      colorHex: '#D946EF',
      isDefault: true,
      sortOrder: 12,
      createdAt: now,
    ),
    CategoryModel(
      name: 'Other',
      iconKey: 'other',
      colorHex: '#8791A3',
      isDefault: true,
      sortOrder: 13,
      createdAt: now,
    ),
  ];

  static List<BankSenderModel> defaultBankSenders(DateTime now) => [
    BankSenderModel(
      senderCode: 'HDFCBK',
      bankName: 'HDFC Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'ICICIB',
      bankName: 'ICICI Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'SBIINB',
      bankName: 'State Bank of India',
      createdAt: now,
    ),
    BankSenderModel(senderCode: 'SBIPSG', bankName: 'SBI UPI', createdAt: now),
    BankSenderModel(senderCode: 'SBIUPI', bankName: 'SBI UPI', createdAt: now),
    BankSenderModel(
      senderCode: 'CBSSBI',
      bankName: 'State Bank of India',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'ATMSBI',
      bankName: 'State Bank of India',
      createdAt: now,
    ),
    BankSenderModel(senderCode: 'SBICRD', bankName: 'SBI Card', createdAt: now),
    BankSenderModel(
      senderCode: 'AXISBK',
      bankName: 'Axis Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'KOTAKB',
      bankName: 'Kotak Mahindra Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'INDUSB',
      bankName: 'IndusInd Bank',
      createdAt: now,
    ),
    BankSenderModel(senderCode: 'YESBNK', bankName: 'Yes Bank', createdAt: now),
    BankSenderModel(
      senderCode: 'PAYTMB',
      bankName: 'Paytm Payments Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'IDFCFB',
      bankName: 'IDFC FIRST Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'CANBNK',
      bankName: 'Canara Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'BOFTXT',
      bankName: 'Bank of Baroda',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'BOBSMS',
      bankName: 'Bank of Baroda',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'BARODA', bankName: 'Bank of Baroda', createdAt: now),
    BankSenderModel(
      senderCode: 'BOBTXN',
      bankName: 'Bank of Baroda',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'PNBSMS',
      bankName: 'Punjab National Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'UNIONB',
      bankName: 'Union Bank of India',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'FEDBNK',
      bankName: 'Federal Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'IDBIBK',
      bankName: 'IDBI Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'IOBCHN', bankName: 'Indian Overseas Bank', createdAt: now),
    BankSenderModel(senderCode: 'UCOBNK', bankName: 'UCO Bank', createdAt: now),
    BankSenderModel(senderCode: 'MAHABK', bankName: 'Bank of Maharashtra', createdAt: now),
    BankSenderModel(senderCode: 'CENTBK', bankName: 'Central Bank of India', createdAt: now),
    BankSenderModel(senderCode: 'SIBSMS', bankName: 'South Indian Bank', createdAt: now),
    BankSenderModel(senderCode: 'BANDHN', bankName: 'Bandhan Bank', createdAt: now),
    BankSenderModel(
      senderCode: 'RBLBNK',
      bankName: 'RBL Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'AUBANK',
      bankName: 'AU Small Finance Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'AIRBNK',
      bankName: 'Airtel Payments Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'JIOPAY',
      bankName: 'Jio Payments Bank',
      createdAt: now,
    ),
    BankSenderModel(
      senderCode: 'IPPB',
      bankName: 'India Post Payments Bank',
      createdAt: now,
    ),
  ];

  static Future<Map<String, String>> seedDefaultCategoriesAndSenders(
    DatabaseExecutor db,
  ) async {
    final now = DateTime.now();
    final catMap = <String, String>{};

    for (final cat in defaultCategories(now)) {
      final map = cat.toMap();
      await db.insert(
        AppDbConstants.tableCategories,
        map,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      catMap[cat.name] = map[AppDbConstants.colId] as String;
    }

    for (final sender in defaultBankSenders(now)) {
      await db.insert(
        AppDbConstants.tableBankSenders,
        sender.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    return catMap;
  }

}
