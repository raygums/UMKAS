import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/transaction_provider.dart';
import '../../models/transaction_model_firebase.dart';
import '../../utils/theme.dart';
import '../../utils/date_format_utils.dart';
import '../../utils/date_range_utils.dart';
import '../../widgets/custom_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedPeriod = 'Bulan ini';

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, _) {
        // Get date range based on selected period
        final dateRange = DateRangeUtils.getDateRange(_selectedPeriod);
        
        // Filter transactions by date range
        final filteredTransactions = transactionProvider.transactions
            .where((t) => DateRangeUtils.isWithinRange(t.date, dateRange))
            .toList();
        
        // Calculate totals from filtered transactions
        final totalIncome = filteredTransactions
            .where((t) => t.type == 'income')
            .fold<double>(0, (sum, t) => sum + t.amount);
        
        final totalExpense = filteredTransactions
            .where((t) => t.type == 'expense')
            .fold<double>(0, (sum, t) => sum + t.amount);
        
        final balance = totalIncome - totalExpense;

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppBar(
            title: const Text('Dashboard Keuangan'),
            elevation: 0,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['Hari ini', 'Minggu ini', 'Bulan ini', 'Tahun ini']
                          .map((period) {
                        final isSelected = _selectedPeriod == period;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            label: Text(period),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedPeriod = period;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: StatisticCard(
                          title: 'Pemasukan',
                          value: DateFormatUtils.formatCurrency(totalIncome),
                          backgroundColor: AppTheme.successColor,
                          icon: Icons.arrow_downward,
                          iconColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatisticCard(
                          title: 'Pengeluaran',
                          value: DateFormatUtils.formatCurrency(totalExpense),
                          backgroundColor: AppTheme.errorColor,
                          icon: Icons.arrow_upward,
                          iconColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Card(
                    color: AppTheme.primaryColor,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.paddingMedium,
                        vertical: AppTheme.paddingSmall,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Saldo Terkini',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              Icon(
                                balance >= 0 ? Icons.trending_up : Icons.trending_down,
                                color: balance >= 0 ? Colors.green : Colors.red,
                                size: 24,
                              ),
                            ],
                          ),
                          Text(
                            DateFormatUtils.formatCurrency(balance),
                            style: AppTheme.headingMedium.copyWith(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'Grafik Pemasukan vs Pengeluaran',
                    style: AppTheme.headingSmall,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Summary Cards
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.successColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppTheme.successColor.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.arrow_downward,
                                            color: AppTheme.successColor,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Pemasukan',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[700],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormatUtils.formatCurrency(totalIncome),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.successColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.errorColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppTheme.errorColor.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.arrow_upward,
                                            color: AppTheme.errorColor,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Pengeluaran',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[700],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormatUtils.formatCurrency(totalExpense),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.errorColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Bar Chart
                          SizedBox(
                            height: 280,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: [totalIncome, totalExpense]
                                        .reduce((a, b) => a > b ? a : b) *
                                    1.15,
                                minY: 0,
                                barTouchData: BarTouchData(
                                  enabled: true,
                                  touchTooltipData: BarTouchTooltipData(
                                    tooltipRoundedRadius: 8,
                                    tooltipPadding: const EdgeInsets.all(8),
                                    tooltipMargin: 8,
                                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                      String label =
                                          groupIndex == 0 ? 'Pemasukan' : 'Pengeluaran';
                                      return BarTooltipItem(
                                        '$label\n',
                                        const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: DateFormatUtils.formatCurrency(rod.toY),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.normal,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,
                                      getTitlesWidget: (value, meta) {
                                        const titles = ['Pemasukan', 'Pengeluaran'];
                                        if (value.toInt() < titles.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text(
                                              titles[value.toInt()],
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          );
                                        }
                                        return const Text('');
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 50,
                                      interval: null,
                                      getTitlesWidget: (value, meta) {
                                        if (value == 0) {
                                          return const Text(
                                            '0',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          );
                                        }
                                        
                                        // Format yang lebih rapi untuk nilai Y
                                        String text;
                                        if (value >= 1000000000) {
                                          text = '${(value / 1000000000).toStringAsFixed(1)}B';
                                        } else if (value >= 1000000) {
                                          text = '${(value / 1000000).toStringAsFixed(0)}M';
                                        } else if (value >= 1000) {
                                          text = '${(value / 1000).toStringAsFixed(0)}K';
                                        } else {
                                          text = value.toStringAsFixed(0);
                                        }
                                        
                                        return Text(
                                          text,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: null,
                                  getDrawingHorizontalLine: (value) {
                                    return FlLine(
                                      color: Colors.grey.withOpacity(0.2),
                                      strokeWidth: 1,
                                    );
                                  },
                                ),
                                borderData: FlBorderData(
                                  show: true,
                                  border: Border(
                                    left: BorderSide(
                                      color: Colors.grey.withOpacity(0.3),
                                    ),
                                    bottom: BorderSide(
                                      color: Colors.grey.withOpacity(0.3),
                                    ),
                                  ),
                                ),
                                barGroups: [
                                  BarChartGroupData(
                                    x: 0,
                                    barRods: [
                                      BarChartRodData(
                                        toY: totalIncome,
                                        color: AppTheme.successColor,
                                        width: 40,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(6),
                                          topRight: Radius.circular(6),
                                        ),
                                        gradient: LinearGradient(
                                          colors: [
                                            AppTheme.successColor.withOpacity(0.7),
                                            AppTheme.successColor,
                                          ],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                      ),
                                    ],
                                  ),
                                  BarChartGroupData(
                                    x: 1,
                                    barRods: [
                                      BarChartRodData(
                                        toY: totalExpense,
                                        color: AppTheme.errorColor,
                                        width: 40,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(6),
                                          topRight: Radius.circular(6),
                                        ),
                                        gradient: LinearGradient(
                                          colors: [
                                            AppTheme.errorColor.withOpacity(0.7),
                                            AppTheme.errorColor,
                                          ],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Distribusi Pemasukan
                  Text(
                    'Distribusi Pemasukan',
                    style: AppTheme.headingSmall,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.paddingMedium),
                      child: SizedBox(
                        height: 300,
                        child: filteredTransactions.where((t) => t.type == 'income').isEmpty
                            ? const Center(
                                child: Text(
                                  'Belum ada data pemasukan',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : PieChart(
                                PieChartData(
                                  sections: _buildIncomePieChartSections(filteredTransactions),
                                  centerSpaceRadius: 40,
                                  sectionsSpace: 2,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Distribusi Pengeluaran
                  Text(
                    'Distribusi Pengeluaran',
                    style: AppTheme.headingSmall,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.paddingMedium),
                      child: SizedBox(
                        height: 300,
                        child: filteredTransactions.where((t) => t.type == 'expense').isEmpty
                            ? const Center(
                                child: Text(
                                  'Belum ada data pengeluaran',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : PieChart(
                                PieChartData(
                                  sections: _buildExpensePieChartSections(filteredTransactions),
                                  centerSpaceRadius: 40,
                                  sectionsSpace: 2,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Build pie chart sections for income based on real transaction data
  List<PieChartSectionData> _buildIncomePieChartSections(List<TransactionModel> transactions) {
    // Filter only income transactions
    final incomeTransactions = transactions.where((t) => t.type == 'income').toList();
    
    if (incomeTransactions.isEmpty) {
      return [];
    }

    // Calculate total per category
    Map<String, double> categoryTotals = {};
    double totalIncome = 0;

    for (var transaction in incomeTransactions) {
      categoryTotals[transaction.category] = 
          (categoryTotals[transaction.category] ?? 0) + transaction.amount;
      totalIncome += transaction.amount;
    }

    // Sort by amount descending
    var sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Color palette for income
    final colors = [
      const Color(0xFF4CAF50), // Green
      const Color(0xFF8BC34A), // Light Green
      const Color(0xFF66BB6A), // Medium Green
      const Color(0xFF81C784), // Soft Green
      const Color(0xFFA5D6A7), // Pale Green
      const Color(0xFFC8E6C9), // Very Light Green
    ];

    List<PieChartSectionData> sections = [];
    for (int i = 0; i < sortedEntries.length; i++) {
      final entry = sortedEntries[i];
      final percentage = (entry.value / totalIncome * 100);
      
      sections.add(
        PieChartSectionData(
          value: entry.value,
          title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
          radius: 80,
          color: colors[i % colors.length],
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      );
    }

    return sections;
  }

  // Build pie chart sections for expense based on real transaction data
  List<PieChartSectionData> _buildExpensePieChartSections(List<TransactionModel> transactions) {
    // Filter only expense transactions
    final expenseTransactions = transactions.where((t) => t.type == 'expense').toList();
    
    if (expenseTransactions.isEmpty) {
      return [];
    }

    // Calculate total per category
    Map<String, double> categoryTotals = {};
    double totalExpense = 0;

    for (var transaction in expenseTransactions) {
      categoryTotals[transaction.category] = 
          (categoryTotals[transaction.category] ?? 0) + transaction.amount;
      totalExpense += transaction.amount;
    }

    // Sort by amount descending
    var sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Color palette for expense
    final colors = [
      const Color(0xFF00897B), // Teal (Primary)
      const Color(0xFFE53935), // Red (Error)
      const Color(0xFFFF6F00), // Orange (Accent)
      const Color(0xFFFDD835), // Yellow (Warning)
      const Color(0xFF26C6DA), // Cyan (Secondary)
      const Color(0xFFAB47BC), // Purple
    ];

    List<PieChartSectionData> sections = [];
    for (int i = 0; i < sortedEntries.length; i++) {
      final entry = sortedEntries[i];
      final percentage = (entry.value / totalExpense * 100);
      
      sections.add(
        PieChartSectionData(
          value: entry.value,
          title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
          radius: 80,
          color: colors[i % colors.length],
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      );
    }

    return sections;
  }
}
