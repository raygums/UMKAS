import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_provider.dart';
import '../../models/product_model.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../utils/date_format_utils.dart';
import '../../widgets/custom_widgets.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _selectedCategory = 'Semua';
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
        title: const Text('Manajemen Produk'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).pushNamed(addProductRoute);
          if (result == true && mounted) {
            context.read<ProductProvider>().fetchProducts();
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          // Apply filters
          List<Product> filteredProducts = productProvider.products;

          // Filter by category first
          if (_selectedCategory != 'Semua') {
            filteredProducts = filteredProducts
                .where((p) => p.category == _selectedCategory)
                .toList();
          }

          // Then filter by search query
          if (_searchController.text.isNotEmpty) {
            final query = _searchController.text.toLowerCase();
            filteredProducts = filteredProducts
                .where((p) =>
                    p.name.toLowerCase().contains(query) ||
                    p.category.toLowerCase().contains(query))
                .toList();
          }

          if (filteredProducts.isEmpty) {
            return EmptyStateWidget(
              title: 'Belum ada produk',
              message: 'Mulai dengan menambahkan produk pertama Anda',
              icon: Icons.inventory_2,
              actionLabel: 'Tambah Produk',
              onAction: () {
                Navigator.of(context).pushNamed(addProductRoute);
              },
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari produk...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['Semua', ...productCategories]
                          .map((category) {
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = category;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      final isLowStock = product.stock <= 10;

                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            // Navigate to edit screen
                            final result = await Navigator.of(context).pushNamed(
                              '/edit-product',
                              arguments: product,
                            );
                            if (result == true && mounted) {
                              context.read<ProductProvider>().fetchProducts();
                            }
                          },
                          child: Stack(
                            children: [
                              // Main product content
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Product Image Container
                                    Container(
                                      width: double.infinity,
                                      height: 65,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppTheme.primaryColor.withValues(alpha: 0.1),
                                            AppTheme.secondaryColor.withValues(alpha: 0.1),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.inventory_2,
                                        color: AppTheme.primaryColor,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(height: 6),

                                    // Product name
                                    Text(
                                      product.name,
                                      style: AppTheme.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),

                                    // Category badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        product.category,
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.primaryColor,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Price
                                    Text(
                                      DateFormatUtils.formatCurrency(product.price),
                                      style: AppTheme.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryColor,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),

                                    // Stock info
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isLowStock
                                            ? AppTheme.warningColor.withValues(alpha: 0.1)
                                            : AppTheme.successColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: isLowStock
                                              ? AppTheme.warningColor.withValues(alpha: 0.3)
                                              : AppTheme.successColor.withValues(alpha: 0.3),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            isLowStock ? Icons.warning_amber_rounded : Icons.check_circle,
                                            size: 10,
                                            color: isLowStock
                                                ? AppTheme.warningColor
                                                : AppTheme.successColor,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            'Stok: ${product.stock}',
                                            style: TextStyle(
                                              fontSize: 9,
                                              color: isLowStock
                                                  ? AppTheme.warningColor
                                                  : AppTheme.successColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Action buttons overlay (top right)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Edit button
                                    Material(
                                      color: Colors.white,
                                      elevation: 3,
                                      shadowColor: Colors.black26,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () async {
                                          final result = await Navigator.of(context).pushNamed(
                                            '/edit-product',
                                            arguments: product,
                                          );
                                          if (result == true && mounted) {
                                            context.read<ProductProvider>().fetchProducts();
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          child: const Icon(
                                            Icons.edit_rounded,
                                            size: 16,
                                            color: AppTheme.primaryColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    
                                    // Delete button
                                    Material(
                                      color: Colors.white,
                                      elevation: 3,
                                      shadowColor: Colors.black26,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () async {
                                          // Show elegant confirmation dialog
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (BuildContext dialogContext) {
                                              return AlertDialog(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                                title: Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets.all(8),
                                                      decoration: BoxDecoration(
                                                        color: AppTheme.errorColor.withValues(alpha: 0.1),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.delete_outline_rounded,
                                                        color: AppTheme.errorColor,
                                                        size: 24,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    const Expanded(
                                                      child: Text(
                                                        'Hapus Produk?',
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                content: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Anda yakin ingin menghapus produk ini?',
                                                      style: AppTheme.bodyMedium.copyWith(
                                                        color: AppTheme.textSecondary,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    Container(
                                                      padding: const EdgeInsets.all(12),
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[100],
                                                        borderRadius: BorderRadius.circular(8),
                                                        border: Border.all(
                                                          color: Colors.grey[300]!,
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            product.name,
                                                            style: const TextStyle(
                                                              fontWeight: FontWeight.bold,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                          const SizedBox(height: 4),
                                                          Text(
                                                            DateFormatUtils.formatCurrency(product.price),
                                                            style: TextStyle(
                                                              color: AppTheme.primaryColor,
                                                              fontSize: 13,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    Text(
                                                      'Tindakan ini tidak dapat dibatalkan.',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: AppTheme.errorColor.withValues(alpha: 0.8),
                                                        fontStyle: FontStyle.italic,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                                actions: <Widget>[
                                                  OutlinedButton(
                                                    onPressed: () => Navigator.of(dialogContext).pop(false),
                                                    style: OutlinedButton.styleFrom(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 12,
                                                      ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      side: BorderSide(
                                                        color: Colors.grey[400]!,
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      'Batal',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  ElevatedButton.icon(
                                                    onPressed: () => Navigator.of(dialogContext).pop(true),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: AppTheme.errorColor,
                                                      foregroundColor: Colors.white,
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 12,
                                                      ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      elevation: 0,
                                                    ),
                                                    icon: const Icon(Icons.delete_rounded, size: 18),
                                                    label: const Text(
                                                      'Hapus',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          );

                                          if (confirm == true && mounted) {
                                            // Show loading
                                            if (context.mounted) {
                                              showDialog(
                                                context: context,
                                                barrierDismissible: false,
                                                builder: (context) => const Center(
                                                  child: Card(
                                                    child: Padding(
                                                      padding: EdgeInsets.all(20),
                                                      child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          CircularProgressIndicator(),
                                                          SizedBox(height: 16),
                                                          Text('Menghapus produk...'),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }

                                            final success = await context
                                                .read<ProductProvider>()
                                                .deleteProduct(product.id!);

                                            // Close loading dialog
                                            if (context.mounted) {
                                              Navigator.of(context).pop();
                                            }

                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Row(
                                                    children: [
                                                      Icon(
                                                        success ? Icons.check_circle : Icons.error,
                                                        color: Colors.white,
                                                        size: 20,
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Expanded(
                                                        child: Text(
                                                          success
                                                              ? 'Produk berhasil dihapus'
                                                              : 'Gagal menghapus produk',
                                                          style: const TextStyle(
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  backgroundColor: success
                                                      ? AppTheme.successColor
                                                      : AppTheme.errorColor,
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  margin: const EdgeInsets.all(16),
                                                  duration: const Duration(seconds: 3),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          child: const Icon(
                                            Icons.delete_rounded,
                                            size: 16,
                                            color: AppTheme.errorColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
