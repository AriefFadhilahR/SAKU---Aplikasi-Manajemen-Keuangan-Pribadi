import 'package:uuid/uuid.dart';

import '../models/transaction_model.dart';
import 'storage_service.dart';

/// Logika data transaksi: ID unik, data contoh, dan akses storage.
class TransactionService {
  TransactionService(this._storage);

  final StorageService _storage;
  static const Uuid _uuid = Uuid();

  String generateId() => _uuid.v4();

  /// Memuat data. Data contoh hanya dibuat jika belum pernah ada data
  /// tersimpan sama sekali (instalasi pertama).
  Future<List<TransactionModel>> load() async {
    final seeded = await _storage.isSeeded();
    final hasData = await _storage.hasTransactionData();

    if (!seeded && !hasData) {
      final sample = _sampleData();
      await _storage.saveTransactions(sample);
      await _storage.markSeeded();
      return sample;
    }
    if (!seeded) await _storage.markSeeded();
    return _storage.loadTransactions();
  }

  Future<void> saveAll(List<TransactionModel> items) =>
      _storage.saveTransactions(items);

  Future<void> clearAll() => _storage.clearTransactions();

  List<TransactionModel> _sampleData() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1, 8);

    DateTime ago(int days, int hour) {
      var d = DateTime(now.year, now.month, now.day, hour)
          .subtract(Duration(days: days));
      if (d.isBefore(monthStart)) d = monthStart.add(Duration(hours: hour));
      if (d.isAfter(now)) d = now.subtract(const Duration(minutes: 5));
      return d;
    }

    TransactionModel tx(String title, int amount, TransactionType type,
        String category, DateTime date, String desc) {
      return TransactionModel(
        id: generateId(),
        title: title,
        amount: amount,
        type: type,
        category: category,
        date: date,
        description: desc,
      );
    }

    const income = TransactionType.income;
    const expense = TransactionType.expense;
    return [
      tx('Uang Saku Bulanan', 1500000, income, 'Allowance', monthStart, 'Kiriman bulanan dari orang tua'),
      tx('Proyek Freelance', 500000, income, 'Freelance', ago(5, 10), 'Desain poster untuk acara kampus'),
      tx('Makan Siang', 25000, expense, 'Food', ago(0, 12), 'Makan siang di kantin kampus'),
      tx('Transportasi', 15000, expense, 'Transportation', ago(1, 7), 'Ongkos ke kampus'),
      tx('Kopi', 28000, expense, 'Food', ago(1, 15), 'Kopi sambil mengerjakan tugas'),
      tx('Buku Kuliah', 85000, expense, 'Education', ago(3, 13), 'Buku referensi mata kuliah'),
      tx('Internet', 100000, expense, 'Bills', ago(2, 9), 'Paket data bulanan'),
    ];
  }
}
