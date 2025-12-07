import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_provider.dart';
import '../../models/transaction_model_firebase.dart';
import '../../utils/theme.dart';
import '../../utils/date_format_utils.dart';
import '../../utils/date_range_utils.dart';
import '../../widgets/custom_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'Bulanan';
  String _selectedType = 'Semua'; // Semua, Pemasukan, Pengeluaran

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        elevation: 0,
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, transactionProvider, _) {
          // Get date range based on selected period
          final dateRange = DateRangeUtils.getDateRange(_selectedPeriod);
          
          // Filter transactions by date range first
          List<TransactionModel> filteredTransactions = transactionProvider.transactions
              .where((t) => DateRangeUtils.isWithinRange(t.date, dateRange))
              .toList();
          
          // Then filter by transaction type
          if (_selectedType == 'Pemasukan') {
            filteredTransactions = filteredTransactions
                .where((t) => t.type == 'income')
                .toList();
          } else if (_selectedType == 'Pengeluaran') {
            filteredTransactions = filteredTransactions
                .where((t) => t.type == 'expense')
                .toList();
          }
          
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Periode Laporan',
                    style: AppTheme.headingSmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['Harian', 'Mingguan', 'Bulanan']
                        .map((period) {
                      final isSelected = _selectedPeriod == period;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text(period),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedPeriod = period;
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateRangeUtils.getDateRangeLabel(dateRange),
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Filter Tipe Transaksi',
                    style: AppTheme.headingSmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['Semua', 'Pemasukan', 'Pengeluaran']
                        .map((type) {
                      final isSelected = _selectedType == type;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text(type),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedType = type;
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  _buildSummarySection(context, filteredTransactions),
                  const SizedBox(height: 32),

                  _buildDetailedReport(context, filteredTransactions),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummarySection(
      BuildContext context, List<TransactionModel> filteredTransactions) {
    // Calculate totals from ALL filtered transactions (before type filter)
    // We need to recalculate from the provider to show correct summary
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final dateRange = DateRangeUtils.getDateRange(_selectedPeriod);
    
    final allFilteredByDate = provider.transactions
        .where((t) => DateRangeUtils.isWithinRange(t.date, dateRange))
        .toList();
    
    double totalIncome = 0;
    double totalExpense = 0;

    for (var transaction in allFilteredByDate) {
      if (transaction.type == 'income') {
        totalIncome += transaction.amount;
      } else {
        totalExpense += transaction.amount;
      }
    }

    double balance = totalIncome - totalExpense;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Keuangan',
          style: AppTheme.headingSmall,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatisticCard(
                title: 'Pemasukan',
                value: DateFormatUtils.formatCurrency(totalIncome),
                backgroundColor: AppTheme.successColor,
                icon: Icons.trending_up,
                iconColor: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatisticCard(
                title: 'Pengeluaran',
                value: DateFormatUtils.formatCurrency(totalExpense),
                backgroundColor: AppTheme.errorColor,
                icon: Icons.trending_down,
                iconColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: StatisticCard(
            title: 'Keuntungan',
            value: DateFormatUtils.formatCurrency(balance),
            backgroundColor: balance >= 0
                ? AppTheme.primaryColor
                : AppTheme.errorColor,
            icon: Icons.account_balance_wallet,
            iconColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedReport(
      BuildContext context, List<TransactionModel> filteredTransactions) {
    if (filteredTransactions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Transaksi',
            style: AppTheme.headingSmall,
          ),
          const SizedBox(height: 12),
          EmptyStateWidget(
            title: 'Belum ada transaksi',
            message: 'Tidak ada transaksi untuk periode dan filter yang dipilih',
            icon: Icons.receipt_long,
          ),
        ],
      );
    }

    // Sort transactions by date (newest first)
    final sortedTransactions = List<TransactionModel>.from(filteredTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Detail Transaksi',
              style: AppTheme.headingSmall,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${filteredTransactions.length} transaksi',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.paddingMedium),
            child: Column(
              children: sortedTransactions
                  .map((transaction) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    transaction.category,
                                    style: AppTheme.bodyMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        DateFormatUtils.formatDate(
                                            transaction.date),
                                        style: AppTheme.bodySmall,
                                      ),
                                      const SizedBox(width: 8),
                                      if (transaction.description != null)
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primaryColor
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              transaction.description!,
                                              style: AppTheme.bodySmall,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${transaction.type == 'income' ? '+' : '-'}${DateFormatUtils.formatCurrency(transaction.amount)}',
                              style: AppTheme.bodyMedium.copyWith(
                                color: transaction.type == 'income'
                                    ? AppTheme.successColor
                                    : AppTheme.errorColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}
