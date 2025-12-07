import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_provider.dart';
import '../../models/product_model.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_widgets.dart';

class EditProductScreen extends StatefulWidget {
  const EditProductScreen({super.key});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _descriptionController;
  late String _selectedCategory;
  late Product _product;
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Get product from route arguments
    _product = ModalRoute.of(context)!.settings.arguments as Product;
    
    // Initialize controllers with product data
    _nameController = TextEditingController(text: _product.name);
    _priceController = TextEditingController(text: _product.price.toString());
    _stockController = TextEditingController(text: _product.stock.toString());
    _descriptionController = TextEditingController(text: _product.description ?? '');
    _selectedCategory = _product.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final updatedProduct = Product(
      id: _product.id,
      name: _nameController.text.trim(),
      category: _selectedCategory,
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
    );

    final success = await context.read<ProductProvider>().updateProduct(updatedProduct);

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      if (success) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produk berhasil diperbarui'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.read<ProductProvider>().errorMessage ?? 'Gagal memperbarui produk',
            ),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const CustomAppBar(
        title: 'Edit Produk',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.paddingLarge),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                CustomTextField(
                  label: 'Nama Produk',
                  hint: 'Contoh: Produk A',
                  controller: _nameController,
                  prefixIcon: const Icon(Icons.inventory),
                  validator: (value) =>
                      Validators.validateRequired(value, 'Nama Produk'),
                ),
                const SizedBox(height: 16),

                // Category Selection
                Text(
                  'Kategori',
                  style: AppTheme.headingSmall,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  items: productCategories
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
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppTheme.paddingMedium,
                      vertical: AppTheme.paddingMedium,
                    ),
                  ),
                  validator: (value) =>
                      Validators.validateRequired(value, 'Kategori'),
                ),
                const SizedBox(height: 16),

                // Price
                CustomTextField(
                  label: 'Harga',
                  hint: 'Masukkan harga produk',
                  controller: _priceController,
                  inputType: TextInputType.number,
                  prefixIcon: const Icon(Icons.attach_money),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harga harus diisi';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Harga harus berupa angka';
                    }
                    if (double.parse(value) <= 0) {
                      return 'Harga harus lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Stock
                CustomTextField(
                  label: 'Stok',
                  hint: 'Masukkan jumlah stok',
                  controller: _stockController,
                  inputType: TextInputType.number,
                  prefixIcon: const Icon(Icons.inventory_2),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Stok harus diisi';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Stok harus berupa angka';
                    }
                    if (int.parse(value) < 0) {
                      return 'Stok tidak boleh negatif';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Description
                CustomTextField(
                  label: 'Deskripsi (Opsional)',
                  hint: 'Masukkan deskripsi produk',
                  controller: _descriptionController,
                  prefixIcon: const Icon(Icons.description),
                  maxLines: 3,
                ),
                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _updateProduct,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Perbarui Produk'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
