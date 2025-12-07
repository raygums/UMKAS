import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_provider.dart';
import '../../models/transaction_model_firebase.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../utils/date_format_utils.dart';
import '../../widgets/custom_widgets.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _selectedFilter = 'Semua';
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Transaksi'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed(addTransactionRoute);
        },
        child: const Icon(Icons.add),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, transactionProvider, _) {
          print('DEBUG TransactionsScreen: Building with ${transactionProvider.transactions.length} transactions');
          print('DEBUG TransactionsScreen: isLoading = ${transactionProvider.isLoading}');
          print('DEBUG TransactionsScreen: errorMessage = ${transactionProvider.errorMessage}');
          
          List<TransactionModel> filteredTransactions = transactionProvider.transactions;

          if (_selectedFilter == 'Pemasukan') {
            filteredTransactions = filteredTransactions.where((t) => t.type == 'income').toList();
          } else if (_selectedFilter == 'Pengeluaran') {
            filteredTransactions = filteredTransactions.where((t) => t.type == 'expense').toList();
          }

          filteredTransactions.sort((a, b) => b.date.compareTo(a.date));

          if (filteredTransactions.isEmpty) {
            return EmptyStateWidget(
              title: 'Belum ada transaksi',
              message: 'Mulai dengan menambahkan transaksi pertama Anda',
              icon: Icons.receipt_long,
              actionLabel: 'Tambah Transaksi',
              onAction: () {
                Navigator.of(context).pushNamed(addTransactionRoute);
              },
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['Semua', 'Pemasukan', 'Pengeluaran'].map((filter) {
                        final isSelected = _selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            label: Text(filter),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedFilter = filter;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      final isIncome = transaction.type == 'income';

                      return Dismissible(
                        key: Key(transaction.id ?? DateTime.now().toString()),
                        background: Container(
                          color: AppTheme.errorColor,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Konfirmasi Hapus'),
                                content: Text('Hapus transaksi "${transaction.category}"?'),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text('Batal'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text('Hapus', style: TextStyle(color: AppTheme.errorColor)),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onDismissed: (direction) async {
                          if (transaction.id != null) {
                            final success = await context.read<TransactionProvider>().deleteTransaction(transaction.id!);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(success ? 'Transaksi berhasil dihapus' : 'Gagal menghapus transaksi'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          }
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(AppTheme.paddingMedium),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: isIncome ? AppTheme.successColor.withOpacity(0.2) : AppTheme.errorColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                                  ),
                                  child: Icon(
                                    isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                                    color: isIncome ? AppTheme.successColor : AppTheme.errorColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        transaction.category,
                                        style: AppTheme.bodyLarge,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 8,
                                        children: [
                                          if (transaction.description != null && transaction.description!.isNotEmpty)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryColor.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                transaction.description!,
                                                style: AppTheme.bodySmall,
                                              ),
                                            ),
                                          Text(
                                            DateFormatUtils.formatDate(transaction.date),
                                            style: AppTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${isIncome ? '+' : '-'} ${DateFormatUtils.formatCurrency(transaction.amount)}',
                                      style: AppTheme.bodyLarge.copyWith(
                                        color: isIncome ? AppTheme.successColor : AppTheme.errorColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: 100,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          SizedBox(
                                            width: 36,
                                            height: 36,
                                            child: IconButton(
                                              padding: EdgeInsets.zero,
                                              icon: const Icon(Icons.edit, size: 18),
                                              onPressed: () {
                                                Navigator.of(context).pushNamed(
                                                  editTransactionRoute,
                                                  arguments: transaction,
                                                );
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          SizedBox(
                                            width: 36,
                                            height: 36,
                                            child: IconButton(
                                              padding: EdgeInsets.zero,
                                              icon: const Icon(Icons.delete, size: 18, color: AppTheme.errorColor),
                                              onPressed: () async {
                                                final confirm = await showDialog<bool>(
                                                  context: context,
                                                  builder: (BuildContext context) {
                                                    return AlertDialog(
                                                      title: const Text('Konfirmasi Hapus'),
                                                      content: Text('Hapus transaksi "${transaction.category}"?'),
                                                      actions: <Widget>[
                                                        TextButton(
                                                          onPressed: () => Navigator.of(context).pop(false),
                                                          child: const Text('Batal'),
                                                        ),
                                                        TextButton(
                                                          onPressed: () => Navigator.of(context).pop(true),
                                                          child: const Text('Hapus', style: TextStyle(color: AppTheme.errorColor)),
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                );
                                                
                                                if (confirm == true && transaction.id != null && context.mounted) {
                                                  final success = await context
                                                      .read<TransactionProvider>()
                                                      .deleteTransaction(transaction.id!);
                                                  
                                                  if (context.mounted) {
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          success
                                                              ? 'Transaksi berhasil dihapus'
                                                              : 'Gagal menghapus transaksi',
                                                        ),
                                                        duration: const Duration(seconds: 2),
                                                      ),
                                                    );
                                                  }
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}