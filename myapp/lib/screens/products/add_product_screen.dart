import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_provider.dart';
import '../../models/product_model.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_widgets.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _descriptionController;
  
  String _selectedCategory = productCategories[0];
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _priceController = TextEditingController();
    _stockController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const CustomAppBar(
        title: 'Tambah Produk',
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
                  initialValue: _selectedCategory,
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
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.category),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.paddingMedium,
                      vertical: AppTheme.paddingMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Price
                CustomTextField(
                  label: 'Harga Jual',
                  hint: 'Masukkan harga jual produk',
                  controller: _priceController,
                  inputType: TextInputType.number,
                  prefixIcon: const Icon(Icons.attach_money),
                  validator: Validators.validateAmount,
                ),
                const SizedBox(height: 16),

                // Stock
                CustomTextField(
                  label: 'Jumlah Stok',
                  hint: 'Masukkan jumlah stok',
                  controller: _stockController,
                  inputType: TextInputType.number,
                  prefixIcon: const Icon(Icons.storage),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Stok tidak boleh kosong';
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
                  hint: 'Tambahkan deskripsi produk',
                  controller: _descriptionController,
                  prefixIcon: const Icon(Icons.note),
                  maxLines: 3,
                  minLines: 3,
                ),
                const SizedBox(height: 32),

                // Submit Button
                CustomButton(
                  label: 'Simpan Produk',
                  isLoading: _isLoading,
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      setState(() {
                        _isLoading = true;
                      });

                      final product = Product(
                        id: DateTime.now().toString(),
                        userId: '1',
                        name: _nameController.text,
                        description: _descriptionController.text,
                        price: double.parse(_priceController.text),
                        stock: int.parse(_stockController.text),
                        category: _selectedCategory,
                        unit: 'pcs',
                        createdAt: DateTime.now(),
                      );

                      final success = await context.read<ProductProvider>().addProduct(product);

                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                        });

                        if (success) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Produk berhasil ditambahkan'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Gagal menambahkan produk'),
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
