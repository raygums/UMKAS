import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_provider.dart';
import '../../models/transaction_model_firebase.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../utils/validators.dart';
import '../../utils/date_format_utils.dart';
import '../../widgets/custom_widgets.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionModel transaction;

  const EditTransactionScreen({
    super.key,
    required this.transaction,
  });

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _dateController;
  
  late String _transactionType;
  late String _selectedCategory;
  late DateTime _selectedDate;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _transactionType = widget.transaction.type;
    _selectedCategory = widget.transaction.category;
    _selectedDate = widget.transaction.date;
    
    _amountController = TextEditingController(
      text: widget.transaction.amount.toString(),
    );
    _descriptionController = TextEditingController(
      text: widget.transaction.description ?? '',
    );
    _dateController = TextEditingController(
      text: DateFormatUtils.formatDate(_selectedDate),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormatUtils.formatDate(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _transactionType == 'income'
        ? incomeCategories
        : expenseCategories;

    // Reset category jika berubah tipe transaksi
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = categories[0];
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const CustomAppBar(
        title: 'Edit Transaksi',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.paddingLarge),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Transaction Type Selection
                Text(
                  'Tipe Transaksi',
                  style: AppTheme.headingSmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Pemasukan'),
                        selected: _transactionType == 'income',
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _transactionType = 'income';
                              _selectedCategory = incomeCategories[0];
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Pengeluaran'),
                        selected: _transactionType == 'expense',
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _transactionType = 'expense';
                              _selectedCategory = expenseCategories[0];
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Amount Field
                CustomTextField(
                  label: 'Jumlah',
                  hint: 'Masukkan jumlah transaksi',
                  controller: _amountController,
                  inputType: TextInputType.number,
                  prefixIcon: const Icon(Icons.attach_money),
                  validator: Validators.validateAmount,
                ),
                const SizedBox(height: 16),

                // Category Selection
                Text(
                  'Kategori',
                  style: AppTheme.headingSmall,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  isExpanded: true,
                  items: categories
                      .map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.category),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.paddingMedium,
                      vertical: AppTheme.paddingMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Date Field
                CustomTextField(
                  label: 'Tanggal',
                  hint: 'Pilih tanggal transaksi',
                  controller: _dateController,
                  prefixIcon: const Icon(Icons.calendar_today),
                  readOnly: true,
                  onTap: _pickDate,
                  validator: (value) =>
                      Validators.validateRequired(value, 'Tanggal'),
                ),
                const SizedBox(height: 16),

                // Description Field
                CustomTextField(
                  label: 'Deskripsi (Opsional)',
                  hint: 'Tambahkan catatan untuk transaksi ini',
                  controller: _descriptionController,
                  prefixIcon: const Icon(Icons.note),
                  maxLines: 3,
                  minLines: 3,
                ),
                const SizedBox(height: 32),

                // Submit Button
                CustomButton(
                  label: 'Perbarui Transaksi',
                  isLoading: _isLoading,
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      setState(() {
                        _isLoading = true;
                      });

                      final updatedTransaction = TransactionModel(
                        id: widget.transaction.id,
                        type: _transactionType,
                        amount: double.parse(_amountController.text),
                        category: _selectedCategory,
                        description: _descriptionController.text.isEmpty 
                            ? null 
                            : _descriptionController.text,
                        date: _selectedDate,
                      );

                      final success = await context
                          .read<TransactionProvider>()
                          .updateTransaction(updatedTransaction);

                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                        });

                        if (success) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Transaksi berhasil diperbarui'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Gagal memperbarui transaksi'),
                              backgroundColor: AppTheme.errorColor,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
