import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction_model.dart';

/// Lapisan paling bawah: membaca/menulis JSON ke SharedPreferences.
class StorageService {
  static const String _transactionsKey = 'saku_transactions';
  static const String _seededKey = 'saku_seeded';
  static const String _corruptBackupKey = 'saku_transactions_corrupt_backup';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> hasTransactionData() async =>
      (await _prefs).containsKey(_transactionsKey);

  Future<bool> isSeeded() async => (await _prefs).getBool(_seededKey) ?? false;

  Future<void> markSeeded() async => (await _prefs).setBool(_seededKey, true);

  /// Memuat transaksi. Data rusak tidak membuat aplikasi crash:
  /// item yang valid tetap dibaca, data mentah dicadangkan.
  Future<List<TransactionModel>> loadTransactions() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_transactionsKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        await prefs.setString(_corruptBackupKey, raw);
        return [];
      }
      final result = <TransactionModel>[];
      var hadBadItem = false;
      for (final item in decoded) {
        try {
          if (item is Map) {
            result.add(
              TransactionModel.fromJson(Map<String, dynamic>.from(item)),
            );
          } else {
            hadBadItem = true;
          }
        } catch (_) {
          hadBadItem = true;
        }
      }
      if (hadBadItem) await prefs.setString(_corruptBackupKey, raw);
      return result;
    } catch (_) {
      await prefs.setString(_corruptBackupKey, raw);
      return [];
    }
  }

  Future<void> saveTransactions(List<TransactionModel> items) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(items.map((t) => t.toJson()).toList());
    await prefs.setString(_transactionsKey, encoded);
  }

  Future<void> clearTransactions() async {
    final prefs = await _prefs;
    await prefs.setString(_transactionsKey, jsonEncode(<dynamic>[]));
    await prefs.setBool(_seededKey, true);
  }
}
