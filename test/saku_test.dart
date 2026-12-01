import 'package:flutter_test/flutter_test.dart';
import 'package:saku/models/transaction_model.dart';
import 'package:saku/utils/currency_formatter.dart';

void main() {
  test('TransactionModel JSON round-trip', () {
    final tx = TransactionModel(
      id: 'abc',
      title: 'Lunch',
      amount: 25000,
      type: TransactionType.expense,
      category: 'Food',
      date: DateTime(2026, 12, 1, 12),
      description: 'Lunch at campus',
    );
    final copy = TransactionModel.fromJson(tx.toJson());
    expect(copy.id, 'abc');
    expect(copy.amount, 25000);
    expect(copy.type, TransactionType.expense);
    expect(copy.date, DateTime(2026, 12, 1, 12));
  });

  test('fromJson melempar error untuk data rusak', () {
    expect(
      () => TransactionModel.fromJson({'id': 'x', 'type': 'salah'}),
      throwsA(isA<Object>()),
    );
  });

  test('Format Rupiah', () {
    expect(CurrencyFormatter.format(1250000), 'Rp 1.250.000');
    expect(CurrencyFormatter.parse('1.250.000'), 1250000);
    expect(CurrencyFormatter.compact(1500000), '1,5 jt');
  });
}
