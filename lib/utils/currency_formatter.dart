import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Format Rupiah: Rp 1.250.000
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _number = NumberFormat.decimalPattern('id_ID');

  /// Angka dengan pemisah ribuan, tanpa simbol: 1.250.000
  static String group(num value) => _number.format(value);

  static String format(num value) {
    final text = _number.format(value.abs());
    return value < 0 ? '-Rp $text' : 'Rp $text';
  }

  /// Format ringkas untuk sumbu grafik: 1,5 jt, 250 rb.
  static String compact(num value) {
    final a = value.abs();
    if (a >= 1000000000) return '${_trim(a / 1000000000)} M';
    if (a >= 1000000) return '${_trim(a / 1000000)} jt';
    if (a >= 1000) return '${_trim(a / 1000)} rb';
    return a.toStringAsFixed(0);
  }

  static String _trim(double x) {
    final isWhole = x == x.roundToDouble();
    return x.toStringAsFixed(isWhole ? 0 : 1).replaceAll('.', ',');
  }

  /// Mengubah teks input (mis. "1.250.000") menjadi integer. Null jika kosong.
  static int? parse(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }
}

/// Memformat input angka secara langsung dengan pemisah ribuan.
class ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    if (digits.length > 12) return oldValue;
    final formatted = CurrencyFormatter.group(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
