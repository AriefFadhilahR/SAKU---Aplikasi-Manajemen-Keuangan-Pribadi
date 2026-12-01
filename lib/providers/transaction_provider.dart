import 'package:flutter/foundation.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

enum TransactionFilter { all, income, expense }

enum StatsPeriod { week, month, year }

/// Satu kelompok batang pada grafik pemasukan vs pengeluaran.
class ChartBucket {
  ChartBucket(this.label);

  final String label;
  int income = 0;
  int expense = 0;
}

/// Pusat state & logika bisnis SAKU.
class TransactionProvider extends ChangeNotifier {
  TransactionProvider(this._service);

  final TransactionService _service;

  List<TransactionModel> _items = [];
  bool _isLoading = true;
  String? _error;
  TransactionFilter _filter = TransactionFilter.all;
  String _query = '';
  StatsPeriod _period = StatsPeriod.month;
  bool _balanceHidden = false;

  // ---------------------------------------------------------------- state
  bool get isLoading => _isLoading;
  String? get error => _error;
  TransactionFilter get filter => _filter;
  String get query => _query;
  StatsPeriod get period => _period;
  bool get balanceHidden => _balanceHidden;
  int get count => _items.length;

  /// Semua transaksi, terbaru lebih dulu.
  List<TransactionModel> get transactions => List.unmodifiable(_items);

  TransactionModel? byId(String id) {
    for (final t in _items) {
      if (t.id == id) return t;
    }
    return null;
  }

  String generateId() => _service.generateId();

  // ---------------------------------------------------------------- load
  Future<void> load() async {
    _isLoading = true;
    _error = null;
    try {
      _items = await _service.load();
      _sort();
    } catch (_) {
      _items = [];
      _error = 'Gagal memuat data transaksi.';
    }
    _isLoading = false;
    notifyListeners();
  }

  void _sort() {
    _items.sort((a, b) => b.date.compareTo(a.date));
  }

  // ---------------------------------------------------------------- CRUD
  Future<bool> add(TransactionModel tx) => _mutate(() => _items.add(tx));

  Future<bool> update(TransactionModel tx) => _mutate(() {
        final i = _items.indexWhere((t) => t.id == tx.id);
        if (i == -1) {
          _items.add(tx);
        } else {
          _items[i] = tx;
        }
      });

  Future<bool> delete(String id) =>
      _mutate(() => _items.removeWhere((t) => t.id == id));

  Future<bool> clearAll() async {
    final backup = List<TransactionModel>.of(_items);
    _items = [];
    notifyListeners();
    try {
      await _service.clearAll();
      return true;
    } catch (_) {
      _items = backup;
      _error = 'Gagal menghapus data.';
      notifyListeners();
      return false;
    }
  }

  /// Perubahan diterapkan ke UI segera, lalu disimpan; dikembalikan bila gagal.
  Future<bool> _mutate(void Function() change) async {
    final backup = List<TransactionModel>.of(_items);
    try {
      change();
      _sort();
      _error = null;
      notifyListeners();
      await _service.saveAll(_items);
      return true;
    } catch (_) {
      _items = backup;
      _error = 'Gagal menyimpan data.';
      notifyListeners();
      return false;
    }
  }

  // ------------------------------------------------------------ UI state
  void setFilter(TransactionFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setPeriod(StatsPeriod value) {
    if (_period == value) return;
    _period = value;
    notifyListeners();
  }

  void toggleBalanceHidden() {
    _balanceHidden = !_balanceHidden;
    notifyListeners();
  }

  // ------------------------------------------------------ ringkasan total
  int get totalIncome =>
      _items.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);

  int get totalExpense =>
      _items.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);

  /// Saldo = Total Pemasukan - Total Pengeluaran.
  int get balance => totalIncome - totalExpense;

  List<TransactionModel> get recent => _items.take(5).toList();

  /// Daftar untuk halaman Transaksi (filter + pencarian judul).
  List<TransactionModel> get filtered {
    final q = _query.trim().toLowerCase();
    return _items.where((t) {
      final typeOk = switch (_filter) {
        TransactionFilter.all => true,
        TransactionFilter.income => t.isIncome,
        TransactionFilter.expense => !t.isIncome,
      };
      final queryOk = q.isEmpty || t.title.toLowerCase().contains(q);
      return typeOk && queryOk;
    }).toList();
  }

  // ----------------------------------------------------------- statistik
  (DateTime, DateTime) get _range {
    final now = DateTime.now();
    switch (_period) {
      case StatsPeriod.week:
        final today = DateTime(now.year, now.month, now.day);
        final start = today.subtract(Duration(days: now.weekday - 1));
        return (start, DateTime(start.year, start.month, start.day + 7));
      case StatsPeriod.month:
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 1),
        );
      case StatsPeriod.year:
        return (DateTime(now.year, 1, 1), DateTime(now.year + 1, 1, 1));
    }
  }

  List<TransactionModel> get periodTransactions {
    final (start, end) = _range;
    return _items
        .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
        .toList();
  }

  int get periodIncome =>
      periodTransactions.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);

  int get periodExpense => periodTransactions
      .where((t) => !t.isIncome)
      .fold(0, (s, t) => s + t.amount);

  int get periodNet => periodIncome - periodExpense;

  /// Total pengeluaran per kategori, terbesar lebih dulu.
  List<MapEntry<String, int>> get expenseByCategory {
    final map = <String, int>{};
    for (final t in periodTransactions.where((t) => !t.isIncome)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  /// Kategori pengeluaran yang paling sering dipakai (jumlah transaksi).
  MapEntry<String, int>? get mostUsedExpenseCategory {
    final map = <String, int>{};
    for (final t in periodTransactions.where((t) => !t.isIncome)) {
      map[t.category] = (map[t.category] ?? 0) + 1;
    }
    if (map.isEmpty) return null;
    return map.entries.reduce((a, b) => b.value > a.value ? b : a);
  }

  /// Data grafik batang: harian (minggu), per minggu (bulan), per bulan (tahun).
  List<ChartBucket> get chartBuckets {
    final (start, _) = _range;
    final List<ChartBucket> buckets;
    switch (_period) {
      case StatsPeriod.week:
        buckets = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
            .map((l) => ChartBucket(l))
            .toList();
      case StatsPeriod.month:
        final days = DateTime(start.year, start.month + 1, 0).day;
        final weeks = ((days - 1) ~/ 7) + 1;
        buckets = List.generate(weeks, (i) => ChartBucket('M${i + 1}'));
      case StatsPeriod.year:
        buckets = [
          'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
        ].map((l) => ChartBucket(l)).toList();
    }

    for (final t in periodTransactions) {
      int index;
      switch (_period) {
        case StatsPeriod.week:
          index = t.date.weekday - 1;
        case StatsPeriod.month:
          index = (t.date.day - 1) ~/ 7;
        case StatsPeriod.year:
          index = t.date.month - 1;
      }
      index = index.clamp(0, buckets.length - 1);
      if (t.isIncome) {
        buckets[index].income += t.amount;
      } else {
        buckets[index].expense += t.amount;
      }
    }
    return buckets;
  }
}
