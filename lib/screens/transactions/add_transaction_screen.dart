import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/segmented_control.dart';

/// Form tambah sekaligus ubah transaksi.
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.editing, this.initialType});

  final TransactionModel? editing;
  final TransactionType? initialType;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late TransactionType _type;
  late DateTime _date;
  String? _categoryId;
  String? _categoryError;
  bool _saving = false;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _type = e?.type ?? widget.initialType ?? TransactionType.expense;
    _title = TextEditingController(text: e?.title ?? '');
    _amount = TextEditingController(
      text: e == null ? '' : CurrencyFormatter.group(e.amount),
    );
    _description = TextEditingController(text: e?.description ?? '');
    _categoryId = e?.category;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Color get _typeColor =>
      _type == TransactionType.income ? AppColors.emerald : AppColors.expense;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Pilih tanggal transaksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final valid = _formKey.currentState!.validate();
    setState(() {
      _categoryError =
          _categoryId == null ? 'Pilih kategori terlebih dahulu' : null;
    });
    if (!valid || _categoryId == null) return;

    final amount = CurrencyFormatter.parse(_amount.text);
    if (amount == null || amount <= 0) return;

    final provider = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final editing = widget.editing;

    // Pertahankan jam asli bila tanggal tidak berubah; selain itu pakai jam sekarang.
    final now = DateTime.now();
    final DateTime date =
        (editing != null && DateFormatter.isSameDay(editing.date, _date))
            ? editing.date
            : DateTime(_date.year, _date.month, _date.day, now.hour, now.minute);

    final tx = TransactionModel(
      id: editing?.id ?? provider.generateId(),
      title: _title.text.trim(),
      amount: amount,
      type: _type,
      category: _categoryId!,
      date: date,
      description: _description.text.trim(),
    );

    setState(() => _saving = true);
    final ok = editing == null ? await provider.add(tx) : await provider.update(tx);
    if (!mounted) return;
    setState(() => _saving = false);

    messenger.hideCurrentSnackBar();
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(
        content: Text(editing == null
            ? 'Transaksi berhasil disimpan'
            : 'Perubahan berhasil disimpan'),
      ));
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan transaksi. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Categories.forType(_type);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Transaksi' : 'Tambah Transaksi'),
      ),
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 600,
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegmentedControl<TransactionType>(
                      value: _type,
                      options: const [
                        (TransactionType.income, 'Pemasukan'),
                        (TransactionType.expense, 'Pengeluaran'),
                      ],
                      colorOf: (t) =>
                          t == TransactionType.income ? AppColors.emerald : AppColors.expense,
                      onChanged: (t) {
                        if (t == _type) return;
                        setState(() {
                          _type = t;
                          _categoryId = null;
                          _categoryError = null;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    Text('NOMINAL', style: AppTypography.label()),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _amount,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        ThousandsInputFormatter(),
                      ],
                      style: AppTypography.display(color: _typeColor, size: 28),
                      decoration: InputDecoration(
                        hintText: '0',
                        prefixText: 'Rp ',
                        prefixStyle: AppTypography.title(color: AppColors.muted, size: 22),
                      ),
                      validator: (v) {
                        final n = CurrencyFormatter.parse(v ?? '');
                        if (n == null) return 'Nominal wajib diisi';
                        if (n <= 0) return 'Nominal harus lebih dari 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    Text('JUDUL', style: AppTypography.label()),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      style: AppTypography.body(),
                      decoration: const InputDecoration(hintText: 'Contoh: Makan siang'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Judul transaksi wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    Text('KATEGORI', style: AppTypography.label()),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in categories)
                          _CategoryChoice(
                            category: c,
                            selected: _categoryId == c.id,
                            onTap: () => setState(() {
                              _categoryId = c.id;
                              _categoryError = null;
                            }),
                          ),
                      ],
                    ),
                    if (_categoryError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 4),
                        child: Text(
                          _categoryError!,
                          style: AppTypography.caption(color: AppColors.expense),
                        ),
                      ),
                    const SizedBox(height: 22),
                    Text('TANGGAL', style: AppTypography.label()),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.muted),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(DateFormatter.withWeekday(_date), style: AppTypography.body()),
                            ),
                            const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.muted),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text('DESKRIPSI (OPSIONAL)', style: AppTypography.label()),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _description,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [LengthLimitingTextInputFormatter(200)],
                      style: AppTypography.body(),
                      decoration: const InputDecoration(hintText: 'Catatan tambahan'),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.navy,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                              )
                            : Text(
                                _isEditing ? 'Simpan Perubahan' : 'Simpan Transaksi',
                                style: AppTypography.bodyStrong(color: Colors.white),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoryModel category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.navy : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.icon, size: 16, color: selected ? AppColors.gold : category.color),
            const SizedBox(width: 7),
            Text(
              category.label,
              style: AppTypography.body(
                color: selected ? Colors.white : AppColors.navy,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
