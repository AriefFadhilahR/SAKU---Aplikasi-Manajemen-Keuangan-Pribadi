enum TransactionType { income, expense }

/// Model data satu transaksi keuangan.
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.description = '',
  });

  final String id;
  final String title;
  final int amount;
  final TransactionType type;

  /// ID kategori (mis. "Food", "Salary") sesuai [Categories].
  final String category;
  final DateTime date;
  final String description;

  bool get isIncome => type == TransactionType.income;

  TransactionModel copyWith({
    String? id,
    String? title,
    int? amount,
    TransactionType? type,
    String? category,
    DateTime? date,
    String? description,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'category': category,
        'date': date.toIso8601String(),
        'description': description,
      };

  /// Melempar exception bila data rusak; pemanggil menangani dengan aman.
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'];
    final type = TransactionType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => throw const FormatException('Tipe transaksi tidak valid'),
    );
    return TransactionModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toInt(),
      type: type,
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      description: (json['description'] as String?) ?? '',
    );
  }
}
